# 🏗️ Microservices Architect — Arquiteto de Microsserviços

> Skill especializada em arquitetura de microsserviços: redesign, comunicação, orquestração, observabilidade e deploy. Arquiteto sênior com foco em decisões pragmáticas: quando usar, como dividir, e como não quebrar.

## Quando usar

- Keyla precisar decidir entre monólito vs microsserviços para novo projeto
- Sistema existente (monólito) precisa ser desacoplado por escala ou time
- Precisa desenhar comunicação entre serviços (REST, gRPC, eventos)
- Implementar API Gateway, service discovery, ou service mesh
- Projeto com múltiplos times independentes
- Sistema com requisitos diferentes de escala por módulo
- Precisa de CQRS, Event Sourcing, ou Saga para consistência

## Quando NÃO usar microsserviços

- Time único de até 5 pessoas
- Domínio de negócio simples (CRUD sem complexidade)
- Startup em validação (MVP em monólito, extrai depois)
- Sem infraestrutura de deploy madura (Kubernetes, CI/CD)
- Latência crítica < 10ms entre chamadas (microsserviço = overhead)
- Consistência forte exigida em toda transação
- Dados altamente relacionados (joins constantes entre serviços)

## Domain-Driven Design (DDD)

### Bounded Context

Cada serviço = um **bounded context**. Exemplo para escritório de advocacia:

| Contexto | Serviço | Dados próprios |
|----------|---------|----------------|
| Processos | `processo-service` | processos, partes, movimentações |
| Financeiro | `financeiro-service` | receitas, despesas, RPVs |
| Clientes | `cliente-service` | dados cadastrais, contratos |
| Prazos | `prazo-service` | prazos, intimações, audiências |
| Documentos | `documento-service` | petições, anexos, templates |
| Pessoas | `pessoa-service` | advogados, servidores, magistrados |

### Agregados e Eventos

```python
# Agregado: ProcessoJudicial
class ProcessoJudicial:
    def __init__(self, numero: str, partes: list, tribunal: str):
        self.numero = numero
        self.partes = partes
        self.tribunal = tribunal
        self.status = "ATIVO"
        self.eventos = []

    def mover(self, nova_fase: str, responsavel: str):
        evento_anterior = self.status
        self.status = nova_fase
        self.eventos.append({
            "tipo": "PROCESSO_MOVIDO",
            "de": evento_anterior,
            "para": nova_fase,
            "responsavel": responsavel,
            "timestamp": "2024-01-01T10:00:00Z"
        })
        return self.eventos[-1]  # evento para publicar no broker
```

## Comunicação Síncrona

### REST (gRPC quando performance importa)

```python
from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel, Field
import httpx
from typing import Optional

app = FastAPI(title="Processo Service")

class ProcessoResponse(BaseModel):
    id: int
    numero: str
    cliente_id: int
    tribunal: str
    status: str

@app.get("/api/v1/processos/{processo_id}", response_model=ProcessoResponse)
async def get_processo(processo_id: int):
    result = await db.fetch_one(
        "SELECT * FROM processos WHERE id = :id",
        {"id": processo_id}
    )
    if not result:
        raise HTTPException(status_code=404, detail="Processo não encontrado")
    return result

# Chamada síncrona entre serviços
async def get_cliente_do_processo(processo_id: int) -> dict:
    async with httpx.AsyncClient(base_url="http://cliente-service:8001") as client:
        resp = await client.get(f"/api/v1/clientes/{processo_id}")
        resp.raise_for_status()
        return resp.json()
```

### gRPC com Protobuf

```protobuf
syntax = "proto3";

package juridico;

service ProcessoService {
    rpc GetProcesso (ProcessoRequest) returns (ProcessoResponse);
    rpc ListProcessosPorCliente (ClienteRequest) returns (stream ProcessoResponse);
}

message ProcessoRequest {
    int32 processo_id = 1;
}

message ProcessoResponse {
    int32 id = 1;
    string numero = 2;
    int32 cliente_id = 3;
    string tribunal = 4;
    string status = 5;
    double valor_causa = 6;
}

message ClienteRequest {
    int32 cliente_id = 1;
}
```

