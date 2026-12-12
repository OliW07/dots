local LAPTOP = "eDP-1"
local SWAP_EXTERNALS = false

local layouts = {
    [0] = { laptop = "0x0" },
    [1] = { left = "0x0", laptop = "3440x1000" },
    [2] = { left = "0x0", right = "3440x0", laptop = "6880x1000" },
}

local function assign_workspaces(first, last, target)
    for id = first, last do
        hl.workspace_rule({ workspace = tostring(id), monitor = target, persistent = true })
        if hl.get_workspace(id) then
            hl.dispatch(hl.dsp.workspace.move({ workspace = id, monitor = target }))
        end
    end
end

local function apply()
    local externals = {}
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.name ~= LAPTOP then
            table.insert(externals, monitor.name)
        end
    end

    -- Keep monitor order independant of connection order
    table.sort(externals)
    local left, right = externals[1], externals[2]
    if SWAP_EXTERNALS and right then left, right = right, left end

    local layout = layouts[#externals]
    if left then hl.monitor({ output = left, position = layout.left }) end
    if right then hl.monitor({ output = right, position = layout.right }) end
    hl.monitor({ output = LAPTOP, position = layout.laptop })

    assign_workspaces(1, 4, left or LAPTOP)  -- ARST
    assign_workspaces(5, 8, right or LAPTOP) -- NEIO
    assign_workspaces(9, 10, LAPTOP)         -- GM
end

hl.on("hyprland.start", apply)
hl.on("config.reloaded", apply)
hl.on("monitor.layout_changed", apply)
