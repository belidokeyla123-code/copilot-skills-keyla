## Code Style & Quality

### Mentalidade
- Código é escrito uma vez, lido 100x — otimize para leitura
- Nomes revelam intenção, sem abreviações
- Funções fazem uma coisa só (< 20 linhas)
- Remova código morto, não comente código

### Naming
- Nomes devem revelar intenção (ex: `dias_uteis`, não `d`)
- Booleanos: `is_ativo`, `has_permissao`, `can_executar`
- Constantes em MAIÚSCULAS: `MAX_RETRIES = 3`
- Funções iniciando com verbo: `calcular_total()`, `validar_cpf()`

### Functions
- Máximo 20 linhas por função
- Type hints em todas assinaturas
- Cada função faz exatamente uma coisa
- Prefira funções puras (sem efeito colateral)

### SOLID
- S: Responsabilidade única
- O: Aberto pra extensão, fechado pra modificação
- L: Substituição de Liskov
- I: Segregação de interfaces
- D: Inversão de dependência (dependa de abstrações)
