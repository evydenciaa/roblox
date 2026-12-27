--!strict
-- Executar no contexto Server durante Play. Não altera o jogo.
local hall = workspace:FindFirstChild("Linha13")
assert(hall and hall:IsA("Model"), "Cenário ausente. Aguarde o início da simulação.")
local target = workspace:GetAttribute("StationTarget")
local restored = workspace:GetAttribute("StationProgress")
local deadline = workspace:GetAttribute("StationDeadline")
assert(type(target) == "string", "Falta StationTarget")
assert(type(restored) == "number" and restored >= 0 and restored <= 3, "Progresso inválido")
assert(type(deadline) == "number", "Falta StationDeadline")
local terminal = target == "Won" or target == "Lost"
local busy = not terminal and target ~= "Radio"
assert((deadline > 0) == busy, "Prazo incompatível com a fase")
assert(target ~= "Radio" or restored == 0, "O rádio não zerou o progresso")
assert((target ~= "Exit" and target ~= "Won") or restored == 3, "Saída antecipada")
local total, enabled = 0, 0
for _, item in hall:GetDescendants() do
    if item:IsA("ProximityPrompt") then
        total += 1
        local panel = assert(item.Parent)
        assert(panel:IsA("BasePart") and panel.Anchored, "Painel sem âncora")
        assert(item.Enabled == (panel.Name == target), "Prompt divergente em " .. panel.Name)
        if item.Enabled then
            enabled += 1
        end
    end
end
assert(total == 5 and enabled == (if terminal then 0 else 1), "Painéis duplicados ou incompletos")
local summary = string.format("Linha13 OK | alvo=%s | relés=%d | prompts=%d", target, restored, total)
print(summary)
return summary
