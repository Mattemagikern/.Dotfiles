local lazy = {}

function lazy.install(path)
	if not vim.uv.fs_stat(path) then
		print('Installing lazy.nvim....')
		vim.fn.system({
			'git',
			'clone',
			'--filter=blob:none',
			'https://github.com/folke/lazy.nvim.git',
			'--branch=stable', -- latest stable release
			path,
		})
	end
end

function lazy.setup(plugins)
	if vim.g.plugins_ready then
		return
	end

	-- You can "comment out" the line below after lazy.nvim is installed
	lazy.install(lazy.path)

	vim.opt.rtp:prepend(lazy.path)

	require('lazy').setup(plugins, lazy.opts)
	vim.g.plugins_ready = true
end

lazy.path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
lazy.opts = {}

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

lazy.setup({
	{ 'tpope/vim-fugitive' },
	{ 'nvim-tree/nvim-tree.lua' },
	{ 'loctvl842/monokai-pro.nvim' },
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local fzf = require("fzf-lua")
			fzf.setup({
				winopts = { preview = { hidden = "hidden" } }, -- Disable preview for maximum speed
			})
		end,
	},
	{ 'github/copilot.vim' },
	{ 'folke/tokyonight.nvim', lazy = false, priority = 1000, opts = {} },
	{ 'Junegunn/vim-easy-align' },
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "master",
		dependencies = { 'nvim-lua/plenary.nvim' },
		build = ":TSUpdate",
		prefer_git = true,
		ignore_install = { "tree-sitter-ipkg" },
		config = function()
			local configs = require("nvim-treesitter.configs")

			configs.setup({
				sync_install = true,
				auto_install = true,
				highlight = {
					enable = true,
					additional_vim_regex_highlighting = false,
				},
				indent = { enable = true },
			})
		end
	},
	{ 'nvim-tree/nvim-web-devicons' },
	{
		'pwntester/octo.nvim',
		dependencies = {
			'nvim-lua/plenary.nvim',
			'ibhagwan/fzf-lua',
			'nvim-tree/nvim-tree.lua',
		},
		config = function()
			require('octo').setup({
				picker = 'fzf-lua',
				use_local_fs = true,
				mappings = {
					review_diff = {
						select_next_entry = { lhs = '<C-n>', desc = 'next changed file' },
						select_prev_entry = { lhs = '<C-p>', desc = 'prev changed file' },
					},
					file_panel = {
						select_next_entry = { lhs = '<C-n>', desc = 'next changed file' },
						select_prev_entry = { lhs = '<C-p>', desc = 'prev changed file' },
					},
				},
			})
		end,
	}
})

require("nvim-treesitter.install").prefer_git = false

local fzf = require('fzf-lua')

local function tune_diff_hl()
	vim.api.nvim_set_hl(0, 'DiffAdd',    { bg = '#1d3b2a' })
	vim.api.nvim_set_hl(0, 'DiffDelete', { bg = '#3b1d22', fg = '#6b3138' })
	vim.api.nvim_set_hl(0, 'DiffChange', { bg = '#23262e' })
	vim.api.nvim_set_hl(0, 'DiffText',   { bg = '#37414f' })
end
vim.api.nvim_create_autocmd('ColorScheme', { pattern = '*', callback = tune_diff_hl })
tune_diff_hl()

-- General keymaps
vim.keymap.set('n', 'db', ':bd<CR>', {})
vim.keymap.set('n', 'e<space>', ':e ', {})
vim.keymap.set('n', 'Y', 'y$', {})
vim.keymap.set('n', 'D', 'd$', {})
vim.keymap.set('n', '<C-a>', ':buffer term<TAB><CR>', {})
vim.keymap.set('t', '<C-a>', '<C-\\><C-N>', {})
vim.keymap.set('i', 'hh', '<ESC>', {})

-- Keymaps: Using fzf-lua for all searches
vim.keymap.set('n', '<C-f>',      fzf.files,      { desc = "FZF Find Files" })
vim.keymap.set('n', '<leader>ff', fzf.files,      { desc = "FZF Find Files" })
vim.keymap.set('n', '<C-b>',      fzf.buffers,    { desc = "FZF Buffers" })
vim.keymap.set('n', '/',          fzf.blines,     { desc = "FZF Current Buffer Lines" })
vim.keymap.set('n', '<leader>fg', fzf.live_grep,  { desc = "FZF Live Grep" })
vim.keymap.set('n', '<leader>fh', fzf.help_tags,  { desc = "FZF Help Tags" })

