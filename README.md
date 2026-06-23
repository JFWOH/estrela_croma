# Estrela Croma — Antigravity Workspace Seed v2

Pacote de configuração e harness para orientar a Antigravity IDE na criação do jogo **Estrela Croma: Festival dos 30 Anos**.

Esta versão v2 corrige a estrutura de Skills, adiciona políticas recomendadas de Project Settings, estratégia de testes, acessibilidade, input, save game, diálogo, validação de harness e templates de ADR.

## Objetivo
Preparar um workspace inicial para geração controlada do jogo com:

- Project boundary seguro;
- Rules persistentes em `.agents/rules`;
- Skills nativas em `.agents/skills/<skill>/SKILL.md`;
- Workflows por slash command em `.agents/workflows`;
- ADRs rastreáveis;
- Contracts-first;
- Test-first;
- Godot-oriented project layout;
- Segurança operacional para Antigravity;
- Prompts prontos para bootstrap, geração, revisão e validação.

## Uso recomendado

1. Crie um repositório Git vazio.
2. Extraia este ZIP na raiz do repositório.
3. Abra o repositório como **Project** na Antigravity.
4. Configure o Project conforme `docs/antigravity/PROJECT_SETTINGS_RECOMMENDED.md`.
5. Use **New Worktree Mode** para bootstrap e geração inicial.
6. Execute:

```text
/grill-me @workspace Quero iniciar o projeto Estrela Croma usando este harness v2. Antes de implementar, valide lacunas bloqueantes, riscos, stack e critérios de aceite.
```

7. Após alinhamento:

```text
/validate-harness @workspace
```

8. Depois:

```text
/bootstrap-game-workspace @workspace
```

9. Finalmente:

```text
/generate-game-app @workspace
```

## Política de escopo
A primeira entrega deve ser uma **vertical slice**, não o jogo completo.

Vertical slice recomendada:
- prólogo do festival;
- duelo tutorial Kael vs Lysia;
- evento de viagem temporal;
- hub mínimo no passado;
- Templo Coral;
- Fragmento Coral;
- habilidade de fogo;
- aparição de Malachar;
- testes automatizados mínimos;
- rastreabilidade atualizada.
