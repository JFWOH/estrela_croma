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
| REQ-004 | Rivalidade com Lysia | rivalry_contract | duelo/estado/recompensa | Sim | Implementado |
| REQ-005 | Anomalia temporal | time_anomaly_contract | troca de camada | Sim | Implementado (Sandbox 0.5 + Temporal platforms 0.9 + testes) |
| REQ-006 | Input base | input_contract | ações/remap | Sim | Implementado (Sandbox 0.5 + Testes) |
| REQ-007 | Acessibilidade mínima | accessibility_contract | settings/texto/cor | Sim | Parcial |
| REQ-008 | Save/settings | save_game_contract | save/load/defaults | Sim | Parcial |
| REQ-009 | Diálogo | dialogue_contract | sequência/condições | Sim | Implementado Parcialmente (Dialogue Sandbox 0.6 + refinos 0.7 + testes) |
| REQ-010 | Cenas jogáveis | scene_contract | load/spawn/transition | Sim | Implementado Parcialmente (Micro-Loop 0.7 + Past Hub Sandbox Foundation 0.9 + testes) |
| REQ-011 | Controle de escopo | content_scope_contract | backlog vs MVP | Sim | Pendente |

## Regras de atualização
- Cada implementação deve atualizar o status correspondente.
- Cada novo requisito deve ter contrato ou justificativa.
- Each decisão estrutural deve ter ADR.

## Registro de Dívidas Técnicas

* **Solução Temporária de Distância Lógica (150px)**: **Removida/Substituída** na Sandbox 0.2 por colisores físicos reais (`Area2D` com `CollisionShape2D` para `Hitbox` e `Hurtbox`) utilizando verificação de overlap síncrona `get_overlapping_areas()` via `ActionResolver`.
* **Pausa Temporária no DebugOverlay**: **Mantida temporariamente** na HUD sob `process_mode = Always` para suporte ao desenvolvimento da Sandbox (futuramente migrar para controlador central de estado).
* **Corrida Física no Fallback Temporal**: **Resolvida** na Sandbox 0.5.1 utilizando `test_move` com a flag `recovery_as_collision = true` associado a um congelamento físico temporário do player de 2 frames físicos durante a transição. Isso garante tempo hábil para que a engine processe a ativação diferida de colisores (`set_deferred`) e sincronize o `PhysicsServer2D` de forma 100% determinística, mantendo conformidade com as boas práticas do Godot.
* **Imortalidade Síncrona do Duelo (Hotfix 0.5.3)**: **Resolvida** com a inserção de um atraso assíncrono de 1.5s na conclusão lógica do duelo em `DuelController`, casando com os timers de deitar e bloqueio de input dos combatentes, além de banner de resultado centralizado com glassmorphism conectando à sinalização de encerramento.
* **Sistema de Diálogo de Domínio e UI (Sprint 0.6)**: **Resolvida** a base do sistema narrativo de onboarding com desacoplamento total entre DialogueLine/DialogueSequence (domínio puro) e DialogueBox (CanvasLayer com autowrap e acessibilidade). Controles de Kael e IA de Lysia congelam síncronamente durante a exibição, com suporte a diálogo pré-duelo, pós-duelo (variando por vencedor) e prologue stub (`festival_prologue_stub.tscn`).
* **Travamento de Input no Diálogo (Sprint 0.6.1)**: **Resolvido** o congelamento no primeiro diálogo mapeando tanto `keycode` quanto `physical_keycode` nas configurações de teclas do `SettingsService` (prevenindo falhas de remapeamento e layout de teclado no Godot), e adicionando teclas e ações de fallback no script do `DialogueBox` (`ui_accept`, `ui_select`, Enter, Space, E, clique esquerdo do mouse).
* **Microloop de Diálogo e Prólogo (Sprint 0.7)**: **Resolvido** o fluxo de transição interativo do prólogo do festival para o duelo sandbox via portal de colisão `Area2D` com sinal `body_entered` após os diálogos de onboarding, atualização dos textos do duelo do tutorial (pré e pós-duelo), e inserção de flash de tela ciano síncrono como gancho/foreshadowing de anomalia temporal.
* **Incidente Temporal e Past Hub Stub (Sprint 0.8)**: **Resolvidos** o foreshadowing pós-duelo com sequência estendida de 4 diálogos de incidente temporal, VFX de flash violeta e tremor de câmera seguidos por fade-to-black, com emissão do sinal `temporal_incident_triggered` no `EventBus` e transição direta para a cena placeholder `past_hub_stub.tscn`. A cena apresenta paleta quente, Kael posicionado com segurança, e objetivo "Explore o passado" ativado pós-diálogo introdutório. Para segurança de testes e estabilidade do GUT runner, a transição física é controlada via variável exportada `next_scene_path` e o callback usa weakref para evitar dereferenciamento de objetos liberados.
* **Past Hub Sandbox Foundation (Sprint 0.9)**: **Resolvidos** a fundação navegável da cena do passado `past_hub_stub.tscn`, expandindo o chão, adicionando plataformas normais e uma plataforma temporal reativa (que se desativa automaticamente na camada `present_echo` e se ativa em `past` sob comando do `TemporalLayerController`). Além disso, foi implementado o portal visual para o Templo Coral como um trigger que, ao ser cruzado por Kael, congela síncronamente o input do player e dispara diálogos informando que a entrada está selada, liberando os controles do jogador logo após.


