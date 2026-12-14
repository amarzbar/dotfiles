-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Meeting notes: an unnamed buffer gets saved as <cwd>/YYYY-MM-DD.md the first time
-- you leave insert mode (or enter visual mode), then keeps autosaving after that.
local function autosave_notes(ev)
  local buf = ev.buf
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" or not vim.bo[buf].modifiable then
    return
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    if table.concat(lines):match("^%s*$") then
      return
    end
    local base = vim.fn.getcwd() .. "/" .. os.date("%Y-%m-%d")
    local path, n = base .. ".md", 2
    while vim.uv.fs_stat(path) do
      path, n = base .. "-" .. n .. ".md", n + 1
    end
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent write " .. vim.fn.fnameescape(path))
      vim.cmd("filetype detect")
    end)
    vim.b[buf].autosave_notes = true
    vim.notify("Saved as " .. vim.fn.fnamemodify(path, ":~:."))
  elseif vim.b[buf].autosave_notes and vim.bo[buf].modified then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent update")
    end)
  end
end

local notes_group = vim.api.nvim_create_augroup("autosave_notes", { clear = true })
vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost", "BufLeave" }, {
  group = notes_group,
  callback = autosave_notes,
})
vim.api.nvim_create_autocmd("ModeChanged", {
  group = notes_group,
  pattern = "*:[vV\22]*",
  callback = autosave_notes,
})

-- Auto-detect Arabic (e.g. Qur'an text) and switch a buffer's window to RTL + letter shaping,
-- but ONLY when the buffer is PREDOMINANTLY Arabic. A mostly-English note with a few Arabic
-- lines stays left-to-right, so English is never mirrored. (Neovim has no per-line BiDi, so a
-- mixed file can't be RTL and LTR at once -- for a faithful mixed view use Neovide.)
local arabic_group = vim.api.nvim_create_augroup("arabic_autodetect", { clear = true })
local function detect_arabic(ev)
  if vim.bo[ev.buf].buftype ~= "" then
    return -- skip terminals, help, file explorers, etc.
  end
  local ok, lines = pcall(vim.api.nvim_buf_get_lines, ev.buf, 0, 1000, false)
  if not ok then
    return
  end
  local nonblank, arabic = 0, 0
  for _, l in ipairs(lines) do
    if l:match("%S") then
      nonblank = nonblank + 1
      -- UTF-8 lead bytes 0xD8-0xDB == Arabic block U+0600-U+06FF (letters + harakat/tashkil)
      if l:find("[\216-\219]") then
        arabic = arabic + 1
      end
    end
  end
  -- flip the window only when Arabic dominates (>= 60% of non-blank lines)
  local dominant = nonblank > 0 and (arabic / nonblank) >= 0.6
  vim.wo.rightleft = dominant
  if dominant then
    vim.o.arabicshape = true -- global: joins Arabic letters; leaves Latin text untouched
  end
end
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufReadPost" }, {
  group = arabic_group,
  callback = detect_arabic,
})
