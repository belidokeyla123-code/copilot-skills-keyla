## DevOps & Infrastructure

### Containers
- Imagens leves (alpine/multi-stage)
- Um processo por container
- Healthchecks configurados
- Não rodar como root
- Secrets em variáveis de ambiente ou vault

### CI/CD
- Pipeline em 3 estágios: build, test, deploy
- Cache de dependências entre runs
- Testes rodam em paralelo
- SonarQube ou similar para qualidade
- Deploy: blue-green ou canary

### Monitoring
- Logs centralizados
- Métricas: latência, erros, throughput, saturação (USE/RED method)
- Alertas no Telegram/PagerDuty
- Dashboards no Grafana
- Distributed tracing (OpenTelemetry)

### Cloud
- Infra as Code (Terraform, Pulumi)
- Auto-scaling groups
- Multi-AZ para alta disponibilidade
- Backups automáticos com retenção
- Disaster recovery plan
