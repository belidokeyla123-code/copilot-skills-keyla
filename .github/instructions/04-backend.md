## Backend Development

### API & Endpoints
- Controllers finos, services gordos (regras no service)
- Validação de entrada no controller
- Tratamento de erros centralizado (middleware)
- Logs estruturados em JSON

### Database
- Migrations versionadas e reversíveis
- Queries otimizadas com índices adequados
- N+1 queries: resolva com select_related/prefetch_related (Django) ou JOINs
- Transações para operações atômicas

### Security
- Input validation sempre (nunca confie no cliente)
- SQL injection: use ORM ou queries parametrizadas
- XSS: escape output
- CSRF: tokens em formulários
- Rate limiting em endpoints públicos
- Autenticação JWT com refresh token

### Performance
- Cache em consultas frequentes (Redis)
- Paginação em listagens (offset/cursor)
- Índices de banco bem planejados
- Conexões com pool (não abrir/fechar por requisição)
- Async para I/O bound tasks
