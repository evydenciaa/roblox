--!strict
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Linha13Hud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 10)
panel.Size = UDim2.new(0.88, 0, 0, 68)
panel.BackgroundColor3 = Color3.fromRGB(9, 16, 23)
panel.BackgroundTransparency = 0.09
panel.BorderSizePixel = 0
panel.Parent = gui
local bounds = Instance.new("UISizeConstraint")
bounds.MaxSize = Vector2.new(450, 68)
bounds.Parent = panel
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

local function row(y: number, size: number, color: Color3): TextLabel
    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12, y)
    label.Size = UDim2.new(1, -24, 0, size + 4)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3, label.TextScaled, label.Text = color, true, ""
    label.Parent = panel
    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MaxTextSize = size
    constraint.Parent = label
    return label
end

local mint = Color3.fromRGB(100, 255, 208)
local alert = Color3.fromRGB(255, 145, 101)
local header = row(7, 15, mint)
local hint = row(30, 21, Color3.fromRGB(245, 248, 248))
local messages: { [string]: string } = {
    Radio = "Atenda o rádio para começar",
    A = "Religue A  •  perto do rádio",
    B = "Religue B  •  centro da plataforma",
    C = "Religue C  •  perto da saída",
    Exit = "Acione a saída para salvar o grupo!",
    Won = "Vocês escaparam. Ele ficou na estação.",
    Lost = "O último passageiro chegou.",
}

local tickTask: thread? = nil
local function draw()
    tickTask = nil
    local value = workspace:GetAttribute("StationTarget")
    local target = if type(value) == "string" then value else ""
    local deadline = tonumber(workspace:GetAttribute("StationDeadline")) or 0
    local progress = tonumber(workspace:GetAttribute("StationProgress")) or 0
    local text = "LINHA 13    /    ÚLTIMO TURNO"
    local urgent = target == "Lost"
    if deadline > 0 then
        local left = math.max(0, deadline - workspace:GetServerTimeNow())
        local seconds = math.ceil(left)
        text = string.format("LINHA 13     •     %d/3 RELÉS     •     00:%02d", progress, seconds)
        urgent = seconds <= 10
        if left > 0 then
            tickTask = task.delay(math.max(0.05, left - seconds + 1), draw)
        end
    elseif target == "Won" or target == "Lost" then
        text = "LINHA 13    /    NOVA RODADA EM BREVE"
    end
    header.TextColor3 = if urgent then alert else mint
    header.Text = text
    hint.Text = messages[target] or "Aguardando a estação…"
end

local function refresh()
    if tickTask then
        task.cancel(tickTask)
    end
    tickTask = task.defer(draw)
end

for _, key in { "StationTarget", "StationDeadline", "StationProgress" } do
    workspace:GetAttributeChangedSignal(key):Connect(refresh)
end
refresh()
