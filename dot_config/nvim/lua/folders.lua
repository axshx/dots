-- the open folder is nvim's working directory, recent ones are remembered between restarts
local M = {}

local function recent()
  return vim.tbl_filter(function(folder)
    return vim.fn.isdirectory(folder) == 1
  end, vim.g.RECENT_FOLDERS or {})
end

function M.open(folder)
  folder = vim.fs.normalize(vim.fn.fnamemodify(folder, ":p")):gsub("(.)/$", "%1")
  vim.api.nvim_set_current_dir(folder)
  local folders = { folder }
  for _, old in ipairs(recent()) do
    if old ~= folder and #folders < 10 then
      table.insert(folders, old)
    end
  end
  -- shada saves globals with uppercase names
  vim.g.RECENT_FOLDERS = folders
end

function M.browse()
  -- nil means it wasn't open
  if MiniFiles.close() == nil then
    local file = vim.api.nvim_buf_get_name(0)
    MiniFiles.open(vim.uv.fs_stat(file) and file or nil)
    -- shows the parent folders as columns too
    MiniFiles.reveal_cwd()
  end
end

local function open_and_browse(folder)
  M.open(folder)
  MiniFiles.open(folder)
end

local function all_folders()
  local folders = vim.fn.systemlist({
    "find", vim.env.HOME, vim.env.HOME .. "/.config", "/mnt",
    "-mindepth", "1", "-maxdepth", "4",
    "(", "-name", ".*", "-o", "-name", "node_modules", "-o", "-name", "target", "-o", "-name", "__pycache__", ")",
    "-prune", "-o", "-type", "d", "-print",
  })
  local depth = {}
  for _, folder in ipairs(folders) do
    depth[folder] = select(2, folder:gsub("/", ""))
  end
  table.sort(folders, function(a, b)
    if depth[a] ~= depth[b] then
      return depth[a] < depth[b]
    end
    return a < b
  end)
  return folders
end

function M.pick()
  local choices = recent()
  vim.list_extend(choices, { vim.env.HOME })
  vim.list_extend(choices, all_folders())
  vim.ui.select(vim.list.unique(choices), {
    prompt = "Open folder",
    format_item = function(folder) return vim.fn.fnamemodify(folder, ":~") end,
  }, function(choice)
    if choice then
      open_and_browse(choice)
    end
  end)
end

function M.new_file()
  vim.ui.input({ prompt = "New file (.md if you leave it off)" }, function(name)
    if name and name ~= "" then
      vim.cmd.edit(vim.fn.fnameescape(name:match("%.[^/]+$") and name or name .. ".md"))
    end
  end)
end

function M.dashboard_items()
  local items = {}
  for i, folder in ipairs(vim.list_slice(recent(), 1, 5)) do
    table.insert(items, {
      key = tostring(i),
      desc = vim.fs.basename(folder),
      action = function() open_and_browse(folder) end,
    })
  end
  return items
end

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local arg = vim.fn.argv(0)
    if arg ~= "" and vim.fn.isdirectory(arg) == 1 then
      M.open(arg)
    elseif arg == "" and recent()[1] then
      vim.api.nvim_set_current_dir(recent()[1])
    end
  end,
})

return M
