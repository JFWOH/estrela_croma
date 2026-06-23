# Test Plan — Acessibilidade

Este plano de testes especifica as validações necessárias para assegurar que o jogo permaneça livre de barreiras de interação comuns, em conformidade com o [accessibility_contract.md](file:///G:/PROJETOS%20ANTIGRAVITY%20GERAL/estrela_croma/docs/contracts/accessibility_contract.md).

## Casos de Teste Unitários

### UT-ACC-01: Persistência de Ajustes de Acessibilidade
- **Objetivo**: Garantir que as escolhas de remapeamento, tamanho do texto e modos de acessibilidade sejam persistidos e recuperados de forma íntegra.
- **Passos**:
  1. Alterar a configuração de tamanho de texto para `"large"` no `SettingsService`.
  2. Alterar o modo de cores para `"deuteranopia"`.
  3. Salvar as configurações.
  4. Recarregar o `SettingsService`.
  5. Assertar que o tamanho de texto retornado é `"large"`.
  6. Assertar que o modo de cores retornado é `"deuteranopia"`.

### UT-ACC-02: Canais de Volume Independentes
- **Objetivo**: Garantir que alterar um canal de áudio (Master, SFX, Music, Dialogue) não afete os valores originais dos outros canais.
- **Passos**:
  1. Definir volume de `"music"` para `0.4`.
  2. Definir volume de `"sfx"` para `0.9`.
  3. Salvar e carregar as configurações.
  4. Assertar que o volume de `"music"` é `0.4` e o de `"sfx"` é `0.9`.
  5. Assertar que o volume de `"dialogue"` permaneceu inalterado (default `0.8`).

---

## Casos de Teste de Integração

### IT-ACC-03: Feedbacks Alternativos de Gameplay (Cores/Sons)
- **Objetivo**: Validar que eventos cruciais de jogo que utilizam pistas visuais de cor ou sonoras tenham uma alternativa em texto/forma gráfica quando a acessibilidade estiver ativa.
- **Passos**:
  1. Ativar a opção `visual_cues_enabled = true` no `SettingsService`.
  2. Simular o início de um duelo com `EventBus.duel_started.emit("kael_vs_lysia")`.
  3. Verificar se há um componente de legenda, HUD em formato textual ou sinal de texto emitido em conjunto com os canais de áudio/partículas.
  4. Assertar que o feedback visual em forma de texto ou ícone foi disparado e renderizado na tela.
