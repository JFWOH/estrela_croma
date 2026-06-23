# Contract — Save Game e Settings

## Escopo MVP
Persistir configurações e progresso mínimo da vertical slice.

## Dados mínimos
- fragmentos coletados;
- habilidades desbloqueadas;
- estado de rivalidade;
- cena/checkpoint atual;
- configurações de input;
- configurações de áudio/acessibilidade.

## Regras
- Save deve ter versão de schema.
- Load deve tolerar campos ausentes com defaults seguros.
- Dados inválidos não devem quebrar boot do jogo.

## Testes mínimos
- salvar e carregar progresso;
- carregar save sem campo opcional;
- rejeitar ou reparar save inválido;
- migrar schema simples se versão mudar.
