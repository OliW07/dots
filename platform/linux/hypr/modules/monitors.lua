-- Keep in sync with the workspace bindings in binds.lua.
local TOTAL_WORKSPACES = 9

local function is_panel(name)
    return (name:match("^eDP") or name:match("^LVDS") or name:match("^DSI")) ~= nil
end

local function panel_first(a, b)
    local pa, pb = is_panel(a), is_panel(b)
    if pa ~= pb then
        return pa
    end
    return a < b
end

local function split(names)
    local owner, ids_of = {}, {}
    local per = math.floor(TOTAL_WORKSPACES / #names)
    local extra = TOTAL_WORKSPACES % #names
    local first = 1
    for index, name in ipairs(names) do
        local size = per + (index == 1 and extra or 0)
        ids_of[name] = {}
        for id = first, first + size - 1 do
            owner[id] = name
            table.insert(ids_of[name], id)
        end
        first = first + size
    end
    return owner, ids_of
end

-- New monitor rules don't move existing workspaces.
local function move_strays(owner)
    local strays = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        local want = owner[ws.id]
        if want and ws.monitor and ws.monitor.name ~= want then
            table.insert(strays, { id = ws.id, monitor = want })
        end
    end
    if #strays == 0 then
        return
    end

    local active = hl.get_active_workspace()
    for _, stray in ipairs(strays) do
        hl.dispatch(hl.dsp.focus({ workspace = stray.id }))
        hl.dispatch(hl.dsp.workspace.move({ monitor = stray.monitor }))
    end
    if active and owner[active.id] then
        hl.dispatch(hl.dsp.focus({ workspace = active.id }))
    end
end

local function apply()
    local names = {}
    for _, mon in ipairs(hl.get_monitors()) do
        table.insert(names, mon.name)
    end
    if #names == 0 then
        return
    end
    table.sort(names, panel_first)

    local owner, ids_of = split(names)

    for _, name in ipairs(names) do
        hl.monitor({
            output   = name,
            mode     = "preferred",
            position = "auto",
            scale    = "auto",
        })

        for _, id in ipairs(ids_of[name]) do
            hl.workspace_rule({
                workspace  = tostring(id),
                monitor    = name,
                persistent = true,
            })
        end
    end

    move_strays(owner)
end

apply()

hl.on("hyprland.start", apply)
hl.on("monitor.added", apply)
hl.on("monitor.removed", apply)