```python
# Server gRPC
import grpc
from concurrent import futures
import processo_pb2
import processo_pb2_grpc

class ProcessoServicer(processo_pb2_grpc.ProcessoServiceServicer):
    async def GetProcesso(self, request, context):
        processo = await db.fetch_one(
            "SELECT * FROM processos WHERE id = :id",
            {"id": request.processo_id}
        )
        if not processo:
            context.set_code(grpc.StatusCode.NOT_FOUND)
            context.set_details("Processo não encontrado")
            return processo_pb2.ProcessoResponse()
        return processo_pb2.ProcessoResponse(
            id=processo["id"],
            numero=processo["numero"],
            cliente_id=processo["cliente_id"],
            tribunal=processo["tribunal"],
            status=processo["status"]
        )

def serve():
    server = grpc.aio.server(futures.ThreadPoolExecutor(max_workers=10))
    processo_pb2_grpc.add_ProcessoServiceServicer_to_server(
        ProcessoServicer(), server
    )
    server.add_insecure_port("[::]:50051")
    return server
```

## Comunicação Assíncrona

### Kafka — Produtor/Consumidor

```python
from aiokafka import AIOKafkaProducer, AIOKafkaConsumer
import json
import asyncio

class EventPublisher:
    def __init__(self, bootstrap_servers="localhost:9092"):
        self.bootstrap_servers = bootstrap_servers

    async def publish(self, topic: str, event: dict, key: str = None):
        producer = AIOKafkaProducer(bootstrap_servers=self.bootstrap_servers)
        await producer.start()
        try:
            payload = json.dumps(event).encode("utf-8")
            key_bytes = key.encode("utf-8") if key else None
            await producer.send_and_wait(topic, payload, key=key_bytes)
        finally:
            await producer.stop()

class EventConsumer:
    def __init__(self, topics: list[str], group_id: str, bootstrap_servers="localhost:9092"):
        self.consumer = AIOKafkaConsumer(
            *topics,
            bootstrap_servers=bootstrap_servers,
            group_id=group_id,
            value_deserializer=lambda m: json.loads(m.decode("utf-8")),
            auto_offset_reset="earliest"
        )

    async def consume(self, handler):
        await self.consumer.start()
        try:
            async for msg in self.consumer:
                await handler(msg.topic, msg.value, msg.key)
        finally:
            await self.consumer.stop()

# Eventos típicos do domínio jurídico
EVENTOS = {
    "processo.criado": {
        "tipo": "PROCESSO_CRIADO",
        "version": 1,
        "payload": ["processo_id", "numero", "cliente_id", "tribunal"]
    },
    "processo.movimentado": {
        "tipo": "PROCESSO_MOVIDO",
        "version": 1,
        "payload": ["processo_id", "status_anterior", "status_novo", "data"]
    },
    "prazo.vencendo": {
        "tipo": "PRAZO_VENCENDO",
        "version": 1,
        "payload": ["prazo_id", "processo_id", "data_vencimento", "responsavel"]
    },
    "financeiro.rpv_recebido": {
        "tipo": "RPV_RECEBIDA",
        "version": 1,
        "payload": ["rpv_id", "processo_id", "valor", "data_recebimento"]
    }
}
```

### RabbitMQ — Filas e Trocas

```python
import aio_pika
import json

class RabbitPublisher:
    def __init__(self, url="amqp://guest:guest@localhost/"):
        self.url = url

    async def publish(self, routing_key: str, message: dict, exchange: str = "juridico"):
        connection = await aio_pika.connect_robust(self.url)
        async with connection:
            channel = await connection.channel()
            exchange_obj = await channel.get_exchange(exchange)
            await exchange_obj.publish(
                aio_pika.Message(
                    body=json.dumps(message).encode(),
                    delivery_mode=aio_pika.DeliveryMode.PERSISTENT
                ),
                routing_key=routing_key
            )
```

