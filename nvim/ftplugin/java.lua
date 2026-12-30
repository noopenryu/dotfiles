local jdtls = require("jdtls")

local root_dir = vim.fs.root(0, {
  "gradlew",
  "mvnw",
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  ".git",
})

if not root_dir then
  return
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
local has_blink, blink = pcall(require, "blink.cmp")
if has_blink then
  capabilities = blink.get_lsp_capabilities(capabilities)
end

local extendedClientCapabilities = vim.deepcopy(jdtls.extendedClientCapabilities)
extendedClientCapabilities.resolveAdditionalTextEditsSupport = true
extendedClientCapabilities.progressReportProvider = false

local project_name = vim.fn.fnamemodify(root_dir, ":t")
local workspace_dir = vim.fn.stdpath("cache")
  .. "/jdtls/workspace/"
  .. project_name
  .. "-"
  .. vim.fn.sha256(root_dir):sub(1, 8)

local cmd = {
  "jdtls",
  "--no-validate-java-version",
  -- Memory & JDK 25 object header compression (small-to-medium repos)
  "--jvm-arg=-Xms512m",
  "--jvm-arg=-Xmx2G",
  "--jvm-arg=-XX:+UseCompactObjectHeaders",
  -- Low-overhead G1GC tuned for 6-core / 12-thread i7-8750H
  "--jvm-arg=-XX:+UseG1GC",
  "--jvm-arg=-XX:+UseStringDeduplication",
  "--jvm-arg=-XX:G1PeriodicGCInterval=60000",
  "--jvm-arg=-XX:ParallelGCThreads=6",
  "--jvm-arg=-XX:ConcGCThreads=2",
  "-data",
  workspace_dir,
}

-- Auto-enable Lombok if you place lombok.jar in ~/.local/share/jdtls/
local lombok_jar = vim.fn.expand("~/.local/share/jdtls/lombok.jar")
if vim.uv.fs_stat(lombok_jar) then
  table.insert(cmd, #cmd - 1, "--jvm-arg=-javaagent:" .. lombok_jar)
end

local config = {
  name = "jdtls",
  cmd = cmd,
  root_dir = root_dir,
  capabilities = capabilities,
  flags = {
    allow_incremental_sync = true,
    debounce_text_changes = 150,
  },
  init_options = {
    bundles = {},
    extendedClientCapabilities = extendedClientCapabilities,
  },
  settings = {
    java = {
      autobuild = { enabled = true },
      maxConcurrentBuilds = 2,
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          {
            name = "JavaSE-21",
            path = vim.fn.expand("${HOME}/.sdkman/candidates/java/21.0.11-amzn"),
          },
          {
            name = "JavaSE-25",
            path = vim.fn.expand("${HOME}/.sdkman/candidates/java/25.0.5.1+2-tem"),
            default = true,
          },
        },
      },
      import = {
        gradle = { enabled = true },
        maven = { enabled = true },
        exclusions = {
          "**/node_modules/**",
          "**/.metadata/**",
          "**/archetype-resources/**",
          "**/META-INF/maven/**",
        },
      },
      completion = {
        maxResults = 50,
        filteredTypes = {
          "com.sun.*",
          "io.micrometer.shaded.*",
          "java.awt.*",
          "jdk.*",
          "sun.*",
        },
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "org.mockito.Mockito.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
        },
        importOrder = { "java", "javax", "com", "org" },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
      saveActions = { organizeImports = false },
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" },
      references = { includeDecompiledSources = true },
      referencesCodeLens = { enabled = false },
      implementationsCodeLens = { enabled = false },
      inlayHints = {
        parameterNames = { enabled = "literals" },
      },
      maven = { downloadSources = true },
      eclipse = { downloadSources = true },
    },
  },
  on_attach = function(_, bufnr)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "JDTLS: " .. desc })
    end

    map("n", "<leader>jo", jdtls.organize_imports, "Organize imports")
    map("n", "<leader>jv", jdtls.extract_variable, "Extract variable")
    map("v", "<leader>jv", function() jdtls.extract_variable(true) end, "Extract variable")
    map("n", "<leader>jc", jdtls.extract_constant, "Extract constant")
    map("v", "<leader>jc", function() jdtls.extract_constant(true) end, "Extract constant")
    map("v", "<leader>jm", function() jdtls.extract_method(true) end, "Extract method")
  end,
}

jdtls.start_or_attach(config)
