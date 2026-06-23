# Contract — Fragmentos Prismáticos

## Entidade
`PrismaticFragment`

## IDs válidos
- `coral`
- `ambar`
- `jade`
- `safira`
- `ametista`
- `onix`
- `citrino`

## Campos
- `id`: string enum.
- `element`: string enum.
- `ability_id`: string.
- `collected`: boolean.

## Eventos
- `fragment_collected(fragment_id)`
- `ability_unlocked(ability_id)`

## Invariantes
- Um fragmento só pode ser coletado uma vez.
- Coleta duplicada não duplica recompensa.
- Toda coleta válida desbloqueia exatamente uma habilidade.

## Testes mínimos
- Coleta marca `collected=true`.
- Coleta emite evento.
- Coleta duplicada é idempotente.
- Habilidade correspondente é desbloqueada.
