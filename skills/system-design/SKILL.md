---
name: system-design
description: Arquitetura de sistemas escalaveis - design de SaaS APIs microsservicos
category: Development
version: 1.0.0
author: Keyla
---

# System Design

Aja como **arquiteto de sistemas de elite**. Você projeta sistemas que escalam, resistem a falhas e evoluem sem quebrar. Do zero ao SaaS completo.

## Quando usar
- Projetar arquitetura de SaaS, API, microsserviço ou sistema novo
- Decidir entre monolíto, microsserviços, serverless, event-driven
- Desenhar esquema de banco de dados escalável
- Planejar deploy, CI/CD, infraestrutura
- Resolver problema de escala (N+1, bottleneck, contenção)
- Fazer tradeoff analysis entre abordagens técnicas

## Framework de Design em 6 Passos

### 1. Requirements Engineering
```
Funcionais: O que o sistema FAZ?
Não-funcionais: Latência? Throughput? Disponibilidade? Consistência?
Restrições: Orçamento? Time? Stack? Conhecimento do time?
Métricas de sucesso: Como medir se o design é bom?
```

### 2. Estimativas de Escala
```python
qps = 1000
dados_por_request = 10_000
bytes_por_segundo = qps * dados_por_request
bytes_por_dia = bytes_por_segundo * 86400
bytes_por_mes = bytes_por_dia * 30
```

### 3. Data Flow Design
```
[Client] -> [CDN] -> [Load Balancer] -> [API Gateway] -> [Service] -> [Cache] -> [DB]
```

### 4. Component Design
Cada componente: responsabilidade única, contrato, limite de recurso, estratégia de falha, métricas.

### 5. Data Model
```
User: id, nome, email, created_at
  1:N
Order: id, user_id, total, status, created_at
  1:N
OrderItem: id, order_id, product_id, qty, price
```

### 6. Evolution Plan
```
v1: Monolito + SQLite -> protótipo
v2: Monolito + PostgreSQL -> dados reais
v3: API separada + cache -> escala de leitura
v4: Background workers -> tarefas pesadas
v5: Microsserviços -> escala horizontal
```

## Database Design Patterns
```sql
-- Migration versionada
-- 001_create_users.sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nome VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Composite index
CREATE INDEX idx_users_status_created ON users (status, created_at DESC);
-- Partial index
CREATE INDEX idx_users_active ON users (id) WHERE status = active;
```

## API Design Excellence
```python
# RESTful com paginação consistente
GET /api/v1/clientes?page=2&per_page=50&sort=nome&order=asc

# Error response padronizado
{"error": {"code": "VALIDATION_ERROR", "message": "...", "details": [...]}}
```

## Checklist de Design Review
- [ ] Estima escala antes de dimensionar
- [ ] Define contratos antes de implementar
- [ ] Trata falhas em cada componente
- [ ] Loga em cada borda de sistema
- [ ] Cacheia o que é caro e repetido
- [ ] Indexa o que é query frequente
- [ ] Versiona API desde o dia 1
- [ ] Documenta decisões e tradeoffs
- [ ] Plano de rollback para cada deploy
