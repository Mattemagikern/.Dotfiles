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
	{
		'AlexvZyl/nordic.nvim',
		priority = 1000,
		opts = {
			on_highlight = function(hl, palette)
				hl.Visual = { bg = palette.gray4, bold = true }
				hl.VisualNOS = { bg = palette.gray4 }
			end,
		},
	},
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local fzf = require("fzf-lua")
			fzf.setup({
				winopts = { preview = { hidden = true } }, -- Disable preview for maximum speed
			})
		end,
	},
	{ 'github/copilot.vim' },
	{ 'Junegunn/vim-easy-align' },
	{
		'nvim-treesitter/nvim-treesitter',
		branch = 'main',
		lazy = false,
		build = ':TSUpdate',
	},
	{ 'nvim-tree/nvim-web-devicons' },
	{'pwntester/octo.nvim',
	dependencies = {
		'nvim-lua/plenary.nvim',
		'ibhagwan/fzf-lua',
		'nvim-tree/nvim-web-devicons',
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

local fzf = require('fzf-lua')

local function tune_diff_hl()
	vim.api.nvim_set_hl(0, 'DiffAdd',    { bg = '#1d3b2a' })
	vim.api.nvim_set_hl(0, 'DiffDelete', { bg = '#3b1d22', fg = '#6b3138' })
	vim.api.nvim_set_hl(0, 'DiffChange', { bg = '#23262e' })
	vim.api.nvim_set_hl(0, 'DiffText',   { bg = '#37414f' })
end
vim.api.nvim_create_autocmd('ColorScheme', { pattern = '*', callback = tune_diff_hl })
tune_diff_hl()

local last_term_buf = nil

local function is_user_term(buf)
	return buf
		and vim.api.nvim_buf_is_loaded(buf)
		and vim.bo[buf].buftype == "terminal"
		and vim.bo[buf].buflisted
		and vim.bo[buf].filetype ~= "fzf"
end

vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
	desc = "Track last active terminal buffer",
	callback = function(ev)
		if is_user_term(ev.buf) then
			last_term_buf = ev.buf
		end
	end,
})

local function pick_terminal_buf()
	if is_user_term(last_term_buf) then
		return last_term_buf
	end
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if is_user_term(buf) then
			return buf
		end
	end
	return nil
end

local function normal_wins()
	return vim.tbl_filter(function(win)
		return vim.api.nvim_win_get_config(win).relative == ""
	end, vim.api.nvim_tabpage_list_wins(0))
end

local function run_cmd(cmd)
	local ok, err = pcall(vim.cmd, cmd)
	if not ok then
		vim.notify((tostring(err):gsub("^.-(E%d+:)", "%1")), vim.log.levels.ERROR)
	end
	return ok
end

local function delete_dir_bufs(keep)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if not keep[buf] and vim.api.nvim_buf_is_valid(buf) then
			local name = vim.api.nvim_buf_get_name(buf)
			if name ~= "" and vim.fn.isdirectory(name) == 1 then
				pcall(vim.api.nvim_buf_delete, buf, { force = true })
			end
		end
	end
end

local function next_listed_buf(cur_buf)
	local alt = vim.fn.bufnr("#")
	if alt > 0 and alt ~= cur_buf and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
		return alt
	end
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= cur_buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
			return buf
		end
	end
end

local function close_file_keep_term(opts)
	opts = opts or {}
	local cur_buf = vim.api.nvim_get_current_buf()
	local bt = vim.bo[cur_buf].buftype
	local is_term = bt == "terminal"
	local writable = bt == "" or bt == "acwrite"
	local bang = opts.force and "!" or ""

	if #normal_wins() > 1 or vim.wo.winfixbuf then
		run_cmd((opts.write and writable and "wq" or "q") .. bang)
		return
	end

	if opts.write and writable and vim.bo[cur_buf].modifiable then
		if not run_cmd("write" .. bang) then
			return
		end
	elseif writable and vim.bo[cur_buf].modified and not opts.force then
		vim.notify("E37: No write since last change (add ! to override)", vim.log.levels.ERROR)
		return
	end

	local term_buf = pick_terminal_buf()
	delete_dir_bufs({ [cur_buf] = true, [term_buf or -1] = true })

	local target = (not is_term and term_buf) or (not is_term and next_listed_buf(cur_buf))
	if not target then
		run_cmd("qa" .. bang)
		return
	end

	vim.api.nvim_set_current_buf(target)
	pcall(vim.api.nvim_buf_delete, cur_buf, { force = opts.force or not writable })
end

local function term_window(buf)
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_config(win).relative == ""
			and vim.api.nvim_win_get_buf(win) == buf then
			return win
		end
	end
end