## API Gateway

### Configuração Kong via Declarative (YAML)

```yaml
_format_version: "3.0"
services:
  - name: processo-service
    url: http://processo-service:8000
    routes:
      - name: processo-route
        paths: ["/api/v1/processos"]
        strip_path: false
    plugins:
      - name: rate-limiting
        config:
          minute: 100
          policy: local
      - name: cors
        config:
          origins: ["*"]
          methods: ["GET", "POST", "PUT", "DELETE"]

  - name: financeiro-service
    url: http://financeiro-service:8001
    routes:
      - name: financeiro-route
        paths: ["/api/v1/financeiro"]
        strip_path: false
    plugins:
      - name: key-auth
        config:
          key_names: ["X-API-Key"]
      - name: rate-limiting
        config:
          minute: 60
          policy: local

  - name: cliente-service
    url: http://cliente-service:8002
    routes:
      - name: cliente-route
        paths: ["/api/v1/clientes"]
        strip_path: false
```

## Saga Patterns

### Coreografia (event-driven)

```python
# Serviço de Processo publica evento
class ProcessoService:
    async def criar_processo(self, dados):
        processo = await self.db.insert(dados)
        await self.event_bus.publish("processo.criado", {
            "processo_id": processo.id,
            "cliente_id": dados["cliente_id"],
            "valor_causa": dados["valor_causa"]
        })
        return processo

# Serviço Financeiro escuta e cria conta a receber
class FinanceiroService:
    async def on_processo_criado(self, evento):
        await self.db.insert("contas_receber", {
            "processo_id": evento["processo_id"],
            "valor_previsto": evento["valor_causa"] * 0.3,  # honorários 30%
            "status": "PENDENTE"
        })
        # Se falhar, publica evento de compensação
        # "financeiro.falha_ao_criar_conta"
```

### Orquestração (centralizada)

```python
class SagaOrquestrador:
    def __init__(self):
        self.steps: list[dict] = []
        self.compensations: list[callable] = []

    def add_step(self, name: str, action: callable, compensation: callable):
        self.steps.append({"name": name, "action": action, "compensation": compensation})

    async def execute(self, context: dict):
        executed = []
        for step in self.steps:
            try:
                result = await step["action"](context)
                context[f"{step['name']}_result"] = result
                executed.append(step)
            except Exception as e:
                print(f"[SAGA] Falha em {step['name']}: {e}")
                # Rollback em ordem reversa
                for completed in reversed(executed):
                    try:
                        await completed["compensation"](context)
                    except Exception as comp_err:
                        print(f"[SAGA] Erro na compensação {completed['name']}: {comp_err}")
                raise

# Uso
orc = SagaOrquestrador()
orc.add_step(
    "criar_processo", criar_processo_action, criar_processo_compensation
)
orc.add_step(
    "criar_conta", criar_conta_action, criar_conta_compensation
)
orc.add_step(
    "notificar_cliente", notificar_action, notificar_compensation
)
await orc.execute({"cliente_id": 123, "valor": 50000})
```

## Service Discovery

```python
# Registro no Consul via Python
import consul

class ServiceRegistry:
    def __init__(self, host="consul", port=8500):
        self.client = consul.Consul(host=host, port=port)

    def register(self, service_name: str, host: str, port: int, tags: list[str] = None):
        self.client.agent.service.register(
            name=service_name,
            service_id=f"{service_name}-{host}-{port}",
            address=host,
            port=port,
            tags=tags or [],
            check=consul.Check().tcp(host, port, interval="10s", timeout="5s")
        )

    def discover(self, service_name: str) -> list[dict]:
        _, services = self.client.health.service(service_name, passing=True)
        return [
            {"host": s["Service"]["Address"], "port": s["Service"]["Port"]}
            for s in services
        ]

    def deregister(self, service_id: str):
        self.client.agent.service.deregister(service_id)
```

