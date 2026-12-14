local FLOAX = {
	bounds = { 0.1, 0.1, 0.8, 0.8 }, -- In the format of { x, y, width, height }
}

local FLOAX_LABEL = "floax"
local TERMINAL_FLAVOR = "com.superlogical.terminal.shell"

local floax_layer_ids = {}

-- Validate floating layer bounds
local function validate_bounds(bounds)
	if
		type(bounds) ~= "table"
		or bounds[1] == nil
		or bounds[2] == nil
		or bounds[3] == nil
		or bounds[4] == nil
		or bounds[5] ~= nil
	then
		return false, "expected { x, y, width, height }"
	end

	local x = bounds[1]
	local y = bounds[2]
	local width = bounds[3]
	local height = bounds[4]

	local values = {
		{ name = "x", value = x },
		{ name = "y", value = y },
		{ name = "width", value = width },
		{ name = "height", value = height },
	}

	for _, item in ipairs(values) do
		if type(item.value) ~= "number" then
			return false, item.name .. " must be a number"
		end

		if item.value < 0 or item.value > 1 then
			return false, item.name .. " must be between 0 and 1"
		end
	end

	if width <= 0 or height <= 0 then
		return false, "width and height must be greater than 0"
	end

	if x + width > 1 or y + height > 1 then
		return false, "bounds extend outside the window"
	end

	return true
end

local bounds_ok, bounds_err = validate_bounds(FLOAX.bounds)
if not bounds_ok then
	rex.log("error", "floax: invalid bounds: " .. bounds_err)
end

-- Get the current terminal pane's working directory
local function get_current_pane_cwd()
	local result, err = rex.block.call("com.superlogical.terminal", "pwd", {})

	if not result or not result.pwd then
		rex.log("warn", "floax: couldn't get pane directory: " .. tostring(err))

		return os.getenv("HOME")
	end

	local cwd = result.pwd

	cwd = cwd:gsub("^file://[^/]*", "")

	cwd = cwd:gsub("%%(%x%x)", function(hex)
		return string.char(tonumber(hex, 16))
	end)

	return cwd
end

-- Get the currently active rex window
local function get_active_window()
	local view, err = rex.session.view({})

	if not view then
		return nil, err
	end

	for _, window in ipairs(view.windows or {}) do
		if window.window_id == view.active_window_id then
			return window
		end
	end

	return nil, "active window not found"
end

-- Check whether a layer is floax by remembered id or by block label
local function is_floax_layer(layer)
	if layer.layer_id and floax_layer_ids[layer.layer_id] then
		return true
	end

	for _, block in ipairs(layer.blocks or {}) do
		if block.label == FLOAX_LABEL and block.flavor == TERMINAL_FLAVOR then
			return true
		end
	end

	return false
end

-- Find floax inside the specified window
local function get_floax_layer(window)
	local found = nil

	for _, layer in ipairs(window.layers or {}) do
		if layer.kind == "floating" and is_floax_layer(layer) then
			if found then
				return nil, "multiple floax layers found in this window"
			end

			found = layer
		end
	end

	return found
end

-- Create a new floax for the specified window
local function create_floax(window_id)
	local cwd = get_current_pane_cwd()

	local result, err = rex.session.new_layer({
		window_id = window_id,
		bounds = FLOAX.bounds,
		focus = true,

		layout = rex.layout.block({
			flavor = TERMINAL_FLAVOR,
			label = FLOAX_LABEL,
			options = {
				cwd = cwd,
			},
		}),
	})

	if not result then
		rex.log("error", "floax: creation failed: " .. tostring(err))
		return
	end

	if result.layer_id then
		floax_layer_ids[result.layer_id] = true
	end
end

-- Toggle floax in the currently active window
rex.action({
	name = "floax",
	title = "Toggle Floating Terminal",
	description = "Toggle a persistent floating terminal",

	run = function()
		if not bounds_ok then
			return
		end

		local window, err = get_active_window()

		if not window then
			rex.log("error", "floax: " .. tostring(err))
			return
		end

		local layer, layer_err = get_floax_layer(window)

		if layer_err then
			rex.log("error", "floax: " .. tostring(layer_err))
			return
		end

		if not layer then
			create_floax(window.window_id)
			return
		end

		local minimized = layer.state == "minimized"

		local result, err = rex.session.set_layer_state({
			layer_id = layer.layer_id,
			state = minimized and "normal" or "minimized",
			focus = minimized,
		})

		if not result then
			rex.log("error", "floax: toggle failed: " .. tostring(err))
		end
	end,
})
