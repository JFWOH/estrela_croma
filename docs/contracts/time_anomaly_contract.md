# Contract — Anomalias Temporais

## Camadas
- `past`
- `present_echo`

## Operações
- alternar layout temporal;
- revelar eco do futuro;
- aplicar modificador temporal em inimigos;
- preservar posição segura do jogador.

## Invariantes
- Alternância não deve prender o player em colisão inválida.
- Estado de objetos persistentes deve sobreviver à troca.
- Objetos inativos não devem ser destruídos sem regra explícita.

## Testes mínimos
- troca temporal altera camada ativa;
- player é reposicionado para fallback se necessário;
- inimigos temporais preservam contrato de combate.
