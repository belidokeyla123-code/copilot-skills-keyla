# GitHub Copilot Instructions — Keyla Belido

## About
Instruções profissionais compiladas de 353 skills de engenharia para o GitHub Copilot.

---

## Code Style & Quality

### Mentalidade
- Código é escrito uma vez, lido 100x — otimize para leitura
- Nomes revelam intenção (nomes revelam intenção, sem abreviações)
- Funções fazem uma coisa só (< 20 linhas)
- Remova código morto, não comente código

### Naming
```python
# ❌ Ruim
d = 5; tm = get_tm(cliente); fl = [p for p in processos if p.status == fl]
# ✅ Bom
dias_uteis = 5; total_mov = get_total_movimentacoes(cliente)
```

### Functions
- Extrair em funções pequenas, cada uma com responsabilidade única
- Máximo 20 linhas por função
- Type hints/presença de tipos em todas assinaturas

### SOLID na Prática
- **S**: Responsabilidade única — não faça tudo numa classe
- **O**: Aberto pra extensão, fechado pra modificação
- **L**: Subtipo substitui tipo base sem quebrar
- **I**: Interfaces específicas, não genéricas
- **D**: Dependa de abstrações, não implementações

### Patterns Essenciais
- Strategy, Repository, Factory, Adapter
- Injete dependências, não instancie dentro da classe

### Code Review Checklist Universal
- [ ] Nomes revelam intenção?
- [ ] Funções <= 20 linhas (threshold: 50 max, acionar alerta >50)
- [ ] Arquivos <= 500 linhas (threshold)
- [ ] Sem código comentado
- [ ] Sem except genérico / try-catch genérico
- [ ] Type hints presentes (Python) / tipos fortes (TS)
- [ ] Sem magic numbers
- [ ] Tratamento de erro adequado
- [ ] Testes para regras de negócio
- [ ] Classes com <= 20 métodos (god class threshold)
- [ ] Parâmetros <= 5 por função
- [ ] Aninhamento máximo 4 níveis
- [ ] Complexidade máxima 10 branches por função

### Anti-Patterns a Evitar
- Verb-based URLs (use nouns for resources)
- Inconsistent response formats
- Over-nesting de recursos
- Ignorar HTTP status codes apropriados
- Poor error messages (não informativas)
- Missing pagination em list endpoints
- No versioning strategy
- Exposing internal structure
- Hardcoded secrets (passwords, API keys, tokens)

---

## Architecture & Design

### Framework de Design em 6 Passos

1. **Requirements Engineering**
   - Funcionais: O que o sistema FAZ?
   - Não-funcionais: Latência? Throughput? Disponibilidade? Consistência?
   - Restrições: Orçamento? Time? Stack? Conhecimento do time?
   - Métricas de sucesso: Como medir se o design é bom?

2. **Estimativas de Escala**
   - Calcular QPS, dados por request, bytes/s, bytes/dia, bytes/mês
   - <1M records → PostgreSQL ou MySQL
   - 1M-100M → PostgreSQL com read replicas
   - >100M → CockroachDB, Spanner, DynamoDB
   - >10K writes/s → Cassandra, ScyllaDB

3. **Data Flow Design**
   ```
   [Client] → [CDN] → [Load Balancer] → [API Gateway] → [Service] → [Cache] → [DB]
   ```

4. **Component Design**
   - Cada componente: responsabilidade única, contrato, limite de recurso, estratégia de falha, métricas

5. **Data Model**
   - Modelar entidades, relacionamentos (1:N, N:N), constraints

6. **Evolution Plan**
   ```
   v1: Monolito + SQLite → protótipo
   v2: Monolito + PostgreSQL → dados reais
   v3: API separada + cache → escala de leitura
   v4: Background workers → tarefas pesadas
   v5: Microsserviços → escala horizontal
   ```

### Architecture Pattern Selection
| Team Size | Recommended |
|-----------|------------|
| 1-3 devs | Modular monolith |
| 4-10 devs | Modular monolith or service-oriented |
| 10+ devs | Consider microservices |

