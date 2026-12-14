-- right click menus
local M = {}

vim.cmd([[
  aunmenu PopUp.How-to\ disable\ mouse
  aunmenu PopUp.-2-
  aunmenu PopUp.Inspect

  nnoremenu 500.400 PopUp.Go\ to\ Implementation <Cmd>lua vim.lsp.buf.implementation()<CR>
  nnoremenu 500.400 PopUp.Find\ References       <Cmd>lua Snacks.picker.lsp_references()<CR>
  nnoremenu 500.400 PopUp.Rename\ Symbol         <Cmd>lua vim.lsp.buf.rename()<CR>
  nnoremenu 500.400 PopUp.Quick\ Fix             <Cmd>lua vim.lsp.buf.code_action()<CR>
  nnoremenu 500.400 PopUp.Copy\ Code\ Block      <Cmd>lua require("card").copy_block()<CR>
  nnoremenu PopUp.-3-                    <Nop>
  nnoremenu PopUp.Split\ Right           <Cmd>vsplit<CR>
  nnoremenu PopUp.Split\ Down            <Cmd>split<CR>
  nnoremenu PopUp.Close\ Split           <Cmd>close<CR>

  nnoremenu Tree.Open      <Cmd>lua require("menu").tree_action("confirm")<CR>
  nnoremenu Tree.New\ File <Cmd>lua require("menu").tree_action("explorer_add")<CR>
  nnoremenu Tree.Rename    <Cmd>lua require("menu").tree_action("explorer_rename")<CR>
  nnoremenu Tree.Delete    <Cmd>lua require("menu").tree_action("explorer_del")<CR>
  nnoremenu Tree.Copy      <Cmd>lua require("menu").tree_action("explorer_yank")<CR>
  nnoremenu Tree.Paste     <Cmd>lua require("menu").tree_action("explorer_paste")<CR>
]])

local needs = {
  ["Go\\ to\\ definition"] = "textDocument/definition",
  ["Go\\ to\\ Implementation"] = "textDocument/implementation",
  ["Find\\ References"] = "textDocument/references",
  ["Rename\\ Symbol"] = "textDocument/rename",
  ["Quick\\ Fix"] = "textDocument/codeAction",
}

vim.api.nvim_create_autocmd("MenuPopup", {
  callback = function()
    for item, method in pairs(needs) do
      local supported = #vim.lsp.get_clients({ bufnr = 0, method = method }) > 0
      vim.cmd("nmenu " .. (supported and "enable" or "disable") .. " PopUp." .. item)
    end
    local markdown = vim.bo.filetype == "markdown"
    vim.cmd("nmenu " .. (markdown and "enable" or "disable") .. " PopUp.Copy\\ Code\\ Block")
  end,
})

-- menus act on mouse down, so letting go would select the text in a rename box that just opened
vim.keymap.set("i", "<LeftRelease>", "<Nop>")

-- the click also selects the file, and works while the cursor is in another window
vim.keymap.set("n", "<RightMouse>", function()
  local win = vim.fn.getmousepos().winid
  local in_tree = win ~= 0 and vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "snacks_picker_list"
  return in_tree and "<LeftMouse><Cmd>popup! Tree<CR>" or "<RightMouse>"
end, { expr = true })

function M.tree_action(name)
  Snacks.picker.get({ source = "explorer" })[1]:action(name)
end

return M