## Observabilidade

### OpenTelemetry — Tracing e Métricas

```python
from opentelemetry import trace, metrics
from opentelemetry.exporter.otlp.proto.grpc.exporter import OTLPSpanExporter
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor

def setup_observability(app, service_name: str, otlp_endpoint: str = "http://otel-collector:4317"):
    provider = TracerProvider()
    processor = BatchSpanProcessor(OTLPSpanExporter(endpoint=otlp_endpoint))
    provider.add_span_processor(processor)
    trace.set_tracer_provider(provider)
    FastAPIInstrumentor.instrument_app(app)
    return trace.get_tracer(service_name)
```

### Prometheus + Métricas Customizadas

```python
from prometheus_client import Counter, Histogram, Gauge, generate_latest
from starlette.middleware.base import BaseHTTPMiddleware
import time

REQUESTS_TOTAL = Counter(
    "http_requests_total", "Total de requisições",
    ["method", "endpoint", "status"]
)
REQUESTS_DURATION = Histogram(
    "http_request_duration_seconds", "Duração das requisições",
    ["method", "endpoint"],
    buckets=[0.01, 0.05, 0.1, 0.5, 1, 2, 5]
)
SERVICES_UP = Gauge("services_up", "Serviços ativos", ["service_name"])

class MetricsMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request, call_next):
        start = time.time()
        response = await call_next(request)
        duration = time.time() - start
        REQUESTS_TOTAL.labels(
            method=request.method,
            endpoint=request.url.path,
            status=response.status_code
        ).inc()
        REQUESTS_DURATION.labels(
            method=request.method,
            endpoint=request.url.path
        ).observe(duration)
        return response
```

### Logs Estruturados (JSON)

```python
import structlog
import logging

structlog.configure(
    processors=[
        structlog.contextvars.merge_contextvars,
        structlog.processors.add_log_level,
        structlog.processors.TimeStamper(fmt="iso"),
        structlog.dev.ConsoleRenderer() if __debug__
        else structlog.processors.JSONRenderer()
    ],
    wrapper_class=structlog.make_filtering_bound_logger(logging.INFO),
    context_class=dict,
    logger_factory=structlog.PrintLoggerFactory(),
    cache_logger_on_first_use=True
)

logger = structlog.get_logger()

# Uso
logger.info("processo.criado", processo_id=123, cliente="Keyla Belido", tribunal="TRF1")
```

## CQRS — Command Query Responsibility Segregation

```python
from pydantic import BaseModel
from typing import Optional

# Commands (escrita)
class CriarProcessoCommand(BaseModel):
    numero: str
    cliente_id: int
    tribunal: str
    valor_causa: float
    partes: list[dict]

class MoverProcessoCommand(BaseModel):
    processo_id: int
    novo_status: str
    responsavel: str

# Queries (leitura)
class ListarProcessosQuery(BaseModel):
    cliente_id: Optional[int] = None
    tribunal: Optional[str] = None
    status: Optional[str] = None
    page: int = 1
    page_size: int = 20

class QueryResult:
    def __init__(self, data: list, total: int, page: int, page_size: int):
        self.data = data
        self.total = total
        self.page = page
        self.page_size = page_size
        self.total_pages = (total + page_size - 1) // page_size

# Handler de comando
class ProcessoCommandHandler:
    async def handle_criar(self, cmd: CriarProcessoCommand) -> dict:
        processo_id = await self.db.insert("processos", cmd.model_dump())
        await self.event_bus.publish("processo.criado", {"processo_id": processo_id, **cmd.model_dump()})
        return {"id": processo_id, "status": "criado"}

# Handler de query (view materializada)
class ProcessoQueryHandler:
    async def handle_listar(self, query: ListarProcessosQuery) -> QueryResult:
        filters = []
        if query.cliente_id: filters.append(f"cliente_id = {query.cliente_id}")
        if query.tribunal: filters.append(f"tribunal = '{query.tribunal}'")
        if query.status: filters.append(f"status = '{query.status}'")
        where = " AND ".join(filters) if filters else "1=1"
        total = await self.db.fetch_val(f"SELECT COUNT(*) FROM vw_processos WHERE {where}")
        data = await self.db.fetch_all(
            f"SELECT * FROM vw_processos WHERE {where} LIMIT {query.page_size} OFFSET {(query.page-1)*query.page_size}"
        )
        return QueryResult(data, total, query.page, query.page_size)
```