| Requirement | Pattern |
|-------------|---------|
| Rapid MVP | Modular Monolith |
| Independent deployment | Microservices |
| Complex domain logic | Domain-Driven Design |
| High read/write ratio diff | CQRS |
| Audit trail | Event Sourcing |
| Third-party integrations | Hexagonal/Ports & Adapters |

### Database Selection
- PostgreSQL → Default choice for most applications
- MongoDB → Document store, flexible schema
- Redis → Caching, sessions, real-time
- DynamoDB → Serverless, auto-scaling, AWS-native
- TimescaleDB → Time-series with SQL interface

### Checklist de Design Review
- [ ] Estima escala antes de dimensionar
- [ ] Define contratos antes de implementar
- [ ] Trata falhas em cada componente
- [ ] Loga em cada borda de sistema
- [ ] Cacheia o que é caro e repetido
- [ ] Indexa o que é query frequente
- [ ] Versiona API desde o dia 1
- [ ] Documenta decisões e tradeoffs (ADRs)
- [ ] Plano de rollback para cada deploy

---

## Backend Development

### API Design Principles

**Resource Naming:**
```
✅ /api/v1/users, /api/v1/user-profiles, /api/v1/orders/123/line-items
❌ /api/v1/getUsers, /api/v1/user_profiles, /api/v1/orders/123/lineItems
```

**HTTP Methods:**
- GET: Retrieve (safe, idempotent)
- POST: Create (not idempotent)
- PUT: Replace entire resource (idempotent)
- PATCH: Partial update (not necessarily idempotent)
- DELETE: Remove (idempotent)

**URL Structure:**
```
Collection: /api/v1/users
Individual: /api/v1/users/123
Nested: /api/v1/users/123/orders
Actions: /api/v1/users/123/activate (POST)
Filtering: /api/v1/users?status=active&role=admin
```

### REST Response Format
```json
{
  "data": { "id": 1, "name": "John" },
  "meta": { "requestId": "abc-123" }
}
```

