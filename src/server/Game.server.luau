--!strict
local Players = game:GetService("Players")
local Round = require(script.Parent.Round)
local Station = require(script.Parent.Station)

local random = Random.new()
local function fresh(): Round.State
    return Round.new(random:NextInteger(1, Round.routeCount))
end

local state = fresh()
local cooldown: { [Player]: number } = {}
local pending: thread? = nil
local render: (string?, number, boolean) -> ()

local function show()
    local target = Round.target(state)
    render(target, state.restored, state.phase == "Lost")
    local active = state.phase == "Hunt" or state.phase == "Escape"
    workspace:SetAttribute("StationDeadline", if active then state.deadline else 0)
    workspace:SetAttribute("StationProgress", state.restored)
    workspace:SetAttribute("StationTarget", target or state.phase)
end

local function clearTimer()
    if pending then
        task.cancel(pending)
        pending = nil
    end
end

local function reset()
    clearTimer()
    table.clear(cooldown)
    state = fresh()
    for i, player in Players:GetPlayers() do
        local character = player.Character
        if character and character.PrimaryPart then
            local seat = (i - 1) % 4
            local row = math.floor((i - 1) / 4) % 2
            character:PivotTo(CFrame.new((seat - 1.5) * 4, 4, 29 + row * 4))
        end
    end
    show()
end

-- Um único temporizador por servidor. Acionar um relé não prorroga o prazo.
local function advance(action: string?)
    local now = workspace:GetServerTimeNow()
    local nextState = Round.step(state, now, action)
    if nextState ~= state then
        state = nextState
        show()
    end
    if state.phase == "Won" or state.phase == "Lost" then
        clearTimer()
        pending = task.delay(Round.resetDelay, function()
            pending = nil
            reset()
        end)
    elseif state.phase ~= "Ready" and not pending then
        pending = task.delay(math.max(state.deadline - now, 0), function()
            pending = nil
            advance(nil)
        end)
    end
end

local function interact(player: Player, action: string, panel: Part)
    if player.Parent ~= Players or Round.target(state) ~= action then
        return
    end
    local now = os.clock()
    if now < (cooldown[player] or 0) then
        return
    end
    cooldown[player] = now + 0.35
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
        return
    end
    -- Origem e destino são instâncias conhecidas pelo servidor.
    if (root.Position - panel.Position).Magnitude <= 10 then
        advance(action)
    end
end

render = Station.create(interact)
show()
Players.PlayerRemoving:Connect(function(player)
    cooldown[player] = nil
    task.defer(function()
        if #Players:GetPlayers() == 0 then
            reset()
        end
    end)
end)
