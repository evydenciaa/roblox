# Desenvolvimento do jogo

Leia o pedido e abra só a skill relacionada em `.agents/skills/<nome>/SKILL.md`. Responda em português. O protótipo original **Linha 13** permite experimentar mecânicas de terror cooperativo. Tema, duração e capacidade ainda estão em teste.

| Tarefa | Skill |
| --- | --- |
| Criar ou corrigir objetivo, mapa, ameaça, interface, rede ou regras | `roblox-feature` |
| Reproduzir uma falha, verificar o jogo no Studio e testar com mais de um cliente | `roblox-playtest` |
| Avaliar travamentos, memória, tráfego, capacidade e prontidão para o lançamento | `roblox-performance` |

## Contratos do projeto

- Abra o repositório na raiz. Trabalhe no Git e observe o resultado no Studio. Evite editar os mesmos scripts nas duas pontas ou conectar dois agentes escritores ao mesmo place.
- Separe a lógica pura (`src/server/Round.luau`), integração com o motor (`Game.server.luau`), cenário (`Station.luau`) e apresentação (`src/client/Hud.client.luau`). Use Luau `--!strict`. O mapa de instâncias está em `default.project.json`.
- O servidor decide a ordem, o prazo e o resultado. Confira fase, jogador, personagem vivo, distância e frequência antes de aceitar interações. Trate um pedido repetido como operação sem efeito. Limpe timers e dados por jogador ao encerrar o ciclo correspondente.
- O cliente pode exibir o alvo atual, o progresso e o prazo. Preserve a rota futura no servidor. Use os atributos `StationTarget`, `StationProgress` e `StationDeadline` como contrato público.
- Para testar regras, rode `python dev.py test`. Antes de concluir, rode `python dev.py check`. Se a mudança alterar a experiência, faça playtest quando o Studio estiver conectado. Relate o que passou, o que falhou e o que ficou sem medição.
- Não versionar credenciais, perfis de usuário, dados de jogadores ou builds. Confira procedência e licença de assets, plugins e skills. Publicação da experiência, compras, mudanças em produção e escritas na Open Cloud exigem um pedido específico.

## Entrega

Registre em poucas linhas a hipótese, arquivos alterados, testes executados, riscos restantes e como reproduzir. Separe evidência do terminal, observação no Studio e medição em dispositivo real. Consulte [a seleção de ferramentas](docs/ferramentas.md) antes de propor outra dependência.
