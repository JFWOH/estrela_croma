# ADR-0004 — Estratégia de testes

## Status
Aceito

## Data
2026-06-22

## Contexto
O projeto precisa testar lógica de jogo, cenas, eventos, input, acessibilidade e persistência.

## Decisão
Adotar estratégia test-first e selecionar o GUT v9.7.0 como framework de testes para compatibilidade direta com a versão Godot v4.7-stable instalada.

## Consequências
- Instalação do plugin na pasta `game/addons/gut`.
- Habilitação no `game/project.godot`.
- Execução automatizada e manual integrada.
- Garantia de que contratos (Save, Input, Acessibilidade, Diálogo, Fragmentos, Combate) possuem testes ou planos de teste criados antes de implementação ampla.

## Fitness check
Os testes smoke iniciais devem passar com sucesso via terminal (headless) antes de prosseguir com codificação de domínio.

