vim.pack.add({
  "https://github.com/folke/snacks.nvim",
  { src = "https://github.com/Saghen/blink.cmp", version = vim.version.range("1") },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/akinsho/bufferline.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/echasnovski/mini.pairs",
  "https://github.com/echasnovski/mini.files",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
}, { confirm = false })

-- looks

vim.cmd.colorscheme("ember")
vim.o.termguicolors = true
vim.o.laststatus = 3
vim.o.showmode = false
vim.o.signcolumn = "yes"
vim.o.winborder = "rounded"
vim.opt.shortmess:append("I")

-- behaviour

vim.g.mapleader = " "
vim.o.clipboard = "unnamedplus"
vim.o.undofile = true
vim.o.swapfile = false
vim.o.confirm = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.smoothscroll = true
vim.o.timeoutlen = 400
vim.o.linebreak = true
-- wrapped lines start under the text of their bullet
vim.o.breakindent = true
vim.o.breakindentopt = "list:-1"
vim.o.formatlistpat = [[^\s*\([-*+>]\|\d\+\.\)\s\+]]

require("folders")
require("code")
require("menu")

-- plugins

local folders = require("folders")

local function plugin_age()
  -- nvim rewrites this file when plugins update
  local updated = vim.fn.getftime(vim.fn.stdpath("config") .. "/nvim-pack-lock.json")
  local days = math.floor((os.time() - updated) / 86400)
  local age = days == 0 and "today" or days == 1 and "yesterday" or days .. " days ago"
  return { text = { { "plugins updated " .. age, hl = "footer" } }, align = "center", padding = { 0, 1 } }
end

require("snacks").setup({
  bigfile = {},
  input = {},
  picker = {
    sources = {
      explorer = {
        layout = { layout = { width = 30 } },
      },
    },
  },
  explorer = { replace_netrw = false },
  terminal = { win = { height = 0.3 } },
  image = {
    -- wider and taller than any window, so the window is the limit
    doc = { max_width = 1000, max_height = 1000 },
  },
  dashboard = {
    width = 34,
    preset = {
      header = table.concat({
        "       ███▄           ",
        "      ▄█████          ",
        "     ▄███████   ▄▄    ",
        "   ▄█████████ ▄███    ",
        " ▄█████▀  ▀████████   ",
        " ████▀      ▀█████    ",
        "████          ████▀   ",
        "▀███▄        ▄██▀     ",
        "   ▀██████████▀       ",
      }, "\n"),
      keys = {
        { key = "o", desc = "open folder", action = folders.pick },
        { key = "e", desc = "files", action = folders.browse },
        { key = "f", desc = "find file", action = function() Snacks.picker.files() end },
        { key = "/", desc = "search", action = function() Snacks.picker.grep() end },
        { key = "r", desc = "recent files", action = function() Snacks.picker.recent() end },
        { key = "t", desc = "terminal", action = function() Snacks.terminal.toggle() end },
        { key = "c", desc = "config", action = ":edit $MYVIMRC" },
        { key = "?", desc = "shortcuts", action = function() require("which-key").show(" ") end },
        { key = "q", desc = "quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", padding = 1 },
      folders.dashboard_items,
      plugin_age,
    },
  },
})

require("blink.cmp").setup({
  keymap = { preset = "enter", ["<Tab>"] = { "select_next", "fallback" }, ["<S-Tab>"] = { "select_prev", "fallback" } },
  completion = { documentation = { auto_show = true, auto_show_delay_ms = 300 } },
  sources = { per_filetype = { markdown = { "path" } } },
})

require("which-key").setup({ delay = 400, icons = { mappings = false } })
require("mini.pairs").setup()

require("mini.files").setup({
  mappings = { synchronize = "<C-s>" },
  -- deleted files go to ~/.local/share/nvim/mini.files/trash
  options = { permanent_delete = false },
  windows = { preview = true, width_preview = 60 },
})
vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesBufferCreate",
  callback = function(event)
    for key, same_as in pairs({ ["<Esc>"] = "q", ["<Left>"] = "h", ["<Right>"] = "l", ["<CR>"] = "L" }) do
      vim.keymap.set("n", key, same_as, { buffer = event.data.buf_id, remap = true })
    end
  end,
})