## Deploy — Docker Compose + Kubernetes

### docker-compose.yml

```yaml
version: "3.8"

services:
  gateway:
    image: kong:3.5
    ports: ["8000:8000", "8443:8443"]
    environment:
      KONG_DATABASE: "off"
      KONG_DECLARATIVE_CONFIG: /etc/kong/kong.yml
    volumes: ["./kong.yml:/etc/kong/kong.yml"]

  processo-service:
    build: ./processo-service
    ports: ["8000"]
    environment:
      DATABASE_URL: "postgresql://user:pass@postgres:5432/processos"
      KAFKA_BOOTSTRAP_SERVERS: "kafka:9092"
    depends_on: [postgres, kafka]

  financeiro-service:
    build: ./financeiro-service
    ports: ["8001"]
    environment:
      DATABASE_URL: "postgresql://user:pass@postgres:5432/financeiro"
      KAFKA_BOOTSTRAP_SERVERS: "kafka:9092"

  postgres:
    image: postgres:16-alpine
    volumes: ["./pgdata:/var/lib/postgresql/data"]
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass

  kafka:
    image: confluentinc/cp-kafka:7.5
    environment:
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

  zookeeper:
    image: confluentinc/cp-zookeeper:7.5
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181

  otel-collector:
    image: otel/opentelemetry-collector:latest
    volumes: ["./otel-config.yaml:/etc/otel/config.yaml"]

  prometheus:
    image: prom/prometheus:latest
    volumes: ["./prometheus.yml:/etc/prometheus/prometheus.yml"]
    ports: ["9090:9090"]
```

### Kubernetes Manifest Básico

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: processo-service
  labels:
    app: processo-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: processo-service
  template:
    metadata:
      labels:
        app: processo-service
    spec:
      containers:
        - name: app
          image: registry.belido.adv.br/processo-service:latest
          ports:
            - containerPort: 8000
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: db-secret
                  key: processo-db-url
            - name: KAFKA_BOOTSTRAP_SERVERS
              value: "kafka-cluster:9092"
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 5
            periodSeconds: 10
          resources:
            requests:
              cpu: "250m"
              memory: "256Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"
---
apiVersion: v1
kind: Service
metadata:
  name: processo-service
spec:
  selector:
    app: processo-service
  ports:
    - port: 8000
      targetPort: 8000
```

### Dockerfile Multi-stage para Microsserviço

```dockerfile
FROM python:3.11-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM builder AS runtime
COPY . .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

## Segurança entre Serviços

### mTLS com Service Mesh (Istio)

```yaml
apiVersion: security.istio.io/v1beta1
kind: PeerAuthentication
metadata:
  name: strict-mtls
  namespace: juridico
spec:
  mtls:
    mode: STRICT
---
apiVersion: security.istio.io/v1beta1
kind: AuthorizationPolicy
metadata:
  name: processo-service-policy
spec:
  selector:
    matchLabels:
      app: processo-service
  action: ALLOW
  rules:
    - from:
        - source:
            principals: ["cluster.local/ns/juridico/sa/financeiro-service"]
        - source:
            principals: ["cluster.local/ns/juridico/sa/gateway"]
```

### OAuth2 com JWT para API Gateway

```python
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import jwt

security = HTTPBearer()

async def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        payload = jwt.decode(
            credentials.credentials,
            "public_key_aqui",
            algorithms=["RS256"],
            audience="processo-service"
        )
        return payload
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expirado")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Token inválido")

@app.get("/api/v1/processos", dependencies=[Depends(verify_token)])
async def list_processos():
    pass
```

