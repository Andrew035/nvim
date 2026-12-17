local jdtls_ok, jdtls = pcall(require, "jdtls")
if not jdtls_ok then
	return
end

-- No .git fallback: in a repo of many Maven projects (e.g. classwork) that roots
-- loose files at the repo and jdtls imports every pom at once, failing on duplicate
-- artifactIds. Plain projects root at the folder holding src/, else the file's dir.
local root = vim.fs.root(0, { "gradlew", "mvnw", "pom.xml", "build.gradle", "build.gradle.kts" })
if not root then
	local file = vim.api.nvim_buf_get_name(0)
	local src = vim.fs.find("src", { path = vim.fs.dirname(file), upward = true, type = "directory" })[1]
	root = src and vim.fs.dirname(src) or vim.fs.dirname(file)
end

-- one workspace per project, keyed by directory name
local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root, ":p:h:t")

local runtimes = require("j.java").runtimes()

jdtls.start_or_attach({
	cmd = {
		vim.fn.stdpath("data") .. "/mason/bin/jdtls",
		"-data",
		workspace,
	},
	root_dir = root,
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
	settings = {
		java = {
			configuration = { runtimes = runtimes },
			format = { enabled = true },
			signatureHelp = { enabled = true },
			contentProvider = { preferred = "fernflower" },
			completion = {
				favoriteStaticMembers = {
					"org.junit.Assert.*",
					"org.junit.jupiter.api.Assertions.*",
					"org.mockito.Mockito.*",
				},
			},
			sources = {
				organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
			},
		},
	},
	init_options = {
		bundles = (function()
			local pkgs = vim.fn.stdpath("data") .. "/mason/packages"
			local bundles = vim.fn.glob(
				pkgs .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
				true,
				true
			)
			for _, jar in ipairs(vim.fn.glob(pkgs .. "/java-test/extension/server/*.jar", true, true)) do
				local name = vim.fn.fnamemodify(jar, ":t")
				-- these two jars break the test runner if loaded as bundles (see the nvim-jdtls README)
				if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
					table.insert(bundles, jar)
				end
			end
			return bundles
		end)(),
	},
})

vim.keymap.set("n", "<leader>tm", function()
	require("jdtls").test_nearest_method()
end, { buffer = true, desc = "Test method" })
vim.keymap.set("n", "<leader>tc", function()
	require("jdtls").test_class()
end, { buffer = true, desc = "Test class" })
