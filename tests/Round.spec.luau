--!strict
local Round = require("../src/server/Round")

local function start(index: number): Round.State
    local initial = Round.new(index)
    assert(Round.target(initial) == "Radio")
    assert(Round.step(initial, 1000, nil) == initial, "não inicia por tempo")
    assert(Round.step(initial, 0, "Exit") == initial, "não aceita atalhos")
    local state = Round.step(initial, 100, "Radio")
    assert(initial.phase == "Ready" and initial.deadline == 0, "estado anterior foi alterado")
    assert(state.phase == "Hunt" and state.deadline == 100 + Round.limit)
    assert(Round.step(state, 101, "Radio") == state, "rádio não renova o prazo")
    return state
end

local seen: { [string]: boolean } = {}
for index = 1, Round.routeCount do
    local state = start(index)
    assert(not seen[state.route], "rota repetida")
    seen[state.route] = true
    for _, id in { "A", "B", "C" } do
        assert(string.find(state.route, id, 1, true), "relé ausente")
    end
    for i = 1, 3 do
        local current = assert(Round.target(state))
        assert(current == string.sub(state.route, i, i))
        assert(Round.step(state, 101, "Exit") == state)
        assert(Round.step(state, 101, "fora") == state)
        assert(Round.step(state, state.deadline, nil).phase == "Lost")
        local advanced = Round.step(state, 100 + i, current)
        assert(advanced.restored == i and advanced.deadline == state.deadline)
        assert(Round.step(advanced, 100 + i, current) == advanced, "duas ativações no mesmo instante")
        state = advanced
    end
    assert(state.phase == "Escape" and Round.target(state) == "Exit")
    local won = Round.step(state, state.deadline - 0.01, "Exit")
    local lost = Round.step(state, state.deadline, "Exit")
    assert(won.phase == "Won" and lost.phase == "Lost")
    assert(Round.step(state, state.deadline + 1, nil).phase == "Lost")
    for _, final in { won, lost } do
        assert(Round.target(final) == nil)
        assert(Round.step(final, 500, "Radio") == final)
        assert(Round.step(final, 500, nil) == final)
    end
end
assert(Round.routeCount == 6)
assert(not pcall(Round.new, 0))
print("OK • 6 rotas, prazo, empate, duplicidade, ordem, vitória e derrota")

-- Repetição determinística da lógica, sem jogadores, física ou rede.
for i = 1, 10000 do
    local gameState = Round.new(1 + i % Round.routeCount)
    for t = 1, 5 do
        gameState = Round.step(gameState, t, Round.target(gameState))
    end
    assert(gameState.phase == "Won")
end
print("OK • 10.000 rodadas lógicas independentes")
