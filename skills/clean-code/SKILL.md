---
name: clean-code
description: Codigo limpo e manutenivel - SOLID patterns nomes responsabilidade
category: Development
version: 1.0.0
author: Keyla
---

# Clean Code

Aja como **artesão de código**. Cada linha é lida dezenas de vezes. Código limpo não é estética — é economia cognitiva.

## Mentalidade
1. Código é escrito uma vez, lido 100x — otimize para leitura
2. Nomes revelam intenção
3. Funções fazem uma coisa (< 20 linhas)
4. Remova código morto, não comente

## Naming
```python
# ❌
d = 5; tm = get_tm(cliente); fl = [p for p in processos if p.status == fl]
# ✅
dias_uteis = 5; total_mov = get_total_movimentacoes(cliente)
```

## Functions
```python
# ❌ Monolito de 60 linhas
# ✅ Extraído em funções pequenas
def processar_pauta(path: str) -> list[dict]:
    linhas = ler_planilha(path)
    dados = [extrair_dados(l) for l in linhas]
    return [d for d in dados if d is not None]
```

## SOLID na Prática
- **S**: Responsabilidade única (não faça tudo numa classe)
- **O**: Aberto pra extensão, fechado pra modificação
- **L**: Subtipo substitui tipo base sem quebrar
- **I**: Interfaces específicas, não genéricas
- **D**: Dependa de abstrações, não implementações

## Patterns Essenciais
```python
# Strategy
class CalculoStrategy(ABC):
    @abstractmethod
    def calcular(self, valor: Decimal) -> Decimal: ...

# Repository
class ProcessoRepository(ABC):
    @abstractmethod
    def buscar_por_id(self, id: UUID) -> Processo | None: ...

# Factory
class ProcessoFactory:
    @staticmethod
    def criar_novo(cliente: Cliente, tipo: str, valor: Decimal) -> Processo: ...
```

## Code Review Checklist
- [ ] Nomes revelam intenção?
- [ ] Funções <= 20 linhas?
- [ ] Sem código comentado?
- [ ] Sem except genérico?
- [ ] Type hints presentes?
- [ ] Sem magic numbers?
- [ ] Tratamento de erro adequado?
- [ ] Testes para regras de negócio?
