# ADR-0001 — Escolha inicial de engine

## Status
Proposto

## Data
2026-06-22

## Contexto
O jogo é uma aventura 2.5D com combate, cenas narrativas, templos, puzzle temporal e vertical slice iterativa.

## Decisão
Recomendar Godot 4.x como engine inicial, pendente de confirmação de plataforma final.

## Opções consideradas
### Godot 4.x
- Prós: iteração rápida, bom suporte 2D/2.5D, cenas modulares, GDScript simples.
- Contras: exige cuidado com arquitetura para projetos maiores.

### Unity
- Prós: ecossistema comercial amplo.
- Contras: maior overhead para MVP e pipeline mais pesado.

### Unreal
- Prós: alta fidelidade 3D.
- Contras: excessivo para vertical slice 2.5D inicial.

## Consequências
- Estrutura baseada em cenas.
- Testes via GdUnit4 ou GUT.
- Assets placeholder na primeira fase.

## Fitness check
Se o alvo mudar para console, multiplayer complexo ou 3D pesado, reabrir este ADR.
