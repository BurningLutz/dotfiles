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

function M.sethl(name, opts)
  vim.api.nvim_set_hl(0, name, opts)
end

function M.delhl(name)
  M.sethl(name, {})
end

M.defcmd = vim.api.nvim_create_user_command

return M
