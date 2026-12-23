-- right click menus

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
