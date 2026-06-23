# Contract — Combate Base

## Entidades
- `Combatant`
- `Hitbox`
- `Hurtbox`
- `DamageEvent`

## DamageEvent
- `source_id`
- `target_id`
- `amount`
- `element`
- `knockback`
- `critical`

## Invariantes
- HP nunca fica abaixo de zero.
- Morte/derrota emite evento único.
- I-frames evitam múltiplos hits indevidos.

## Testes mínimos
- dano reduz HP;
- dano fatal derrota entidade;
- dano durante invulnerabilidade é ignorado;
- knockback é aplicado quando definido.
