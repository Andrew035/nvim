local jdtls_ok, jdtls = pcall(require, "jdtls")
if not jdtls_ok then
	return
end

local root = vim.fs.root(0, { "gradlew", "mvnw", "pom.xml", "build.gradle", ".git" })
if not root then
	return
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
	init_options = { bundles = {} },
})
