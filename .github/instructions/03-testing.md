## Testing

### TDD Cycle
- Red: escreva teste que falha
- Green: código mínimo pra passar
- Refactor: melhore sem quebrar

### Test Structure (AAA)
- Arrange: prepara dados e contexto
- Act: executa a ação testada
- Assert: verifica o resultado

### Good Tests
- Isolados: sem dependência externa (mock/stub)
- Rápidos: milissegundos, não segundos
- Determinísticos: mesmo resultado sempre
- Legíveis: nome descreve o cenário
- test_nome_da_funcao_deve_comportamento_esperado

### Cobertura
- Testes unitários: 80%+ de cobertura
- Testes de integração: fluxos críticos
- Testes E2E: jornadas completas do usuário
- Mocks só para fronteiras do sistema (IO, rede, banco)
