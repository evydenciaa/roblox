---
name: roblox-feature
description: Crie ou corrija mecânicas de terror cooperativo, regras Luau, objetivos, interface móvel e objetos interativos nesta base Rojo. Use para implementação e revisão de mudanças no jogo.
---

# Entregar uma mecânica pequena e testável

1. Defina o efeito que o jogador deve perceber nos primeiros segundos e uma condição de falha reproduzível. Preserve a possibilidade de jogar sozinho. Evite sustos com flashes rápidos ou volume extremo. Dê uma pista visual a qualquer objetivo sonoro.
2. Leia `default.project.json` e os arquivos diretamente afetados. Para uma regra de rodada, comece por `src/server/Round.luau` e `tests/Round.spec.luau`. Para uma nova responsabilidade isolada, use `python dev.py new NomeDoModulo`. O teste gerado falha de propósito até ser substituído pela especificação real.
3. Escreva um teste pequeno antes da alteração. Injete tempo e escolhas aleatórias na lógica pura. Inclua o caminho feliz, ação repetida ou fora da ordem, limite exato do prazo e reinício. Rode `python dev.py test` e confirme a falha esperada.
4. Integre a regra em `Game.server.luau`. Valide a ação no servidor, inclusive se veio de um ProximityPrompt. Revalide o estado depois de qualquer espera. Evite criar uma conexão ou um loop permanente por rodada. Para dados transitórios, mantenha o estado local à partida.
5. Monte o cenário em `Station.luau` e feedback local em `Hud.client.luau`. Mantenha um indicador legível por toque, controle e teclado. Replique apenas mudanças. Se alterar número de painéis ou atributos, ajuste `tests/StudioSmoke.luau`.
6. Rode `python dev.py check`. Se mudar comportamento no motor, siga `roblox-playtest`. Se houver custo novo por jogador, entidade ou quadro, use também `roblox-performance`.

**Exemplo de critério de aceitação** — Dois jogadores acionam o mesmo relé. O progresso sobe uma vez, os dois veem o mesmo próximo alvo e o prazo original permanece igual. Um jogador que entrar depois recebe a etapa vigente.

Consulte as [regras de validação da Roblox](https://create.roblox.com/docs/scripting/security/client-server-boundary) para novas interações. Não adicione um framework para resolver uma única transição de estado.
