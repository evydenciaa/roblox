---
name: roblox-playtest
description: Verifique o protótipo no Roblox Studio com o MCP nativo ou oriente uma sessão manual. Use para reproduzir falhas, conferir prompts, testar vitória, derrota, reinício, entrada tardia e multiplayer.
---

# Testar uma rodada no Studio

## Preparação

- Rode `python dev.py check`. Confira se o arquivo aberto é `build/Linha13.rbxlx` da revisão atual, ou se o Rojo sincronizou essa revisão. O cenário completo é criado em Play.
- Se houver MCP, descubra as ferramentas oferecidas. Use `list_roblox_studios`, identifique o place local e informe o `studio_id` correto nas chamadas. Use `get_studio_state`. Se houver dúvida sobre o alvo, pare antes de editar ou iniciar Play. Preserve uma sessão de teste que já estava aberta.
- Se o Studio não estiver acessível, execute as verificações locais possíveis e registre os cenários abaixo como pendentes. Não invente capturas, FPS, tempos ou resultados.

## Execução

1. Inicie Play com `start_stop_play` ou F5. Leia `get_console_output`. Quando `workspace.Linha13` existir, execute o conteúdo revisado de `tests/StudioSmoke.luau` com `execute_luau` no contexto `Server`. A verificação lê o estado sem alterar a partida.
2. Use controles reais ou ações de teclado e mouse disponíveis no MCP. Observe o marcador do rádio e a ação de toque. Não altere atributos ou teletransporte o personagem para simular sucesso. Capture a tela em caso de falha.
3. Passe pela matriz. Repita o teste de servidor em uma etapa intermediária, no desfecho e após o reinício. Confirme o HUD de cada cliente separadamente.
4. Obtenha os novos erros e avisos. Encerre em bloco de limpeza apenas as sessões iniciadas por você, inclusive se o teste falhar.

| Cenário | Resultado observável |
| --- | --- |
| Ficar parado antes do rádio | Sem contagem. Só o rádio habilitado. |
| Atender, seguir três marcadores e sair antes de 45 s | O mesmo prazo permanece. A saída salva o grupo. |
| Esperar 45 s após atender | Derrota. Vitória e derrota desabilitam todos os painéis por 7 s. |
| Reinício e morte do personagem | Um HUD por jogador. A rodada reinicia no rádio após o desfecho. |
| Studio em Server & Clients com 2 e depois 4 jogadores | Dois acionamentos simultâneos avançam um único relé. Todos veem a mesma contagem. |
| Entrada durante a rodada e saída do último jogador | Quem chega vê o alvo atual. Em servidor mantido aberto e vazio, o rádio volta ao início. |
| Celular emulado e aparelho físico | Botões de toque livres, texto legível e marcadores visíveis. |

Para multiplayer, use o modo [Server & Clients](https://create.roblox.com/docs/studio/testing-modes) ou uma integração já disponível que ofereça esse recurso. Adapte a matriz quando o design mudar.

**Relatório** — revisão, dispositivo, número de clientes, etapas executadas, esperado, observado, erros do console sem dados pessoais e pendências. Um teste em Luau puro não valida interface nem replicação.
