# Política `.gdignore`

## Objetivo
Evitar que Godot importe documentos, regras de agente, prompts e artefatos de engenharia.

## Regra preferencial
Se `project.godot` ficar dentro de `game/`, não é necessário que Godot veja `docs/`, `.agents/` e `prompts/`.

## Regra de segurança
Se `project.godot` ficar na raiz do repositório, manter arquivos `.gdignore` em:

```text
docs/.gdignore
.agents/.gdignore
prompts/.gdignore
```

## Pastas candidatas adicionais
- `production_artifacts/.gdignore`
- `reports/.gdignore`
- `build/.gdignore`
- `dist/.gdignore`

## Critério de aceite
Ao abrir o projeto na Godot, documentação e configuração de agentes não devem ser importadas como assets do jogo.
