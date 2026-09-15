-- jdtls compiles against the JDKs it has been told about. Eclipse only
-- auto-detects JDKs under /Library/Java/JavaVirtualMachines, so Homebrew
-- installs are invisible to it unless listed here. Without a runtime matching
-- the project's execution environment the JRE container never binds and every
-- java.lang type ("String", "Long", ...) is reported as unresolved.
-- First existing path per entry wins; entries that resolve to nothing are skipped.

local M = {}

local cached

function M.runtimes()
	-- JDK locations don't change mid-session, and ftplugin/java.lua calls this
	-- for every Java buffer you open, so scan the disk once.
	if cached then
		return cached
	end

	local candidates = {
		{
			name = "JavaSE-11",
			paths = {
				"/Library/Java/JavaVirtualMachines/amazon-corretto-11.jdk/Contents/Home",
				"/opt/homebrew/opt/openjdk@11/libexec/openjdk.jdk/Contents/Home",
			},
		},
		{
			name = "JavaSE-17",
			paths = {
				"/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home",
				"/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home",
				"/Library/Java/JavaVirtualMachines/amazon-corretto-17.jdk/Contents/Home",
			},
		},
		{
			name = "JavaSE-21",
			default = true,
			paths = {
				"/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home",
				"/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home",
				"/Library/Java/JavaVirtualMachines/amazon-corretto-21.jdk/Contents/Home",
			},
		},
		{
			name = "JavaSE-25",
			paths = {
				"/opt/homebrew/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home",
				"/Library/Java/JavaVirtualMachines/temurin-25.jdk/Contents/Home",
			},
		},
	}

	local runtimes = {}
	for _, candidate in ipairs(candidates) do
		for _, path in ipairs(candidate.paths) do
			if vim.uv.fs_stat(path .. "/bin/java") then
				table.insert(runtimes, {
					name = candidate.name,
					path = path,
					default = candidate.default,
				})
				break
			end
		end
	end

	cached = runtimes
	return runtimes
end

return M
