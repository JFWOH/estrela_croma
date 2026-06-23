# Test Plan — Input e Controles

Este plano de testes especifica as validações para garantir controle consistente, remapeável e livre de conflitos, em conformidade com o [input_contract.md](file:///G:/PROJETOS%20ANTIGRAVITY%20GERAL/estrela_croma/docs/contracts/input_contract.md).

## Casos de Teste Unitários

### UT-INP-01: Registro de Ações Padrão no InputMap
- **Objetivo**: Validar se todas as ações mínimas exigidas pelo contrato de controle estão registradas no InputMap global do Godot.
- **Passos**:
  1. Carregar o jogo ou inicializar a suite de testes.
  2. Verificar no `InputMap` as seguintes ações:
     - `move_left`, `move_right`, `move_up`, `move_down`
     - `jump`
     - `attack_primary`
     - `ability_primary`
     - `interact`
     - `pause`
     - `temporal_shift`
  3. Assertar que `InputMap.has_action(action)` retorna `true` para todas.

### UT-INP-02: Remapeamento e Prevenção de Conflito
- **Objetivo**: Garantir que remapear uma tecla atualiza o InputMap correspondente e que conflitos de tecla idêntica são identificados ou tratados.
- **Passos**:
  1. Alterar a tecla da ação `jump` para `KEY_ENTER` através do `SettingsService.set_input_key("jump", KEY_ENTER)`.
  2. Assertar que a tecla física vinculada à ação `jump` no Godot é exclusivamente `KEY_ENTER`.
  3. Tentar vincular `KEY_ENTER` a outra ação ativa (ex: `interact`).
  4. Assertar que o sistema previne o mapeamento duplicado ou limpa o mapeamento anterior da ação conflitante.

---

## Casos de Teste de Integração

### IT-INP-03: Persistência do Remap
- **Objetivo**: Assegurar que ao alterar e salvar um mapeamento de controles, a nova configuração persiste entre sessões de jogo.
- **Passos**:
  1. Configurar `interact` para a tecla `KEY_Q`.
  2. Chamar `SettingsService.save_settings()`.
  3. Reinicializar o `SettingsService` (simulando reinício de jogo).
  4. Chamar `SettingsService.load_settings()`.
  5. Assertar que `SettingsService.get_input_key("interact")` retorna `KEY_Q`.
  6. Assertar que o `InputMap` do Godot foi atualizado dinamicamente com a nova tecla física.
