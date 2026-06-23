# Test Plan — Fragmentos Prismáticos

Este plano de testes especifica as asserções e fluxos de teste necessários para validar o comportamento dos Fragmentos Prismáticos em conformidade com o [fragment_contract.md](file:///G:/PROJETOS%20ANTIGRAVITY%20GERAL/estrela_croma/docs/contracts/fragment_contract.md).

## Casos de Teste Unitários

### UT-FRAG-01: Coleta Básica de Fragmento
- **Objetivo**: Garantir que a coleta de um fragmento válido marque seu estado como coletado e emita o sinal correspondente.
- **Passos**:
  1. Instanciar um `PrismaticFragment` com ID `"coral"`.
  2. Verificar que seu estado inicial é `collected = false`.
  3. Chamar a função `collect()`.
  4. Assertar que `collected` tornou-se `true`.
  5. Assertar que o sinal `EventBus.fragment_collected` foi emitido com o argumento `"coral"`.

### UT-FRAG-02: Idempotência de Coleta
- **Objetivo**: Garantir que tentativas consecutivas de coletar o mesmo fragmento não gerem efeitos colaterais duplicados.
- **Passos**:
  1. Instanciar um `PrismaticFragment` com ID `"coral"`.
  2. Chamar `collect()` pela primeira vez (espera-se sucesso e emissão de evento).
  3. Monitorar o `EventBus` para novos sinais.
  4. Chamar `collect()` pela segunda vez.
  5. Assertar que `collected` permanece `true`.
  6. Assertar que o sinal `EventBus.fragment_collected` **não** foi emitido novamente.

---

## Casos de Teste de Integração

### IT-FRAG-03: Coleta Desbloqueia Habilidade Correspondente
- **Objetivo**: Validar o fluxo completo em que a coleta de um fragmento desencadeia o desbloqueio da habilidade associada.
- **Passos**:
  1. Inicializar o `SaveService` ou repositório de habilidades.
  2. Verificar que a habilidade associada ao fragmento `"coral"` (ex: `"coral_fire"`) está com estado de bloqueada.
  3. Disparar a coleta do fragmento `"coral"`.
  4. Assertar que o evento `EventBus.ability_unlocked` foi emitido com o argumento `"coral_fire"`.
  5. Assertar que a consulta de estado ao gerenciador de habilidades retorna que `"coral_fire"` está agora desbloqueada.
