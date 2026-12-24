-- instant file actions for mini.files, which closes itself if a floating prompt takes the focus
local M = {}

local function current_folder()
  local state = MiniFiles.get_explorer_state()
  return state.branch[state.depth_focus]
end

local function exists(path)
  if vim.uv.fs_lstat(path) then
    vim.notify(path .. " already exists", vim.log.levels.WARN)
    return true
  end
  return false
end

local function run(command)
  local result = vim.system(command):wait()
  if result.code ~= 0 then
    vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
  end
  return result.code == 0
end

local function refresh(path)
  MiniFiles.synchronize()
  for line = 1, vim.api.nvim_buf_line_count(0) do
    local entry = MiniFiles.get_fs_entry(0, line)
    if entry and entry.path == path then
      vim.api.nvim_win_set_cursor(0, { line, 0 })
    end
  end
end

local function rename_buffers(from, to)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local name = vim.api.nvim_buf_get_name(buf)
    if name == from or vim.startswith(name, from .. "/") then
      vim.api.nvim_buf_set_name(buf, to .. name:sub(#from + 1))
      -- without a reload, :w thinks it would overwrite another file
      if vim.api.nvim_buf_is_loaded(buf) and not vim.bo[buf].modified then
        vim.api.nvim_buf_call(buf, function() vim.cmd("silent edit") end)
      end
    end
  end
end

function M.add()
  local name = vim.fn.input("New file (end with / for a folder): ")
  local path = vim.fs.joinpath(current_folder(), name)
  if name == "" or exists(path) then
    return
  end
  if name:sub(-1) == "/" then
    vim.fn.mkdir(path, "p")
  else
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile({}, path)
  end
  refresh((path:gsub("/$", "")))
end

function M.rename()
  local entry = MiniFiles.get_fs_entry()
  if not entry then
    return
  end
  local name = vim.fn.input("Rename: ", entry.name)
  local path = vim.fs.joinpath(current_folder(), name)
  if name == "" or name == entry.name or exists(path) then
    return
  end
  -- lets language servers update imports
  Snacks.rename.on_rename_file(entry.path, path, function()
    local ok, err = vim.uv.fs_rename(entry.path, path)
    if ok then
      rename_buffers(entry.path, path)
    else
      vim.notify(err, vim.log.levels.ERROR)
    end
  end)
  refresh(path)
end

function M.copy()
  local entry = MiniFiles.get_fs_entry()
  if not entry then
    return
  end
  local base, extension = entry.name:match("^(.+)(%.[^.]+)$")
  local copy = (base or entry.name) .. " copy" .. (extension or "")
  local suggestion = vim.fn.fnamemodify(vim.fs.joinpath(current_folder(), copy), ":~")
  local answer = vim.fn.input("Copy to: ", suggestion, "file")
  if answer == "" then
    return
  end
  local path = vim.fs.abspath(answer)
  if answer:sub(-1) == "/" or vim.fn.isdirectory(path) == 1 then
    path = vim.fs.joinpath(path, entry.name)
  end
  if exists(path) then
    return
  end
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  run({ "cp", "-aT", entry.path, path })
  refresh(path)
end

function M.delete()
  local entry = MiniFiles.get_fs_entry()
  if not entry or vim.fn.confirm("Trash " .. entry.name .. "?", "&Yes\n&No") ~= 1 then
    return
  end
  if run({ "gio", "trash", entry.path }) and vim.fn.bufexists(entry.path) == 1 then
    Snacks.bufdelete(vim.fn.bufnr(entry.path))
  end
  refresh()
end

return M
