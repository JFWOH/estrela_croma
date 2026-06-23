# Workflow: Validate Harness

Slash command: `/validate-harness`

## Objetivo
Validar se o workspace está pronto para bootstrap/generation.

## Passos
1. Ler `README.md`, `PROJECT_BRIEF.md`, `AGENTS.md`, `GEMINI.md`.
2. Verificar se Skills usam `.agents/skills/<skill>/SKILL.md` com frontmatter.
3. Verificar contracts mínimos.
4. Verificar ADRs mínimos.
5. Verificar estratégia de testes.
6. Verificar Project Settings recomendados.
7. Verificar `.gdignore` se aplicável.
8. Reportar BLOCKER/HIGH/MEDIUM/LOW.

## Saída
- Status: READY | READY_WITH_WARNINGS | BLOCKED.
- Lista de correções.
- Próximo comando recomendado.
