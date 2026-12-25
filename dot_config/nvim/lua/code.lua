-- syntax

require("nvim-treesitter").install({
  "rust", "python", "typescript", "tsx", "javascript", "json", "go", "gomod", "cpp", "bash", "fish",
  "css", "html", "toml", "yaml", "dockerfile", "qmljs", "regex", "nim",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or ev.buf ~= vim.api.nvim_get_current_buf() then
      return
    end
    -- fails for languages without a parser, which keep the older highlighting
    pcall(vim.treesitter.start, ev.buf)
    vim.wo[0][0].winbar = " "
    vim.wo[0][0].number = ev.match ~= "markdown" and ev.match ~= "text"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(ev)
    local card = require("card")
    card.color(ev.buf)
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "TextChangedP", "BufReadPost" }, {
      group = vim.api.nvim_create_augroup("card" .. ev.buf, {}),
      buffer = ev.buf,
      callback = function() card.color(ev.buf) end,
    })
    vim.wo[0][0].winhighlight = "DiagnosticUnderlineHint:Spelling"
  end,
})

-- language servers

vim.lsp.config("qmlls", { cmd = { "qmlls6" } })
vim.lsp.config("pyright", {
  -- pyright only finds a project's .venv by itself when it is activated
  before_init = function(_, config)
    local python = (config.root_dir or "") .. "/.venv/bin/python"
    if vim.fn.executable(python) == 1 then
      config.settings.python.pythonPath = python
    end
  end,
})
vim.lsp.config("harper_ls", {
  filetypes = { "markdown" },
  settings = {
    ["harper-ls"] = {
      dialect = "Australian",
      linters = {
        AvoidCurses = false,
        UseTitleCase = false,
        UseEllipsisCharacter = false,
        Wanna = false,
      },
    },
  },
})
vim.lsp.config("nim_langserver", {
  handlers = {
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      -- it sends null here, which makes nvim's problem popup fail
      for _, problem in ipairs(result.diagnostics) do
        problem.relatedInformation = nil
      end
      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
})
vim.lsp.enable({ "rust_analyzer", "pyright", "ts_ls", "gopls", "clangd", "qmlls", "harper_ls", "nim_langserver" })

vim.diagnostic.config({
  virtual_text = true,
  signs = false,
  severity_sort = true,
  float = { scope = "cursor", focusable = false, header = "", prefix = "" },
})

-- resting the cursor or the mouse on a problem says what it is
vim.o.updatetime = 300
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    -- leaves open docs alone
    if not vim.b.lsp_floating_preview then
      vim.diagnostic.open_float()
    end
  end,
})

vim.o.mousemoveevent = true
local mouse_move = vim.keycode("<MouseMove>")
local hover_timer = vim.uv.new_timer()
local hover_win

local function close_hover()
  if hover_win and vim.api.nvim_win_is_valid(hover_win) then
    vim.api.nvim_win_close(hover_win, true)
  end
  hover_win = nil
end

local function open_hover()
  local mouse = vim.fn.getmousepos()
  if vim.fn.mode() ~= "n" or vim.fn.pumvisible() == 1
    or mouse.winid ~= vim.api.nvim_get_current_win() or mouse.line == 0 then
    return
  end
  hover_win = select(2, vim.diagnostic.open_float({
    pos = { mouse.line - 1, mouse.column - 1 },
    relative = "mouse",
  }))
end

-- a <MouseMove> mapping would close right click menus as soon as the mouse moves
vim.on_key(function(key)
  if key == mouse_move then
    vim.schedule(close_hover)
    hover_timer:start(300, 0, vim.schedule_wrap(open_hover))
  end
end)

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client.name == "harper_ls" then
      local ns = vim.lsp.diagnostic.get_namespace(client.id)
      vim.diagnostic.config({ virtual_text = false }, ns)
    end

    -- same keys as zed's vim mode, nowait because nvim has longer keys starting with gr
    local function map(key, desc, action)
      vim.keymap.set("n", key, action, { buffer = ev.buf, desc = desc, nowait = true })
    end
    map("gd", "definition", function() Snacks.picker.lsp_definitions() end)
    map("gr", "references", function() Snacks.picker.lsp_references() end)
    map("gI", "implementation", function() Snacks.picker.lsp_implementations() end)
    map("gy", "type", function() Snacks.picker.lsp_type_definitions() end)
    map("gh", "docs", vim.lsp.buf.hover)
    map("g.", "quick fix", vim.lsp.buf.code_action)
    map("<C-LeftMouse>", "definition", "<LeftMouse><Cmd>lua vim.lsp.buf.definition()<CR>")
  end,
})
