# Contract — Sistema de Rivalidade

## Estados
- `hostile`
- `competitive`
- `reluctant_ally`
- `trusted_ally`

## Eventos
- `duel_started(duel_id)`
- `duel_finished(winner, reward_id)`
- `rivalry_state_changed(old_state, new_state)`
- `combo_attack_available(combo_id)`

## Regras
- Derrota em duelo não bloqueia progressão principal.
- Vitória concede recompensa definida.
- Rivalidade evolui por eventos narrativos, não por alteração arbitrária.

## Testes mínimos
- duelo inicia estado correto;
- duelo finaliza com winner;
- recompensa é concedida uma vez;
- diálogo reflete estado de rivalidade.
