# Godot Project Layout Recomendado

## Opção preferencial
Manter o projeto Godot em `game/`, preservando documentação e configuração de agentes fora da raiz importável da engine.

```text
game/
  project.godot
  scenes/
    core/
    characters/
    levels/
    ui/
  scripts/
    domain/
    gameplay/
    infrastructure/
    ui/
  assets/
    placeholder/
    audio/
    art/
  tests/
    unit/
    integration/
    scene/
docs/
.agents/
prompts/
```

## Convenções
- Pastas e arquivos: `snake_case`.
- Nodes: `PascalCase`.
- Cenas pequenas e componíveis.
- Assets de terceiros em `addons/` ou com justificativa documentada.
- Lógica testável separada de apresentação sempre que possível.

## Autoloads
Permitidos apenas para responsabilidades globais claras:
- event bus;
- game state mínimo;
- save service;
- settings service.

Todo autoload deve ter contrato e teste.
