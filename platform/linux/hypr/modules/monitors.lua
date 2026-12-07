hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

local owner = {}

local function is_panel(name)
    return (name:match("^eDP") or name:match("^LVDS") or name:match("^DSI")) ~= nil
end

local function left_to_right(a, b)
    local ap, bp = a.position, b.position
    if ap.x ~= bp.x then
        return ap.x < bp.x
    end
    if ap.y ~= bp.y then
        return ap.y < bp.y
    end
    return a.name < b.name
end

local function assign(first, last, monitor)
    for id = first, last do
        if owner[id] ~= monitor.name then
            owner[id] = monitor.name
            hl.workspace_rule({
                workspace  = tostring(id),
                monitor    = monitor.name,
                persistent = true,
            })
        end
    end
end

local function apply()
    local panel
    local externals = {}
    for _, monitor in ipairs(hl.get_monitors()) do
        if is_panel(monitor.name) then
            panel = monitor
        else
            table.insert(externals, monitor)
        end
    end
    table.sort(externals, left_to_right)

    local left = externals[1] or panel
    if not left then
        return
    end
    local right = externals[2] or panel or left

    -- A/R/S/T, N/E/I/O, and G/M in binds.lua.
    assign(1, 4, left)
    assign(5, 8, right)
    assign(9, 10, panel or right)

    -- Updating the rules alone does not move existing workspaces.
    for _, ws in ipairs(hl.get_workspaces()) do
        local want = owner[ws.id]
        if want and ws.monitor and ws.monitor.name ~= want then
            hl.dispatch(hl.dsp.workspace.move({ workspace = ws.id, monitor = want }))
        end
    end
end

hl.on("hyprland.start", apply)
hl.on("config.reloaded", apply)
hl.on("monitor.layout_changed", apply)
