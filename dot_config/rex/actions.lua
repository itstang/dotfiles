local terminal = "com.superlogical.terminal"
local shell = terminal .. ".shell"

local function foreground_cwd(ctx)
	local process, err = rex.block.call(terminal, "process", { block_id = ctx.block_id })
	if err ~= nil then
		error(err, 0)
	end
	return process.foreground and process.foreground.cwd
end

rex.action({
	name = "lazygit",
	title = "Open Lazygit",
	run = function(ctx)
		local _, err = rex.session.new_layer({
			bounds = { 0.225, 0.2, 0.55, 0.6 },
			focus = true,
			layout = rex.layout.block({
				flavor = shell,
				options = { cwd = foreground_cwd(ctx), command = { "lazygit" } },
			}),
		})
		if err ~= nil then
			error(err, 0)
		end
	end,
})

-- Native file picker used by the Pi edited-files extension.
rex.action({
	name = "edited_files_pick",
	title = "Pick file modified by Pi",
	args = { items = "array" },
	run = function(ctx, args)
		local chosen, why, detail = rex.ui.pick({
			title = "Files modified by Pi",
			placeholder = "Filter modified files",
			confirm = "Open",
			items = args.items or {},
		})
		return { id = chosen, reason = why, detail = detail }
	end,
})

-- Switch between the two most recently focused tabs in this session.
rex.action({
	name = "toggle_recent_tab",
	title = "Toggle Recent Tab",
	description = "Switch between the last two tabs focused in this session.",
	category = "Tab",
	run = function(ctx, args)
		local view, err = rex.session.view({})
		if err ~= nil then
			error(err, 0)
		end
		local window_id = view.active_window_id
		if window_id == nil then
			return
		end
		local result, err = rex.call("focus_history.reverse", {
			session_id = view.session_id,
			not_window_id = window_id,
		})
		if err ~= nil then
			error(err, 0)
		end
		return result
	end,
})
