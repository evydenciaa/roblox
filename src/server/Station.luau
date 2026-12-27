--!strict
-- Cenário compacto criado uma vez por servidor. Nenhum asset externo.
local Station = {}
local steel = Color3.fromRGB(45, 56, 62)
local tile = Color3.fromRGB(94, 110, 112)
local ink = Color3.fromRGB(12, 17, 23)
local mint = Color3.fromRGB(96, 255, 209)
local red = Color3.fromRGB(255, 64, 42)
local gold = Color3.fromRGB(243, 168, 45)
local white = Color3.fromRGB(222, 247, 237)
local neon = Enum.Material.Neon
local v = Vector3.new

local function part(parent: Instance, name: string, size: Vector3, at: Vector3,
    color: Color3, material: Enum.Material?, solid: boolean?): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position = name, size, at
    p.Anchored, p.Color, p.Material = true, color, material or Enum.Material.Metal
    p.CanCollide = solid ~= false
    p.CanTouch = false
    p.CanQuery = p.CanCollide
    p.Parent = parent
    return p
end

local function lettering(parent: Instance, words: string, tint: Color3)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text, label.TextColor3, label.TextScaled = words, tint, true
    label.TextStrokeTransparency = 0.3
    label.Parent = parent
end

local function sign(board: Part, words: string, tint: Color3)
    local face = Instance.new("SurfaceGui")
    face.Face = Enum.NormalId.Back
    face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    face.PixelsPerStud = 42
    face.LightInfluence = 0
    face.Parent = board
    lettering(face, words, tint)
end

local function light(at: Part, color: Color3, radius: number): PointLight
    local bulb = Instance.new("PointLight")
    bulb.Color, bulb.Range, bulb.Brightness = color, radius, 1.7
    bulb.Parent = at
    return bulb
end

local function buildHall(hall: Model)
    part(hall, "Roof", v(40, 1, 80), v(0, 15, 0), ink)
    for _, side in { -1, 1 } do
        part(hall, "Tiles", v(1, 15, 80), v(20 * side, 7, 0), tile, Enum.Material.Concrete)
        part(hall, "Band", v(0.3, 1.3, 80), v(19.4 * side, 6, 0), ink)
        part(hall, "Stripe", v(0.3, 0.16, 80), v(19.4 * side, 5.2, 0), gold)
        part(hall, "Wall", v(40, 15, 1), v(0, 7, 40 * side), steel)
        part(hall, "Safety", v(0.36, 0.04, 79), v(side * 9, 0.02, 0), gold, nil, false)
        part(hall, "Cable", v(0.6, 0.5, 79), v(side * 6, 13, 0), steel)
        for z = -32, 32, 16 do
            part(hall, "Pillar", v(2, 15, 2), v(18.5 * side, 7, z), steel)
            part(hall, "Mark", v(2.04, 0.45, 2.04), v(18.5 * side, 4, z), gold, nil, false)
        end
    end
    for z = -32, 32, 16 do
        part(hall, "Beam", v(39, 1, 1), v(0, 14, z), steel)
        light(part(hall, "Lamp", v(9, 0.18, 0.7), v(0, 13.35, z), white, neon), white, 24)
    end
    for z = -36, 36, 4 do
        part(hall, "Sleeper", v(1.6, 0.04, 0.55), v(0, 0.02, z), tile, nil, false)
    end
    sign(part(hall, "Line", v(14, 2.4, 0.4), v(0, 10, 13), ink), "LINHA   13", gold)
    sign(part(hall, "Gate", v(10, 2, 0.4), v(0, 9, -38), ink), "SAÍDA", mint)
    for _, x in { -2, 2 } do
        part(hall, "Door", v(3.94, 8, 0.5), v(x, 4, -38), tile)
        part(hall, "Window", v(2.4, 3, 0.35), v(x, 5, -37.7), ink)
    end
end

local function shadow(hall: Model): Model
    local figure = Instance.new("Model")
    figure.Name = "Passageiro"
    local function limb(size: Vector3, at: Vector3)
        return part(figure, "Silhouette", size, at, Color3.fromRGB(4, 5, 7), nil, false)
    end
    local coat = limb(v(2.6, 6, 1.4), v(0, 4, 0))
    figure.PrimaryPart = coat
    local mask = limb(v(1.75, 2.2, 1.6), v(0, 7.8, 0))
    mask.Shape = Enum.PartType.Ball
    for _, side in { -1, 1 } do
        limb(v(0.52, 6.2, 0.65), v(side * 1.62, 3.6, 0))
        limb(v(0.8, 1.2, 0.8), v(side * 0.65, 0.6, 0))
    end
    light(part(figure, "Signal", v(1.18, 0.14, 0.12), v(0, 7.85, 0.76), red, neon, false), red, 9)
    figure:PivotTo(CFrame.new(0, -60, 0))
    figure.Parent = hall
    return figure
end

type Switch = { panel: Part, prompt: ProximityPrompt, marker: BillboardGui, bulb: PointLight }

local function makeSwitch(hall: Model, id: string, at: Vector3, title: string, verb: string): Switch
    part(hall, "Column", v(2.8, 3, 1.7), at - v(0, 2.25, 0), steel)
    local panel = part(hall, id, v(3.1, 1.8, 2), at, ink)
    local marker = Instance.new("BillboardGui")
    marker.Size, marker.StudsOffset = UDim2.fromOffset(98, 25), v(0, 3, 0)
    marker.Enabled, marker.AlwaysOnTop, marker.Parent = false, true, panel
    lettering(marker, "▼  " .. title, mint)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText, prompt.ObjectText = verb, title
    prompt.MaxActivationDistance, prompt.HoldDuration = 10, 0.2
    prompt.Enabled, prompt.RequiresLineOfSight = false, false
    prompt.Parent = panel
    local bulb = light(panel, mint, 12)
    bulb.Enabled = false
    return { panel = panel, prompt = prompt, marker = marker, bulb = bulb }
end

function Station.create(onAction: (Player, string, Part) -> ())
    local hall = Instance.new("Model")
    hall.Name = "Linha13"
    buildHall(hall)
    local figure = shadow(hall)
    local switches: { [string]: Switch } = {
        Radio = makeSwitch(hall, "Radio", v(0, 3.8, 21), "RÁDIO", "Atender"),
        A = makeSwitch(hall, "A", v(-16, 3.8, 9), "RELÉ A", "Religar"),
        B = makeSwitch(hall, "B", v(16, 3.8, -5), "RELÉ B", "Religar"),
        C = makeSwitch(hall, "C", v(-16, 3.8, -21), "RELÉ C", "Religar"),
        Exit = makeSwitch(hall, "Exit", v(0, 3.8, -36), "SAÍDA", "Sair juntos"),
    }
    for id, switch in switches do
        switch.prompt.Triggered:Connect(function(player)
            if switch.prompt.Enabled then
                onAction(player, id, switch.panel)
            end
        end)
    end
    hall.Parent = workspace

    return function(target: string?, restored: number, lost: boolean)
        for id, switch in switches do
            local active = id == target
            switch.prompt.Enabled, switch.marker.Enabled, switch.bulb.Enabled = active, active, active
            switch.panel.Color = if active then mint else ink
            switch.panel.Material = if active then neon else Enum.Material.Metal
        end
        if lost then
            figure:PivotTo(CFrame.new(0, 4, 15))
        elseif target and target ~= "Radio" then
            figure:PivotTo(CFrame.new(5, 4, -33 + 10 * restored))
        else
            figure:PivotTo(CFrame.new(0, -60, 0))
        end
    end
end

return Station
