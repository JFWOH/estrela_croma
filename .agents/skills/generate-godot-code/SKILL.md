---
name: generate-godot-code
description: Gera código Godot/GDScript em pequenas fatias, respeitando contratos, testes, cenas modulares e rastreabilidade.
---

# Generate Godot Code

## Quando usar
Use somente após contratos e estratégia de testes estarem definidos.

## Regras
- Implementar menor fatia funcional.
- Criar lógica testável fora de cenas quando possível.
- Usar placeholder assets.
- Não criar singletons/autoloads sem ADR ou justificativa.
- Atualizar `TRACEABILITY.md`.

## Ordem
1. Ler contrato.
2. Criar teste/test plan.
3. Implementar domínio.
4. Integrar cena.
5. Validar.
6. Reportar diff e riscos.