### Error Response Format
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid email format",
    "details": [{ "field": "email", "message": "must be valid email" }]
  },
  "meta": { "requestId": "abc-123" }
}
```

### HTTP Status Codes
| Code | Use Case |
|------|----------|
| 200 | Success (GET, PUT, PATCH) |
| 201 | Created (POST) |
| 204 | No Content (DELETE) |
| 400 | Validation error |
| 401 | Authentication required |
| 403 | Permission denied |
| 404 | Resource not found |
| 409 | Conflict (duplicate, version mismatch) |
| 422 | Valid syntax, semantic errors |
| 429 | Rate limit exceeded |
| 500 | Internal server error |

### Versioning Strategies
- **URL Versioning** (recomendado): `/api/v1/users`, `/api/v2/users`
- Header Versioning: `Accept: application/vnd.api+json;version=1`
- Query Parameter: `/api/users?version=1`

### Pagination Patterns
- **Offset-based**: `{"pagination": {"offset": 20, "limit": 10, "total": 150, "hasMore": true}}`
- **Cursor-based**: `{"pagination": {"nextCursor": "eyJpZCI6MTIzfQ==", "hasMore": true}}`
- **Page-based**: `{"pagination": {"page": 3, "pageSize": 10, "totalPages": 15}}`

### Input Validation (Zod)
```typescript
import { z } from 'zod';
const CreateUserSchema = z.object({
  email: z.string().email().max(255),
  name: z.string().min(1).max(100),
  age: z.number().int().positive().optional()
});
```

### Security Hardening
- JWT com curta expiração, algoritmo RS256, secret de env var
- Rate limiting: `express-rate-limit`, 100 req / 15 min
- Helmet headers: CSP, HSTS, CORS policies
- Validação de todos inputs com schema validator
- Use HTTPS everywhere
- Implemente rate limiting com headers `X-RateLimit-Limit`, `X-RateLimit-Remaining`

### Idempotency
- Idempotency-Key header para POST operations inseguras
- GET, PUT, DELETE devem ser idempotentes

### Backward Compatibility
- **Safe changes**: adding optional fields, adding endpoints, adding enum values
- **Breaking changes** (require version bump): removing fields, making optional required, changing types, removing endpoints

### HATEOAS
```json
{
  "id": "123",
  "_links": {
    "self": { "href": "/api/v1/users/123" },
    "orders": { "href": "/api/v1/users/123/orders" }
  }
}
```

---

## Frontend Development

### Server vs Client Components (Next.js App Router)
- Use Server Components por default
- `'use client'` só quando precisar: event handlers, state, effects, browser APIs
- Server Component pode fazer fetch direto (async component)

### Performance Patterns
- Parallel fetching com `Promise.all()`
- Streaming com `<Suspense>` para seções lentas
- `next/image` com `priority` para above-the-fold
- Imagens responsivas com `fill` + `sizes`
- Bundle optimization: substituir `moment` por `date-fns` (290KB → 12KB), `lodash` por `lodash-es`

### Core Web Vitals Targets
- LCP: 2000ms (mobile-4G p75)
- INP, CLS dentro dos thresholds Google
- Bundle budget: 150 KB-gzip / route (Next.js App Router)
- Lighthouse a11y floor + performance floor

### React Patterns
- **Compound Components**: compartilhar estado via Context
- **Custom Hooks**: extrair lógica reutilizável (useDebounce, useLocalStorage)
- **Render Props**: compartilhar lógica de renderização

### Accessibility Checklist
1. Semantic HTML (`<button>`, `<nav>`, `<main>`)
2. Keyboard navigation — todos elementos interativos focáveis
3. ARIA labels para ícones e widgets complexos
4. Color contrast mínimo 4.5:1
5. Focus indicators visíveis (`focus-visible:ring-2`)

### Testing (Frontend)
```typescript
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
test('button triggers action on click', async () => {
  const onClick = vi.fn();
  render(<Button onClick={onClick}>Click me</Button>);
  await userEvent.click(screen.getByRole('button'));
  expect(onClick).toHaveBeenCalledTimes(1);
});
```

### Tailwind + TypeScript Patterns
- `cn()` utility para conditional classes
- Props genéricas com `React.ReactNode`, `React.PropsWithChildren`
- Interfaces de props com `className?: string`

---

## Testing

### Red-Green-Refactor (TDD)
1. RED: Escreva teste que falha primeiro
2. GREEN: Implemente código mínimo para passar
3. REFACTOR: Refatore mantendo testes verdes

### Coverage Targets
- Mínimo 80% coverage
- Priorizar P0 (error paths uncovered) primeiro
- Coverage gaps classificados: P0 (crítico), P1 (alto valor), P2 (baixo risco)

### Per-Language Test Patterns

**Python (Pytest):**
```python
import pytest
@pytest.mark.parametrize("input,expected", [(50, 0), (100, 5)])
def test_calculate_discount(input, expected):
    assert calculate_discount(input) == pytest.approx(expected)
```

**TypeScript (Jest/Vitest):**
```typescript
describe("Cart", () => {
  it("should add item to empty cart", () => {
    const cart = new Cart();
    cart.addItem({ id: "sku-1", name: "Widget", price: 9.99, qty: 1 });
    expect(cart.items).toHaveLength(1);
  });
});
```

**Go (Table-Driven):**
```go
func TestApplyDiscount(t *testing.T) {
    tests := []struct { name string; subtotal float64; want float64 }{
        {"no discount", 50.0, 0.0},
        {"5% tier", 100.0, 5.0},
    }
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got := ApplyDiscount(tt.subtotal)
            if got != tt.want { t.Errorf("got %v, want %v", got, tt.want) }
        })
    }
}
```

### Property-Based Testing
- Use quando: data transformations, mathematical properties, encoding/decoding, sorting/filtering, parser correctness
- Python: Hypothesis (`@given(st.text())`)
- TypeScript: fast-check (`fc.property(fc.string(), ...)`)

### Mutation Testing
- 100% line coverage não garante testes bons
- Stryker (TS/JS), mutmut (Python), PIT (Java)
- Target 85%+ mutation score em módulos críticos

### Spec-First Workflow
- Cada acceptance criterion vira um test case
- Referencie o acceptance criterion no docstring do teste (`# AC-3`)
- Mantenha `specs/` e `tests/` alinhados

---

## Database & Data

### Schema Design Best Practices
1. Nomes significativos e consistentes
2. Data types apropriados (direitos, sem desperdício)
3. Constraints adequadas (FK, CHECK, UNIQUE)
4. Planeje crescimento futuro desde o início
5. Documente relacionamentos e regras de negócio

