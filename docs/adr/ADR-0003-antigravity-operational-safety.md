# ADR-0003 — Segurança operacional na Antigravity

## Status
Aceito

## Data
2026-06-22

## Contexto
A criação inicial do projeto envolve múltiplos arquivos, estrutura de diretórios, possível instalação de plugins e execução de comandos.

## Decisão
Usar New Worktree Mode para bootstrap e geração inicial. Configurar Project com terminal em Request Review e acesso fora do workspace negado.

## Consequências
- Reduz risco de alterações destrutivas.
- Facilita revisão de diff.
- Exige mais aprovações explícitas.

## Fitness check
Antes de cada `/goal`, verificar se o trabalho é estrutural. Se sim, usar New Worktree Mode.
