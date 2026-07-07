## Architecture & Design

### Design Principles
- Prefira composição sobre herança
- Baixo acoplamento, alta coesão
- Programe para interfaces, não para implementações
- Favor composição sobre herança

### Patterns
- Repository: abstrair persistência
- Factory: criar objetos complexos
- Strategy: algoritmos intercambiáveis
- Observer: notificar mudanças
- Adapter: integrar sistemas diferentes

### Clean Architecture
- Camadas: Presentation → Application → Domain → Infrastructure
- Dependências apontam para dentro (domínio no centro)
- Regras de negócio independentes de frameworks
- Use casos como entry points da aplicação

### API Design
- REST: recursos como substantivos, verbos HTTP como ações
- Versionamento via header Accept ou URL (/v1/)
- Paginação, filtros e sorting por query params
- Retornos padronizados: envelope `{data, error, meta}`
- Status codes corretos (200, 201, 204, 400, 401, 403, 404, 422, 500)