require("bufferline").setup({
  options = {
    themable = true,
    indicator = { style = "none" },
    show_buffer_icons = false,
    always_show_bufferline = false,
    close_command = function(buf) Snacks.bufdelete(buf) end,
    right_mouse_command = false,
    offsets = { { filetype = "snacks_layout_box" } },
  },
})

local function in_file()
  return vim.bo.buftype == ""
end

require("lualine").setup({
  options = {
    theme = "auto",
    icons_enabled = false,
    component_separators = "",
    section_separators = "",
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = { { "filename", path = 1, symbols = { modified = "●" }, cond = in_file } },
    lualine_x = { "diagnostics" },
    lualine_y = { { "filetype", cond = in_file } },
    lualine_z = { "location" },
  },
})

require("render-markdown").setup({
  -- stays formatted while typing, only the cursor line shows its markdown
  render_modes = true,
  heading = { icons = {}, sign = false },
  code = { sign = false, width = "full", left_pad = 2 },
})

-- keys

local function map(modes, key, desc, action)
  vim.keymap.set(modes, key, action, { desc = desc, silent = true })
end

map({ "n", "i" }, "<C-s>", "save", "<Cmd>write<CR>")
map({ "n", "i" }, "<C-z>", "undo", "<Cmd>undo<CR>")
map("i", "<C-v>", "paste", "<C-r><C-o>+")
map("x", "<C-c>", "copy", "y")
map("n", "<Esc>", "clear search", "<Cmd>nohlsearch<CR>")

-- move by what you see, not by file line, since long lines wrap
vim.keymap.set({ "n", "x" }, "j", "v:count ? 'j' : 'gj'", { expr = true })
vim.keymap.set({ "n", "x" }, "k", "v:count ? 'k' : 'gk'", { expr = true })

map("n", "gt", "next tab", "<Cmd>BufferLineCycleNext<CR>")
map("n", "gT", "previous tab", "<Cmd>BufferLineCyclePrev<CR>")
map("n", "<C-Tab>", "next tab", "<Cmd>BufferLineCycleNext<CR>")
map({ "n", "t" }, "<C-`>", "terminal", function() Snacks.terminal.toggle() end)

map("n", "<leader>e", "files", folders.browse)
map("n", "<leader>E", "file tree", function() Snacks.explorer() end)
map("n", "<leader>o", "open folder", folders.pick)
map("n", "<leader>f", "find file", function() Snacks.picker.files() end)
map("n", "<leader>/", "search in files", function() Snacks.picker.grep() end)
map("n", "<leader>n", "new file", folders.new_file)
map("n", "<leader>r", "recent files", function() Snacks.picker.recent() end)
map("n", "<leader>b", "open files", function() Snacks.picker.buffers() end)
map("n", "<leader>y", "copy code block", require("card").copy_block)
map("n", "<leader>t", "terminal", function() Snacks.terminal.toggle() end)
map("n", "<leader>T", "terminal in this split", "<Cmd>terminal<CR>i")
map("n", "<leader>a", "quick fix", vim.lsp.buf.code_action)
map("n", "<leader>R", "rename symbol", vim.lsp.buf.rename)
map("n", "<leader>p", "problems", function() Snacks.picker.diagnostics() end)
map("n", "<leader>w", "close tab", function() Snacks.bufdelete() end)
map("n", "<leader>v", "split right", "<Cmd>vsplit<CR>")
map("n", "<leader>s", "split down", "<Cmd>split<CR>")
map("n", "<leader>x", "close split", "<Cmd>close<CR>")
map("n", "<leader>d", "splash", function() Snacks.dashboard() end)
map("n", "<leader>c", "config", "<Cmd>edit $MYVIMRC<CR>")
