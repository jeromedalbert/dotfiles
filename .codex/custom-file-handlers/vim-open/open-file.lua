local M = {}

local function canonical(path)
  return vim.uv.fs_realpath(path) or vim.fn.fnamemodify(path, ":p")
end

local function loaded_buffer(path)
  local target = canonical(path)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= "" and canonical(name) == target then
        return buf
      end
    end
  end
end

local function visible_window(buf)
  local current_tab = vim.api.nvim_get_current_tabpage()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(current_tab)) do
    if vim.api.nvim_win_get_buf(win) == buf then
      return win
    end
  end
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf then
      local config = vim.api.nvim_win_get_config(win)
      if config.relative == "" and not config.hide then
        return win
      end
    end
  end
end

function M.open(args)
  local buf = loaded_buffer(args.path)
  local outcome
  if buf then
    local win = visible_window(buf)
    if win then
      vim.api.nvim_set_current_win(win)
      outcome = "existing-window"
    else
      vim.cmd("hide buffer " .. buf)
      outcome = "existing-buffer"
    end
  else
    vim.cmd("tabedit " .. vim.fn.fnameescape(args.path))
    outcome = "new-tab"
  end
  if args.line > 0 then
    vim.fn.cursor(args.line, args.column)
  end
  return outcome
end

return M
