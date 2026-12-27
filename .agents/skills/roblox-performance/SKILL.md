---
name: roblox-performance
description: Investigue desempenho no celular e servidor, quedas de FPS, crescimento de memória, latência, custo de rede, capacidade para estreia e métricas de retenção do jogo Roblox.
---

# Comparar medições reproduzíveis

1. Identifique revisão, aparelho, qualidade gráfica, tipo de rede e clientes por servidor. Separe visitas acumuladas, jogadores simultâneos totais (CCU) e jogadores por instância. Para estimar instâncias use teto de CCU dividido pela ocupação média observada. Sem essa média, rotule o resultado como cenário hipotético.
2. Estabeleça uma base com a mesma rota e condições. Faça uma rodada de aquecimento e compare períodos de 60 s em espera, objetivos e reinício. Repita com 1, 2 e 4 jogadores. Observe 20 ciclos no mesmo servidor e entradas e saídas. Registre memória antes e depois, número de instâncias, tráfego por cliente, tempo de quadro de cliente e servidor e tempo até o primeiro objetivo.
3. Use [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler), Script Profiler e estatísticas do Studio. Se o MCP adicional estiver disponível e revisado, descubra seus nomes atuais antes de capturar perfis. Nunca envie dumps para serviços externos sem pedido. Não extrapole memória de celular a partir do emulador.
4. Como metas iniciais de engenharia, procure tempo de quadro p95 até 33,3 ms no aparelho de entrada e até 16,7 ms em aparelhos mais rápidos. Procure crescimento contínuo de memória, prompts, conexões ou tarefas depois dos reinícios. Use percentis só se houver amostras. Informe os valores ausentes.
5. Corrija um gargalo de cada vez. Primeiro confira timers cancelados, referências em `PlayerRemoving` e geração única de cenário. Compare a mesma cena antes e depois. Rode `python dev.py check` e repita o teste alterado no Studio.
6. Para um piloto, acompanhe entrada, rádio, primeiro relé, desfecho, segunda rodada e retorno no dia seguinte. Proponha eventos agregados, sem identificar pessoas. Não publique nem habilite telemetria externa durante uma avaliação local.

| Etapa | Clientes | Aparelho | Quadro p95 | Memória inicial/final | Rede por cliente | Erros |
| --- | --- | --- | --- | --- | --- | --- |
| Antes | — | — | — | — | — | — |
| Depois | — | — | — | — | — | — |

Entregue a tabela, a evidência do gargalo, o custo da mudança e o próximo teste. Um lote de rodadas em linha de comando mede só a lógica. Escala e descoberta exigem observação real.
