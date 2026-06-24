# Traceability Matrix

## Fatos fornecidos pelo usuário
- Reino de Luminária.
- Herói lendário Sir Aldric.
- Antagonista histórico Lord Vorlag.
- Artefato Coração de Astra.
- Protagonista Kael.
- Rival Lysia.
- Antagonista Malachar.
- Estrela Croma Arco-Íris.
- 7 Fragmentos Prismáticos.
- Templos elementais.
- Anomalias temporais.
- Poder Prismático.
- Dois finais possíveis.

## Requisitos derivados

| ID | Requisito | Contrato | Teste esperado | MVP | Status |
|---|---|---|---|---|---|
| REQ-001 | Coletar fragmentos | fragment_contract | coleta/desbloqueio | Sim | Implementado (Domínio + Testes) |
| REQ-002 | Habilidade Coral/Fogo | ability_contract | unlock/execute/cooldown | Sim | Implementado (Domínio + Testes) |
| REQ-003 | Combate base | combat_contract | dano/derrota/i-frame | Sim | Implementado (Domínio + Testes) |
| REQ-004 | Rivalidade com Lysia | rivalry_contract | duelo/estado/recompensa | Sim | Implementado Parcialmente (Duel Sandbox 0.4 + testes) |
| REQ-005 | Anomalia temporal | time_anomaly_contract | troca de camada | Sim | Implementado Parcialmente (Sandbox 0.3 + testes) |
| REQ-006 | Input base | input_contract | ações/remap | Sim | Implementado Parcialmente (InputMap + Sandbox + testes) |
| REQ-007 | Acessibilidade mínima | accessibility_contract | settings/texto/cor | Sim | Parcial |
| REQ-008 | Save/settings | save_game_contract | save/load/defaults | Sim | Parcial |
| REQ-009 | Diálogo | dialogue_contract | sequência/condições | Sim | Pendente |
| REQ-010 | Cenas jogáveis | scene_contract | load/spawn/transition | Sim | Implementado Parcialmente (Playable Sandbox estabilizada) |
| REQ-011 | Controle de escopo | content_scope_contract | backlog vs MVP | Sim | Pendente |

## Regras de atualização
- Cada implementação deve atualizar o status correspondente.
- Cada novo requisito deve ter contrato ou justificativa.
- Cada decisão estrutural deve ter ADR.

## Registro de Dívidas Técnicas

* **Solução Temporária de Distância Lógica (150px)**: **Removida/Substituída** na Sandbox 0.2 por colisores físicos reais (`Area2D` com `CollisionShape2D` para `Hitbox` e `Hurtbox`) utilizando verificação de overlap síncrona `get_overlapping_areas()` via `ActionResolver`.
* **Pausa Temporária no DebugOverlay**: **Mantida temporariamente** na HUD sob `process_mode = Always` para suporte ao desenvolvimento da Sandbox (futuramente migrar para controlador central de estado).
