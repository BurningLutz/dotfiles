local M = {}

function M.map(args)
  local mode, lhs, rhs = unpack(args)
  args[1] = nil
  args[2] = nil
  args[3] = nil

  vim.keymap.set(mode, lhs, rhs, args)
end

function M.unmap(args)
  local mode, lhs = unpack(args)
  args[1] = nil
  args[2] = nil

  vim.keymap.del(mode, lhs, args)
end

M.defcmd = vim.api.nvim_create_user_command

return M
