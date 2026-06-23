# GEMINI.md — Instruções Raiz para Antigravity

## Modo recomendado
- New Worktree Mode: obrigatório para bootstrap, arquitetura, refatorações e geração inicial.
- Local Mode: permitido apenas para inspeção e documentação de baixo risco.

## Segurança
Antes de executar comandos:
- explicar finalidade;
- citar arquivos impactados;
- solicitar permissão quando necessário;
- evitar comandos destrutivos;
- respeitar Project boundary.

## Implementação
Antes de escrever código:
- indicar contrato aplicável;
- indicar teste que deve falhar primeiro;
- listar arquivos a criar/alterar;
- definir rollback.

Depois de escrever código:
- rodar testes disponíveis;
- reportar resultado;
- atualizar `docs/TRACEABILITY.md`;
- atualizar ADRs se houver decisão nova.

## Uso de comandos
- Use `/grill-me` quando houver ambiguidade.
- Use `/goal` apenas com critérios de aceite claros.
- Use `/browser` quando precisar validar documentação oficial atualizada.
