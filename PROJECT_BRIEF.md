# Project Brief — Estrela Croma: Festival dos 30 Anos

## Problema
Criar uma vertical slice de jogo original de ação-aventura 2.5D com combate, rivalidade narrativa, progressão por fragmentos e anomalias temporais.

## Entradas
- Brief narrativo fornecido pelo usuário.
- Regras do workspace.
- Contratos em `docs/contracts`.
- ADRs em `docs/adr`.
- Estratégia de testes em `docs/testing/TEST_STRATEGY.md`.

## Saídas esperadas
- Projeto inicial em Godot, se stack confirmada.
- Vertical slice jogável.
- Testes automatizados mínimos.
- Documentação atualizada.
- Rastreabilidade entre requisito, contrato, teste e implementação.

## Restrições
- Não gerar jogo completo na primeira iteração.
- Não criar assets definitivos sem autorização.
- Não adicionar dependências sem ADR.
- Não alterar escopo sem atualizar `TRACEABILITY.md`.

## Stack recomendado
- Engine: Godot 4.x.
- Linguagem: GDScript inicialmente.
- Testes: GdUnit4 ou GUT, selecionado conforme versão real do Godot.
- Plataforma inicial: desktop PC.

## MVP / Vertical slice
- Festival no presente.
- Duelo tutorial entre Kael e Lysia.
- Entrada de Malachar e viagem temporal.
- Hub mínimo no passado.
- Templo Coral completo em escala reduzida.
- Combate base.
- Puzzle temporal simples.
- Coleta do Fragmento Coral.
- Desbloqueio de habilidade Coral/Fogo.
- Cena narrativa curta com Malachar.

## Critérios de aceite
- Projeto abre sem erro na engine selecionada.
- Cena principal executável.
- Player move, ataca, recebe dano e coleta fragmento.
- Duelo tutorial tem início, fim e recompensa/resultado.
- Fragmento Coral desbloqueia habilidade de fogo.
- Sistema temporal alterna estado com segurança.
- Configurações mínimas de acessibilidade existem.
- Testes definidos em `TEST_STRATEGY.md` passam ou possuem justificativa técnica.
- `TRACEABILITY.md` atualizado.

## Insuficiente antes de produção plena
- Plataforma final.
- Engine final confirmada.
- Resolução-alvo.
- Controle principal: teclado/mouse, gamepad ou ambos.
- Duração da vertical slice.
- Nível de fidelidade visual.
- Política de assets externos.
- Framework de teste definitivo.
