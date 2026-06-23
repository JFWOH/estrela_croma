# Contract — Input e Controles

## Objetivo
Garantir controle consistente, remapeável e testável.

## Ações mínimas
- `move_left`
- `move_right`
- `move_up`
- `move_down`
- `jump`
- `attack_primary`
- `ability_primary`
- `interact`
- `pause`
- `temporal_shift`

## Requisitos
- Suporte inicial a teclado.
- Gamepad recomendado para MVP se custo for baixo.
- Remapeamento deve ser planejado desde o início.
- A UI deve ser acessível pelo mesmo método de input principal.

## Testes mínimos
- ação existe no mapa;
- input aciona comando esperado;
- remap salva configuração;
- conflito de teclas é detectado ou prevenido.