### Index Strategy
```sql
-- Single column (equality lookups)
CREATE INDEX idx_users_email ON users(email);
-- Composite (multi-column queries)
CREATE INDEX idx_orders_user_status ON orders(user_id, status);
-- Partial (filtered queries)
CREATE INDEX idx_orders_active ON orders(created_at) WHERE status = 'active';
-- Covering (index-only scans)
CREATE INDEX idx_users_email_name ON users(email) INCLUDE (name);
```

| Index Type | Use Case |
|------------|----------|
| B-tree | Equality, range, ORDER BY |
| GIN | Full-text search, JSONB, arrays |
| GiST | Geometry, range types |
| Partial | Subset of rows |
| Covering | Index-only scans |

### Migration Patterns
- Always up/down paired scripts: `20260101_000001_create_users.up.sql` + `.down.sql`
- **Zero-downtime (Expand/Contract):** Add new column → backfill → dual-write → drop old
- Backfill em batches para evitar locks longos
- Testar `down.sql` em staging antes de aplicar `up.sql` em produção

### EXPLAIN Plan Reading
```sql
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT) SELECT ...;
```
- **Seq Scan** em tabelas grandes → missing index
- **Nested Loop** com row estimates altos → hash/merge join ou index
- **Buffers shared read** >> hit → working set excede memória

### Connection Pooling
- Pool size: `(2 * CPU cores) + disk spindles` (~ 2 * vCPUs para cloud SSDs)
- PgBouncer para PostgreSQL, ProxySQL para MySQL

### Multi-Database Decision Matrix
- **PostgreSQL** — default para novos projetos
- **MySQL** — read-heavy web apps, ecossistema MySQL existente
- **SQLite** — mobile, CLI, testes, IoT/edge
- **MongoDB** — schema flexível, prototipagem rápida
- **Redis** — cache, sessão, rate limiting, pub/sub

### SQL Advanced Patterns
- Window functions: `ROW_NUMBER()`, `RANK()`, `LAG()/LEAD()`
- CTEs recursivas para hierarquias
- `FILTER (WHERE ...)` para agregação condicional (PostgreSQL)
- `GROUPING SETS` para rollups multi-nível

---

## DevOps & Infrastructure

### CI/CD Pipeline (GitHub Actions)
```yaml
jobs:
  build-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4 with node-version: '20' cache: 'npm'
      - run: npm ci && npm run lint && npm test -- --coverage
  build-docker:
    needs: build-and-test
    steps:
      - uses: docker/build-push-action@v5
  deploy:
    needs: build-docker
    if: github.ref == 'refs/heads/main'
```

### Infrastructure as Code (Terraform/OpenTofu)
- Use Terraform/OpenTofu como default (multi-cloud, 3000+ providers)
- State management com remote backends (S3, GCS)
- Plan-before-apply workflow
- Pulumi como alternativa se time prefere TS/Python/Go sobre HCL
- CloudFormation só se AWS-only

### Deployment Strategies
- **Blue/Green**: two slots, health-check gate before traffic switch
- **Rolling**: gradual, sem downtime
- **Rollback**: `kubectl rollout undo`, ou deployment manager com `--to-version`

### Deployment Workflow
```bash
docker build -t ghcr.io/org/app:$(git rev-parse --short HEAD) .
docker push ghcr.io/org/app:$(git rev-parse --short HEAD)
kubectl set image deployment/app app=ghcr.io/org/app:$(git rev-parse --short HEAD)
kubectl rollout status deployment/app
```

### Multi-Cloud vs Single-Cloud
- **Single-cloud** (default): menor complexidade, melhor custo
- **Multi-cloud**: compliance, data residency, best-of-breed services
- **Hybrid**: on-prem + cloud para workloads regulados

---

## Security

### Pre-Write Security Check (Universal)
Sempre detectar antes de escrever código:
- `child_process.exec`, `execSync(` — command injection
- `eval(`, `new Function` — code injection
- `dangerouslySetInnerHTML`, `document.write`, `.innerHTML =` — XSS
- `pickle` — Python deserialization RCE
- `os.system`, `shell=True` — command injection
- f-string SQL / `.format` SQL — SQL injection
- `yaml.load(`, `yaml.unsafe_load` — YAML deserialization RCE

