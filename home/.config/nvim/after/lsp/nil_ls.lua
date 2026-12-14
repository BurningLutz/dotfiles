return
{ on_attach = function (client)
    vim.lsp.semantic_tokens.enable(false, { client_id = client.id })
  end
}