-- Git & Octo keymaps
vim.keymap.set('n', '<leader>gd', ':Gdiff<CR>', {})
vim.keymap.set('n', '<leader>n', ':tag<CR>', { noremap = true, silent = true })
vim.keymap.set('n', 'gt', '<C-]>', { noremap = true, desc = "Go to tag" })

vim.keymap.set('n', '<leader>pl', ':Octo pr list<CR>', {})
vim.keymap.set('n', '<leader>pv', ':Octo search is:pr is:open review-requested:@me<CR>', {})
vim.keymap.set('n', '<leader>pr', ':Octo review start<CR>', {})
vim.keymap.set('n', '<leader>ps', ':Octo review submit<CR>', {})
vim.keymap.set('n', '<leader>pc', ':Octo pr checkout<CR>', {})

vim.keymap.set('n', 'ciwp', 'ciw<C-R>0<ESC>b', {})
vim.keymap.set('n', 'cw', 'ciw', {})

-- Vim options
vim.opt.fixeol      = false
vim.opt.smartcase   = true
vim.opt.ignorecase  = true
vim.opt.hlsearch    = false
vim.opt.breakindent = true
vim.opt.linebreak   = true
vim.opt.tabstop     = 8
vim.opt.shiftwidth  = 8
vim.opt.expandtab   = false
vim.opt.undofile    = true
vim.opt.undodir     = vim.fn.expand('~/.nvimundo/')
vim.opt.signcolumn  = "yes:1"

vim.opt.diffopt = {
	'vertical',
	'iwhite',
	'algorithm:histogram',
	'indent-heuristic'
}

vim.opt.tags          = './tags,tags'
vim.opt.termguicolors = true
vim.cmd.colorscheme('monokai-pro')
vim.opt.clipboard = "unnamedplus"

vim.g.copilot_filetypes = {
	gitcommit = true,
}

-- Autocmds
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = { "*" },
	callback = function(ev)
		local save_cursor = vim.fn.getpos(".")
		vim.cmd([[%s/\s\+$//e]])
		vim.fn.setpos(".", save_cursor)
	end,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = "*jenkinsfile*",
	callback = function()
		vim.bo.filetype = "groovy"
	end,
})

-- Terminal pwd resolution function
local function get_terminal_pwd()
	local job_id = vim.b.terminal_job_id
	if not job_id then return vim.fn.getcwd() end

	local pid = vim.fn.jobpid(job_id)
	if not pid then return vim.fn.getcwd() end

	local path = nil
	if vim.fn.has("linux") == 1 then
		path = vim.loop.fs_realpath("/proc/" .. pid .. "/cwd")
	elseif vim.fn.has("mac") == 1 then
		local handle = io.popen("lsof -a -p " .. pid .. " -d cwd -n -Fn 2>/dev/null")
		if handle then
			local result = handle:read("*a")
			handle:close()
			path = result:match("\nn(.*)")
		end
	end

	return path or vim.fn.getcwd()
end

-- Terminal Mode: Search files in current terminal directory using fzf-lua
vim.keymap.set("t", '<C-f>', function()
	fzf.files({
		cwd = get_terminal_pwd(),
	})
end, { desc = "Find files in terminal PWD with fzf-lua" })

vim.api.nvim_create_autocmd("TermOpen", {
	desc = "Enter insert mode only in terminal buffers",
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "terminal" then
			vim.cmd("startinsert")
		end
	end,
})

-- Terminal Mode: Clean Ctrl-D exit
vim.keymap.set("t", "<C-d>", function()
	local job_id = vim.b.terminal_job_id
	if job_id then
		vim.api.nvim_chan_send(job_id, "exit\n")
	end

	vim.schedule(function()
		local buf = vim.api.nvim_get_current_buf()
		local wins = vim.fn.win_findbuf(buf)

		for _, win in ipairs(wins) do
			if vim.api.nvim_win_is_valid(win) then
				if #vim.api.nvim_list_wins() == 1 then
					vim.cmd("quit!")
				else
					vim.api.nvim_win_close(win, true)
				end
			end
		end

		if vim.api.nvim_buf_is_valid(buf) then
			vim.cmd("silent! bwipeout! " .. buf)
		end
	end)
end, { desc = "Cleanly exit terminal on Ctrl-D" })

-- Replace :wq globally so it saves and closes the buffer without exiting Neovim
vim.keymap.set("ca", "wq", function()
  -- If you are inside the terminal buffer, do nothing
  if vim.bo.buftype == "terminal" then
    vim.notify("Use :q or Ctrl-d to close the terminal", vim.log.levels.WARN)
    return ""
  end
  -- For normal files: write file, then delete buffer (keeps window & terminal alive)
  return "w | bd"
end, { expr = true })

vim.opt.timeoutlen = 300