local function close_all_keep_term(opts)
	opts = opts or {}
	local term_buf = pick_terminal_buf()
	if not term_buf then
		vim.cmd((opts.write and "wq" or "q") .. (opts.force and "!" or ""))
		return
	end

	local function writable(buf)
		return vim.api.nvim_buf_is_loaded(buf)
			and (vim.bo[buf].buftype == "" or vim.bo[buf].buftype == "acwrite")
	end

	if opts.write then
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if buf ~= term_buf and writable(buf) and vim.bo[buf].modified then
				local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
					vim.cmd(opts.force and "write!" or "write")
				end)
				if not ok then
					vim.notify(err, vim.log.levels.ERROR)
					return
				end
			end
		end
	end

	if not opts.force then
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if buf ~= term_buf and writable(buf) and vim.bo[buf].modified then
				local name = vim.api.nvim_buf_get_name(buf)
				vim.notify(
					"E37: No write since last change ("
						.. (name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "unnamed buffer")
						.. ", add ! to override)",
					vim.log.levels.ERROR
				)
				return
			end
		end
	end

	local win = term_window(term_buf)
	if win then
		vim.api.nvim_set_current_win(win)
	else
		win = vim.api.nvim_get_current_win()
		vim.wo[win].winfixbuf = false
		vim.api.nvim_win_set_buf(win, term_buf)
	end

	for _, w in ipairs(vim.api.nvim_list_wins()) do
		if w ~= win then
			pcall(vim.api.nvim_win_close, w, true)
		end
	end

	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= term_buf and vim.api.nvim_buf_is_valid(buf) and not is_user_term(buf) then
			pcall(vim.api.nvim_buf_delete, buf, {
				force = opts.force or opts.write or not writable(buf),
			})
		end
	end
end

vim.api.nvim_create_user_command("CloseFileKeepTerm", function(args)
	if args.bang then
		close_all_keep_term({ force = true })
	else
		close_file_keep_term()
	end
end, { bang = true })

vim.api.nvim_create_user_command("WriteCloseFileKeepTerm", function(args)
	if args.bang then
		close_all_keep_term({ write = true, force = true })
	else
		close_file_keep_term({ write = true })
	end
end, { bang = true })

vim.api.nvim_create_user_command("CloseAllKeepTerm", function(args)
	close_all_keep_term({ force = args.bang })
end, { bang = true })

vim.api.nvim_create_user_command("WriteCloseAllKeepTerm", function(args)
	close_all_keep_term({ write = true, force = args.bang })
end, { bang = true })

vim.api.nvim_create_user_command("Tq", function()
	vim.cmd("qa!")
end, {})

-- General keymaps
vim.keymap.set('n', 'db', function() close_file_keep_term() end, {})
vim.keymap.set('n', 'ZZ', function() close_all_keep_term({ write = true }) end, { desc = "Write all and close all, keep terminal" })
vim.keymap.set('n', 'ZQ', function() close_all_keep_term({ force = true }) end, { desc = "Close all without saving, keep terminal" })
vim.keymap.set('n', '<leader>e', ':e ', {})
vim.keymap.set('n', '<leader>t', function()
	local term_buf = pick_terminal_buf()
	if term_buf then
		vim.wo.winfixbuf = false
		vim.api.nvim_set_current_buf(term_buf)
	end
end, {})
vim.keymap.set({ 'i', 'x', 's' }, '<C-Space>', '<Esc>', {})
vim.keymap.set('c', '<C-Space>', '<C-c>', {})
vim.keymap.set('t', '<C-Space>', '<C-\\><C-n>', {})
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
vim.opt.scrollback  = 100000

vim.opt.diffopt:append({
	'vertical',
	'iwhite',
	'algorithm:histogram',
	'indent-heuristic',
})

vim.opt.tags          = './tags;,tags;'
vim.opt.termguicolors = true
vim.cmd.colorscheme('nordic')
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
		local ft = vim.bo[ev.buf].filetype
		if not vim.bo[ev.buf].modifiable or vim.bo[ev.buf].buftype ~= ""
			or ft == "diff" or ft == "markdown" then
			return
		end
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

vim.filetype.add({ pattern = { ['.*[jJ]enkinsfile.*'] = 'groovy' } })

local function ts_enable(buf, lang)
	if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end

vim.api.nvim_create_autocmd('FileType', {
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(ev.match)
		if not lang then
			return
		end
		local ts = require('nvim-treesitter')
		if vim.tbl_contains(ts.get_installed(), lang) then
			ts_enable(ev.buf, lang)
		elseif vim.tbl_contains(ts.get_available(), lang) then
			ts.install(lang):await(function()
				vim.schedule(function() ts_enable(ev.buf, lang) end)
			end)
		end
	end,
})

local function get_terminal_pwd()
	local target_buf = (vim.bo.buftype == "terminal")
		and vim.api.nvim_get_current_buf()
		or pick_terminal_buf()
	if not target_buf then return vim.fn.getcwd() end

	local job_id = vim.b[target_buf].terminal_job_id
	if not job_id then return vim.fn.getcwd() end

	local ok, pid = pcall(vim.fn.jobpid, job_id)
	if not ok or not pid then return vim.fn.getcwd() end

	local path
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
		if is_user_term(ev.buf) then
			delete_dir_bufs({ [ev.buf] = true })
			vim.cmd("startinsert")
		end
	end,
})

local function cmd_abbrev(lhs, rhs)
	vim.keymap.set("ca", lhs, function()
		if vim.fn.getcmdtype() ~= ":" then return lhs end
		if vim.fn.getcmdline() ~= lhs then return lhs end
		return rhs
	end, { expr = true })
end

cmd_abbrev("q",   "CloseFileKeepTerm")
cmd_abbrev("qa",  "CloseAllKeepTerm")
cmd_abbrev("wq",  "WriteCloseFileKeepTerm")
cmd_abbrev("wqa", "WriteCloseAllKeepTerm")
cmd_abbrev("x",   "WriteCloseFileKeepTerm")
cmd_abbrev("xa",  "WriteCloseAllKeepTerm")
cmd_abbrev("tq",  "Tq")

vim.opt.timeoutlen = 300
