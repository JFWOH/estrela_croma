# Contract — Diálogo e Narrativa

## Entidades
- `DialogueLine`
- `DialogueChoice`
- `DialogueSequence`

## Campos mínimos de DialogueLine
- `speaker_id`
- `text_key`
- `portrait_id` opcional
- `emotion` opcional
- `conditions` opcional

## Requisitos
- Texto deve poder avançar manualmente.
- Diálogo deve suportar estado de rivalidade.
- Chaves de texto devem permitir localização futura.

## Testes mínimos
- sequência inicia e finaliza;
- linha exibe speaker correto;
- condição por rivalidade seleciona variação correta;
- jogador consegue avançar no próprio ritmo.
