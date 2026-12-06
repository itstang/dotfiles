-- Floating confirm dialog (replaces vim.fn.confirm; used by mini.files)
local orig_confirm = vim.fn.confirm
local ns = vim.api.nvim_create_namespace("confirm")

vim.fn.confirm = function(msg, choices, default, type)
	if #vim.api.nvim_list_uis() == 0 then return orig_confirm(msg, choices, default, type) end
	choices, default = choices or "&Ok", default or 1

	local hotkeys, buttons, ranges = {}, "", {}
	for i, choice in ipairs(vim.split(choices, "\n", { plain = true })) do
		hotkeys[(choice:match("&(.)") or choice:sub(1, 1)):lower()] = i
		local label = " " .. choice:gsub("&(.)", i == default and "[%1]" or "(%1)") .. " "
		if i > 1 then buttons = buttons .. "  " end
		ranges[i] = { #buttons, #buttons + #label }
		buttons = buttons .. label
	end

	local lines = vim.split(msg or "", "\n", { plain = true, trimempty = true })
	vim.list_extend(lines, { "", buttons })
	local width = 50
	for _, l in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(l) + 2)
	end
	for i, l in ipairs(lines) do
		lines[i] = string.rep(" ", math.floor((width - vim.fn.strdisplaywidth(l)) / 2)) .. l
	end

	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

	local pad = #lines[#lines] - #buttons
	for i, r in ipairs(ranges) do
		vim.api.nvim_buf_set_extmark(buf, ns, #lines - 1, pad + r[1], {
			end_col = pad + r[2],
			hl_group = i == default and "Visual" or "CursorLine",
		})
	end

	local win = vim.api.nvim_open_win(buf, false, {
		relative = "editor",
		style = "minimal",
		border = "rounded",
		title = " Confirm ",
		title_pos = "center",
		zindex = 250,
		width = width,
		height = #lines,
		row = math.floor((vim.o.lines - #lines) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2),
	})
	vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder"
	vim.cmd.redraw()

	local result
	while result == nil do
		local ok, key = pcall(vim.fn.getcharstr)
		if not ok or key == "\27" then
			result = 0 -- <Esc> / <C-c>
		elseif key == "\r" then
			result = default -- <CR>
		else
			result = hotkeys[key:lower()]
		end -- hotkey, else keep waiting
	end

	vim.api.nvim_win_close(win, true)
	return result
end
