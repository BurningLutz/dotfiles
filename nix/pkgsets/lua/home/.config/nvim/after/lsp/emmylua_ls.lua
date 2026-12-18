return
{ settings =
  { emmylua =
    { schema = "https://raw.githubusercontent.com/EmmyLuaLs/emmylua-analyzer-rust/refs/heads/main/crates/emmylua_code_analysis/resources/schema.json"
    , completion = { autoRequire = false }
    , runtime = { version = "LuaJIT" }
    , workspace =
      { library = vim.api.nvim_get_runtime_file("lua", true)
      }
    , strict = { requirePath = true }
    }
  }
}
