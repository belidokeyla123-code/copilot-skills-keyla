# GitHub Copilot Instructions — Keyla Belido

Pacote de instruções profissionais para o GitHub Copilot, compilado de **353 skills de engenharia** do repositório [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills) + skills Fable 5.

## O que está incluído

| Arquivo | Descrição |
|---------|-----------|
| `.github/copilot-instructions.md` | Instruções globais do Copilot (581 linhas) |
| `.github/instructions/01-code-style.md` | Estilo e qualidade de código |
| `.github/instructions/02-architecture.md` | Arquitetura e design de sistemas |
| `.github/instructions/03-testing.md` | TDD e testes |
| `.github/instructions/04-backend.md` | Desenvolvimento backend |
| `.github/instructions/05-devops.md` | DevOps e infraestrutura |
| `.github/instructions/06-frontend.md` | Desenvolvimento frontend |
| `skills/` | Skills em formato agentskills.io (SKILL.md) |
| `install.sh` | Instalador Linux/Mac |
| `install.bat` | Instalador Windows |

## Instalação

### Windows
```
install.bat --global
```
Ou em um projeto específico:
```
install.bat --local C:\caminho\do\projeto
```

### Linux / Mac
```bash
chmod +x install.sh
./install.sh --global
```
Ou em um projeto específico:
```bash
./install.sh --local /caminho/do/projeto
```

### Manual
Copie `.github/copilot-instructions.md` e `.github/instructions/` para a raiz do seu projeto.

## Como funciona

O GitHub Copilot lê automaticamente:
- `.github/copilot-instructions.md` na raiz do projeto
- `.github/instructions/*.md` na raiz do projeto (múltiplos arquivos)

As instruções guiam o Copilot a gerar código seguindo:
- Clean Code e SOLID
- Arquitetura limpa e design patterns
- TDD e boas práticas de teste
- Segurança e performance
- DevOps e infraestrutura como código

## Fonte

Gerado a partir de 353 skills profissionais + 18 skills Fable 5.
Repositório original: https://github.com/alirezarezvani/claude-skills
