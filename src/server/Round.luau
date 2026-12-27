--!strict
-- Máquina de estados pura. O relógio e as interações vêm do servidor.
local Round = {}
Round.limit = 45
Round.resetDelay = 7
local routes = { "ABC", "ACB", "BAC", "BCA", "CAB", "CBA" }
Round.routeCount = #routes

export type Phase = "Ready" | "Hunt" | "Escape" | "Won" | "Lost"
export type State = {
    phase: Phase,
    route: string,
    restored: number,
    deadline: number,
}

function Round.new(index: number): State
    assert(routes[index], "rota inválida")
    return { phase = "Ready", route = routes[index], restored = 0, deadline = 0 }
end

function Round.target(state: State): string?
    if state.phase == "Ready" then
        return "Radio"
    elseif state.phase == "Hunt" then
        return string.sub(state.route, state.restored + 1, state.restored + 1)
    elseif state.phase == "Escape" then
        return "Exit"
    end
    return nil
end

-- Uma nova referência significa uma transição. O tempo vence em caso de empate.
function Round.step(state: State, now: number, action: string?): State
    local target = Round.target(state)
    if not target then
        return state
    end
    if state.phase ~= "Ready" and now >= state.deadline then
        local lost = table.clone(state)
        lost.phase = "Lost"
        return lost
    end
    if action ~= target then
        return state
    end
    local nextState = table.clone(state)
    if state.phase == "Ready" then
        nextState.phase = "Hunt"
        nextState.deadline = now + Round.limit
    elseif state.phase == "Hunt" then
        nextState.restored += 1
        if nextState.restored == #state.route then
            nextState.phase = "Escape"
        end
    else
        nextState.phase = "Won"
    end
    return nextState
end

return table.freeze(Round)