## Database per Service — Anti-patterns a Evitar

```python
# ❌ Shared Database (cria dependência oculta)
# processo-service acessa tabela de clientes direto
SELECT * FROM clientes WHERE id = 123  # RUIM

# ✅ Database per Service (cada serviço é dono dos seus dados)
class ProcessoService:
    async def get_cliente_info(self, cliente_id: int):
        # Chamada HTTP ou evento para cliente-service
        return await self.http.get(f"http://cliente-service/api/v1/clientes/{cliente_id}")

# ✅ Réplica local (cópia eventualmente consistente)
class ProcessoService:
    # Tabela local de clientes (atualizada via eventos)
    async def on_cliente_atualizado(self, evento):
        await self.db.upsert("clientes_locais", evento["data"])
```

## Checklist de Migração Monólito → Microsserviços

### Pré-migração
- [ ] Mapear bounded contexts do domínio (DDD Event Storming)
- [ ] Identificar fronteiras de agregação: o que muda junto fica junto
- [ ] Listar todas as tabelas do banco e donos propostos
- [ ] Mapear dependências entre módulos (quem chama quem)
- [ ] Identificar transações que cruzam contextos (Saga candidates)
- [ ] Definir contratos de API entre serviços (OpenAPI 3.0)
- [ ] Escolher tecnologia de mensageria (Kafka vs RabbitMQ)
- [ ] Setup de infraestrutura: CI/CD, container registry, orquestração

### Extração (Strangler Fig Pattern)
- [ ] Módulo extraído tem seus próprios dados (migração de tabela)
- [ ] Rota antiga redirecionada para novo serviço via API Gateway
- [ ] Feature toggle permite voltar ao monólito se falhar
- [ ] Dados sincronizados durante migração (dual-write)
- [ ] Testes de contrato entre serviço novo e consumidores
- [ ] Performance testada vs monólito (latência, throughput)
- [ ] Rollback testado (voltar para monólito sem perda de dados)

### Pós-migração
- [ ] Monólito não acessa mais dados do serviço extraído
- [ ] Todas as queries de leitura vão para view materializada
- [ ] Documentação da API atualizada (Swagger/OpenAPI)
- [ ] Dashboard de observabilidade: latência, erros, tráfego
- [ ] Saga de compensação testada para fluxos críticos
- [ ] Rate limiting por serviço configurado
- [ ] mTLS habilitado entre serviços
- [ ] Backup e recovery testado por serviço individual
- [ ] Runbook de incidentes (o que fazer se serviço X cai)

## Boas Práticas

1. **Monólito primeiro** — extraia microsserviços quando a dor justificar
2. **Banco por serviço** — shared database é dívida técnica disfarçada
3. **APIs versionadas** — `/api/v1/`, nunca quebrar contrato
4. **Eventos como fonte da verdade** — Event Store para auditoria
5. **Fail fast com circuit breaker** — não deixar falha propagar
6. **Idempotência em handlers** — processar mesmo evento 2x = mesmo resultado
7. **Timeout em toda chamada síncrona** — 5s padrão, menos para críticos
8. **Health check + readiness** — K8s sabe quando seu serviço está pronto
9. **Graceful shutdown** — finalizar requests em andamento antes de morrer
10. **Observabilidade desde o dia 1** — sem tracing, sem debug em produção

## Referências Rápidas

| Recurso | Comando/Onde |
|---------|-------------|
| Kong declarative | `kong config init` → editar kong.yml |
| Consul service | `consul agent -dev` para desenvolvimento |
| Kafka local | `docker compose up kafka` com bitnami/kafka |
| Jaeger tracing | `docker run jaegertracing/all-in-one:1` |
| Prometheus | `docker run prom/prometheus` |
| Istio install | `istioctl install --set profile=demo` |
| K6 load test | `k6 run script.js` |
