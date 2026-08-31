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
	{'pwntester/octo.nvim',
	dependencies = {
		'nvim-lua/plenary.nvim',
		'ibhagwan/fzf-lua',
		'nvim-tree/nvim-tree.lua',
	},
	config = function()
		require('octo').setup({
			picker = 'fzf-lua',
			use_local_fs = true,
			default_to_projects_v2 = false,
			mappings = {
				issue = {
					close_issue = { lhs = "<leader>ic", desc = "close issue" },
					reopen_issue = { lhs = "<leader>io", desc = "reopen issue" },
					add_comment = { lhs = "<leader>ca", desc = "add comment" },
					delete_comment = { lhs = "<leader>cd", desc = "delete comment" },
				},
				pull_request = {
					checkout_pr = { lhs = "<leader>pc", desc = "checkout PR" },
					merge_pr = { lhs = "<leader>pm", desc = "merge PR" },
					squash_and_merge_pr = { lhs = "<leader>psm", desc = "squash and merge PR" },
					close_issue = { lhs = "<leader>px", desc = "close PR" },
					reopen_issue = { lhs = "<leader>po", desc = "reopen PR" },
					list_commits = { lhs = "<leader>pC", desc = "list PR commits" },
					list_changed_files = { lhs = "<leader>pf", desc = "list PR changed files" },
					show_pr_diff = { lhs = "<leader>pd", desc = "show PR diff" },
					add_comment = { lhs = "<leader>ca", desc = "add comment" },
					delete_comment = { lhs = "<leader>cd", desc = "delete comment" },
					review_start = { lhs = "<leader>vs", desc = "start review" },
					review_resume = { lhs = "<leader>vr", desc = "resume review" },
				},
				review_thread = {
					add_comment = { lhs = "<leader>ca", desc = "add comment" },
					add_suggestion = { lhs = "<leader>sa", desc = "add suggestion" },
					delete_comment = { lhs = "<leader>dc", desc = "delete comment" },
				},
				submit_win = {
					approve_review = { lhs = "<C-a>", desc = "approve review" },
					comment_review = { lhs = "<C-m>", desc = "comment review" },
					request_changes = { lhs = "<C-r>", desc = "request changes" },
				},
				review_diff = {
					add_review_comment = { lhs = "<leader>ca", desc = "add review comment on line" },
					add_review_suggestion = { lhs = "<leader>sa", desc = "add suggestion on line" },
					close_review_tab = { lhs = "<leader>vq", desc = "close review diff" },
					select_next_entry = { lhs = '<C-n>', desc = 'next changed file' },
					select_prev_entry = { lhs = '<C-p>', desc = 'prev changed file' },
				},
				file_panel = {
					select_next_entry = { lhs = '<C-n>', desc = 'next changed file' },
					select_prev_entry = { lhs = '<C-p>', desc = 'prev changed file' },
				},
			}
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
vim.keymap.set('n', '<leader>t', ':buffer term<TAB><CR>', {})
vim.keymap.set('i', 'hh', '<ESC>', {})
vim.keymap.set('t', 'hh', '<C-\\><C-n>', {})
vim.keymap.set('n', '<C-a>', '^', {})
vim.keymap.set('n', '<C-e>', '$', {})

-- Keymaps: Using fzf-lua for all searches
--vim.keymap.set('n', '<C-f>',      fzf.files,      { desc = "FZF Find Files" })
vim.keymap.set('n', '<leader>ff', fzf.files,      { desc = "FZF Find Files" })
vim.keymap.set('n', '<C-b>',      fzf.buffers,    { desc = "FZF Buffers" })
vim.keymap.set('n', '/',          fzf.blines,     { desc = "FZF Current Buffer Lines" })
vim.keymap.set('n', '<leader>fg', fzf.live_grep,  { desc = "FZF Live Grep" })
vim.keymap.set('n', '<leader>fh', fzf.help_tags,  { desc = "FZF Help Tags" })

-- Global Octo shortcuts
vim.keymap.set('n', '<leader>pl', ':Octo pr list<CR>', { desc = "List PRs" })
vim.keymap.set('n', '<leader>pv', ':Octo search is:pr is:open review-requested:@me<CR>', { desc = "Review Requests" })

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
vim.opt.laststatus = 0  -- Set to 0 to remove completely, or 3 for a single global line
vim.opt.cmdheight  = 0  -- Hide the command line when not in use, set to 1 to show it always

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

-- Global tracking for terminal PWD resolution
local last_term_buf = nil

-- Keep track of the most recently accessed terminal buffer
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
	desc = "Track last active terminal buffer",
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "terminal" then
			last_term_buf = ev.buf
		end
	end,
})

-- Terminal pwd resolution function (checks active buffer first, then last active terminal)
local function get_terminal_pwd()
	-- 1. If current buffer is terminal, use it; otherwise use the last known terminal buffer
	local target_buf = (vim.bo.buftype == "terminal") and vim.api.nvim_get_current_buf() or last_term_buf
	if not target_buf or not vim.api.nvim_buf_is_valid(target_buf) then
		return vim.fn.getcwd()
	end

	-- 2. Fetch the job_id specifically from target_buf
	local job_id = vim.b[target_buf].terminal_job_id
	if not job_id then return vim.fn.getcwd() end

	local pid = vim.fn.jobpid(job_id)
	if not pid then return vim.fn.getcwd() end

	local path = nil
	if vim.fn.has("linux") == 1 then
		path = vim.uv.fs_realpath("/proc/" .. pid .. "/cwd")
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
vim.keymap.set({"n", "t"}, '<C-f>', function()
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
