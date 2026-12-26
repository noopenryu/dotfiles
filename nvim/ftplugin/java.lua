local jdtls = require("jdtls")

local root_dir = vim.fs.root(0, {
  "gradlew",
  "mvnw",
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  ".git",
})

local capabilities = vim.lsp.protocol.make_client_capabilities()
local has_blink, blink = pcall(require, 'blink.cmp')
if has_blink then
  capabilities = blink.get_lsp_capabilities(capabilities)
end

if not root_dir then
  return
end

local project_name = vim.fn.fnamemodify(root_dir, ":t")
local workspace_dir = vim.fn.stdpath('cache') .. '/jdtls/workspace/' .. project_name

local bundles = {}

local config = {
  name = 'jdtls',
  cmd = {
    'jdtls',
    '-data',
    workspace_dir
  },
  capabilities = capabilities,
  root_dir = root_dir,
  init_options = {
    bundles = bundles,
  },
  settings = {
    java = {
      configuration = {
        runtimes = {
          {
            name = "JavaSE-25",
            path = vim.fn.expand("${HOME}/.sdkman/candidates/java/25.0.5.1+2-tem")
          },
        },
      },
      signatureHelp = { enabled = true },
      references = { includeDecompiledSources = true },
      maven = { downloadSources =true },
      eclipse = { downloadSources = true },
    },
  },
  on_attach = function(_, bufnr)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, {buffer = bufnr, desc = 'JDTLS: ' .. desc })
    end

    map('n', '<leader>jo', jdtls.organize_imports, 'Organize imports')
  end

}

jdtls.start_or_attach(config)
