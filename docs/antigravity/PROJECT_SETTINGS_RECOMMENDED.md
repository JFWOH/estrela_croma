# Project Settings Recomendados — Antigravity

## Objetivo
Configurar o Project para maximizar segurança e previsibilidade durante geração autônoma do jogo.

## Configuração recomendada

### Project boundary
- Adicionar apenas a pasta do repositório do jogo ao Project.
- Não adicionar pastas pessoais, downloads, home directory ou outros repositórios não relacionados.

### Terminal Execution Policy
Recomendado: `Request Review`.

Motivo: comandos de engine, dependências e geração podem modificar muitos arquivos. Aprovação explícita reduz risco.

### Outside Workspace File Access
Recomendado: `Always Deny`.

Motivo: o agente não precisa acessar arquivos fora do repositório para gerar o jogo.

### Sandbox Mode
Recomendado: habilitar quando disponível.

Motivo: isolamento adicional para comandos de terminal.

### Strict Mode
Recomendado no bootstrap inicial e ao revisar código de terceiros.

### Browser
- Usar `/browser` apenas quando necessário.
- Preferir allowlist para documentação oficial:
  - `antigravity.google`
  - `docs.godotengine.org`
  - `godot-gdunit-labs.github.io`
  - `gut.readthedocs.io`
  - `gameaccessibilityguidelines.com`

### Permissions
- Não persistir permissões amplas durante bootstrap.
- Permitir comandos específicos somente após entendimento do impacto.

## Checklist antes de iniciar `/goal`
- [ ] Project aponta somente para o repositório correto.
- [ ] Terminal está em Request Review.
- [ ] Acesso fora do workspace está negado.
- [ ] New Worktree Mode selecionado.
- [ ] Contratos foram lidos.
- [ ] Estratégia de testes foi confirmada.
