local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		{ import = "ripnvim.plugins" },
	},
	-- ~/.config/nvim is a read-only symlink into the nix store, so the
	-- lockfile has to live in a writable directory instead.
	lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
	-- none of our plugins need luarocks; skip hererocks entirely so it
	-- can't get stuck trying to build/download a Lua toolchain.
	rocks = { enabled = false },
})
