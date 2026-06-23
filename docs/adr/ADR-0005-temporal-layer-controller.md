# ADR-0005 — Temporal Layer Controller e Segurança Física de Transição

## Status
Aceito

## Data
2026-06-23

## Decisores
- Antigravity Coding Assistant
- JFWOH (Desenvolvedor)

## Contexto
O requisito `REQ-005` (Anomalia Temporal) exige que a Sandbox 0.3 suporte a transição controlada entre duas camadas temporais: `past` (passado) e `present_echo` (eco do presente).
As principais restrições técnicas envolvidas são:
1. **Acoplamento:** Não poluir o fluxo principal de gameplay do Player com código de gerenciamento de cena temporal.
2. **Segurança Física:** O Godot processa colisões dinâmicas de forma assíncrona. Alternar a colisão de objetos temporais (plataformas que aparecem/somem) pode prender o jogador dentro de um colisor que acabou de se tornar ativo, quebrando o gameplay.
3. **Persistência de Estado:** Garantir que a alternância de visibilidade e colisão ocorra de forma deferida e segura sem excluir ou recriar nós dinamicamente.

## Decisão
Tomamos a decisão de implementar um ecossistema temporal modular composto por três partes:
1. **TemporalLayerController (Autoload):** Um singleton global que gerencia o estado lógico da camada ativa (`past` / `present_echo`), processa o input mapeado (`temporal_shift` via tecla `L`) e expõe um método de requisição pública `request_shift()`, emitindo a transição via `EventBus`.
2. **TemporalObject (Componente):** Um script acoplável a qualquer nó `Node2D` que mapeia recursivamente colisores filhos (`CollisionShape2D`/`CollisionPolygon2D`) e altera sua visibilidade e colisão usando `set_deferred("disabled", ...)` de forma a sincronizar as mudanças físicas com o ciclo de física do Godot.
3. **Player Controller Fallback:** Implementação reativa no `PlayerController` que rastreia continuamente a última posição estável no solo (`last_safe_position`). Após receber a notificação de transição e aguardar a re-configuração de colisões do motor (`physics_frame`), verifica se o jogador está preso via `test_move()`. Se estiver, teletransporta o player para a `last_safe_position`, zera a velocidade física e sinaliza no `EventBus` a correção de segurança.

## Opções consideradas
### Opção A: Delegação centralizada (Decidida)
Uso de Autoload gerenciando a camada ativa e sinalizando aos componentes `TemporalObject` na cena, delegando a segurança de colisão ao script do Player Kael.
* **Prós:** Altamente modular, de baixo acoplamento e fácil reuso de plataformas na cena; testabilidade robusta do comportamento do player isoladamente.
* **Contras:** Requer que o player tenha conhecimento de sua posição segura anterior e escute sinais do EventBus.

### Opção B: Spawners e Recarregamento de Cena
Re-instanciar ou carregar novos layouts de cena a cada troca temporal.
* **Prós:** Evita problemas de colisão residual pois a física é totalmente reinicializada.
* **Contras:** Altíssimo custo de CPU/I-O de disco, perda imediata de estado dinâmico dos inimigos e fragmentos na sandbox, inviabilizando o MVP.

## Consequências
* **Positivas:**
  * O player pode andar, pular e atacar de forma independente do layout temporal.
  * O controle e a visibilidade de plataformas temporais acontecem de forma isolada através de metadados (`past_only`, `present_echo_only`, `always`).
  * Excelente segurança física. O player é teletransportado de volta em menos de 1 frame de sobreposição se ficar preso.
* **Negativas:**
  * A correção física reativa ocorre no frame seguinte ao `physics_frame` pós-transição, o que pode exibir um leve frame de sobreposição visual temporária (imperceptível na prática).

## Impacto em testes
* Exige teste unitário para validar as transições no `TemporalLayerController`.
* Exige teste de integração de ativação física diferida do `TemporalObject`.
* Exige teste de cena simulando colisão direta do player e seu reposicionamento de segurança (`test_temporal_fallback.gd`).

## Confirmação / Fitness check
Todos os testes foram implementados e passam com sucesso na suíte do GUT headless. O monitoramento contínuo da integridade do player e a emissão do sinal `player_temporal_fallback` no EventBus atuam como auditoria em tempo real da mecânica.

## Plano de reversão
Caso a detecção via `test_move` mostre-se instável em cenários complexos de movimentação, o controlador temporal poderá mover o player temporariamente para uma coordenada Z/camada de colisão neutra durante a transição, ou a transição poderá ser bloqueada se o player estiver na projeção de colisão da nova camada (bloqueio preventivo em vez de reposicionamento).