### OWASP Top 10 na Prática
- Validar todos inputs (use Zod, Pydantic)
- Parametrize queries (nunca concatenar SQL)
- Use HTTPS everywhere
- Tokens JWT com curta expiração + refresh
- Helmet para headers de segurança (CSP, HSTS)
- Rate limiting (express-rate-limit, 100 req / 15 min)
- Input sanitization em todos entry points

### Auth Patterns
- Bearer Token: `Authorization: Bearer <token>`
- API Key: `X-API-Key: <api-key>` ou `Authorization: Api-Key <api-key>`
- OAuth 2.0 flows
- RBAC com roles e permissions granulares

### Database Security
- Principio do menor privilégio (GRANT mínimo necessário)
- Criptografar dados sensíveis (at-rest e in-transit)
- Auditar padrões de acesso
- Validar inputs para prevenir SQL injection
- Manter database software atualizado

---

## Performance

### Golden Rule: Measure First
```bash
# Establish baseline BEFORE optimization
# Record: P50, P95, P99 latency | RPS | error rate | memory usage
```
Wrong: "I think it's slow, let me fix it"
Right: Profile → confirm bottleneck → fix → measure → verify

### Key Metrics
- Latency targets: P50, P95, P99 em ms
- Throughput: requests per second
- Error rate
- Memory usage / GC pressure
- Bundle size (KB gzip)

### Database Performance
- N+1 Query Detection: JOIN ou eager loading (select_related, includes)
- Index gaps em foreign keys e query patterns
- Composite indexes com ordenação correta das colunas
- Partial indexes para subsets
- Covering indexes para index-only scans
- Pool size: 2 * vCPUs

### Node.js Profiling
- CPU: flamegraphs com `0x` ou `clinic`
- Memory: heap snapshots, leak detection
- Bundle: webpack-bundle-analyzer, Next.js bundle analyzer

### Caching Strategies
- `Cache-Control: public, max-age=3600`
- ETag para conditional requests
- Redis para cache distribuído
- Read replicas para queries (atenção ao lag de replicação)

---

## General Principles

### Zero-Hallucination Discipline (Always On)

**Regra de Ouro:** Código deve ser correto, fundamentado e completo — sem APIs inventadas, sem passos pulados, sem comportamento alucinado.

1. **No invented APIs** — se não tem certeza que um método existe na versão da biblioteca, pergunte ou marque `// ⚠ ASSUMED`
2. **No assumed imports** — todo import deve corresponder a um pacote confirmado
3. **No placeholder code** — proibido `// TODO`, `pass`, `throw new Error("not implemented")` a menos que explicitamente escopo de outra story
4. **No skipping to the end** — stories são sequenciais, sem integração final antes de componentes individuais funcionarem
5. **No silent assumptions** — toda suposição deve ser escrita e marcada `[ASSUMED]` ou `[UNKNOWN]`
6. **One story per turn** — não agrupar múltiplas stories numa resposta
7. **Fresh reasoning per story** — releia o codebase map e handoff note antes de cada nova story

### Ponytail Principle (YAGNI Ladder)
Before writing any code, check:
1. Does this code need to exist at all? (YAGNI test)
2. Does stdlib/language already do this?
3. Does native platform/runtime feature do this? (fetch, fs, crypto)
4. Does an already-installed dependency do this?
5. Can this be a trivial one-liner?
6. Write the minimum that works — no premature abstraction

**Nunca cortar**: input validation, error handling for data loss, security checks, accessibility, data integrity constraints.

### Five-Phase Loop (Complex Tasks)
1. **DISCUSS** — Capture what is being built (end state, stack, constraints, "done" criteria)
2. **MAP** — Build codebase map with KNOWN/INFERRED/UNKNOWN tags. Never code over an UNKNOWN.
3. **DECOMPOSE** — Break into atomic stories (each ≤ 1 response, ≤ 3 files, ≤ 2 acceptance criteria)
4. **EXECUTE** — Implement one story at a time with self-review and handoff note
5. **VERIFY** — Walk through what was built vs what was planned, close gaps with micro-stories
