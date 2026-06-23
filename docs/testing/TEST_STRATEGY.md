# Test Strategy — Estrela Croma

## Princípio
Contratos antes da implementação. Testes antes da implementação ampla.

## Framework

- **Framework Escolhido**: GUT (Godot Unit Test) v9.7.0
- **Motivo**: Compatibilidade total com a versão Godot v4.7-stable instalada no ambiente local (`H:\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64_console.exe`).
- **Escopo**:
  - Unit tests em GDScript.
  - Testes parametrizados e doubles/stubs/spies.
  - Execução via editor Godot e CLI (modo headless).
  - Exportação de relatórios JUnit XML.


## Camadas de teste

### Unit
- contratos de fragmentos;
- combate base;
- habilidades;
- save/settings;
- input mapping.

### Integration
- coleta de fragmento desbloqueia habilidade;
- duelo altera rivalidade;
- troca temporal preserva estado;
- acessibilidade salva preferências.

### Scene tests
- cena principal carrega;
- player instancia;
- templo Coral carrega;
- UI de diálogo abre/fecha;
- menu de configurações persiste valores.

## Regra para o agente
Antes de implementar um sistema central, criar teste ou test plan mínimo referenciando contrato.

## Critérios de aceite do MVP
- Testes de domínio críticos passam.
- Falhas conhecidas são registradas com severidade e plano.
- Relatório de teste deve ser gerável via CLI quando CI for configurado.
