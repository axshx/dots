-- colors for card blocks and "speech" in markdown
local M = {}

local ns = vim.api.nvim_create_namespace("card")
-- older cards are in ```ini blocks
local card_langs = { card = true, charcard = true, ini = true, ["ini-custom"] = true }

local function mark(buf, row, from, to, group, priority)
  vim.api.nvim_buf_set_extmark(buf, ns, row, from - 1, {
    end_col = to,
    hl_group = group,
    priority = priority,
  })
end

local function mark_all(buf, row, line, pattern, group, priority)
  for from, to in line:gmatch("()" .. pattern .. "()") do
    mark(buf, row, from, to - 1, group, priority)
  end
end

local function color_card_line(buf, row, line)
  if line:match("^#+%s") then
    mark(buf, row, 1, #line, "CardHeading", 200)
  end
  local bullet_end = select(2, line:find("^%s*[-*+]%s+")) or select(2, line:find("^%s*%d+%.%s+"))
  if bullet_end then
    mark(buf, row, 1, bullet_end, "CardBullet", 200)
    local colon = line:find(":", bullet_end + 1, true)
    if colon and colon > bullet_end + 1 then
      mark(buf, row, bullet_end + 1, colon - 1, "CardKey", 200)
      mark(buf, row, colon, colon, "CardColon", 200)
    end
  end
  mark_all(buf, row, line, '"[^"]*"', "CardQuote", 201)
  mark_all(buf, row, line, "%f[%*]%*%*[^*]+%*%*%f[^%*]", "CardBold", 202)
  mark_all(buf, row, line, "%f[%*]%*[^*%s][^*]*%*%f[^%*]", "CardItalic", 202)
  mark_all(buf, row, line, "</?[%a_][%w_-]*>", "CardTag", 203)
  mark_all(buf, row, line, "{{[^}]+}}", "CardMacro", 203)
end

local function color_text_line(buf, row, line)
  local function blank(text)
    return (" "):rep(#text)
  end
  -- quotes in inline code, html tags and link targets aren't speech
  line = line:gsub("`[^`]*`", blank):gsub("<[^>]*>", blank):gsub("%]%([^)]*%)", blank)
  mark_all(buf, row, line, '"[^"]+"', "Quote", 200)
  mark_all(buf, row, line, "“.-”", "Quote", 200)
end

function M.color(buf)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local fence, lang
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local ticks, info = line:match("^%s*(```+)%s*([^`%s]*)")
    if fence then
      if ticks and #ticks >= #fence and info == "" then
        fence = nil
      elseif card_langs[lang] then
        color_card_line(buf, i - 1, line)
      end
    elseif ticks then
      fence, lang = ticks, info
    else
      color_text_line(buf, i - 1, line)
    end
  end
end

function M.copy_block()
  local node = vim.treesitter.get_node({ ignore_injections = true })
  while node and node:type() ~= "fenced_code_block" do
    node = node:parent()
  end
  if not node then
    vim.notify("not in a code block")
    return
  end
  for child in node:iter_children() do
    if child:type() == "code_fence_content" then
      vim.fn.setreg("+", (vim.treesitter.get_node_text(child, 0):gsub("\n$", "")))
      vim.notify("copied")
    end
  end
end

return M
