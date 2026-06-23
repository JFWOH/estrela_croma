# Contract — Cenas e Navegação

## Tipos de cena
- boot;
- menu;
- festival/prologue;
- duel_arena;
- past_hub;
- temple_coral;
- ui_overlay.

## Regras
- Toda cena jogável deve ter spawn point.
- Toda transição deve declarar origem, destino e payload mínimo.
- Cena não deve depender de asset definitivo para funcionar.

## Testes mínimos
- cena carrega sem erro;
- player instancia no spawn;
- transição troca cena corretamente;
- ausência de asset placeholder não causa crash.
