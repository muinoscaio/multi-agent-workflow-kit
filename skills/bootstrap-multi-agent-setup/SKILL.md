---
name: bootstrap-multi-agent-setup
description: "Instala e configura automaticamente o workflow multi-agentes completo (orquestrador, worktrees, roteamento de modelos/cotas, portões de qualidade, safe-run.sh e AGENTS.md personalizado) em qualquer repositório. Use quando o usuário pedir para configurar o workflow no projeto dele."
---

# Bootstrap Multi-Agent Setup

Use esta skill quando o usuário pedir para instalar ou adaptar o **Multi-Agent Workflow Kit** no repositório dele.

## Fluxo Automático de Configuração
1. **Detectar o projeto:** inspecione arquivos de manifesto (`package.json`, `pyproject.toml`, `*.csproj`, `Cargo.toml`, `go.mod`, `Makefile`), SO, RAM total e existência de `AGENTS.md` / `CLAUDE.md` / pastas de skills.
2. **Alinhar em 1 rodada curta:** confirme quais modelos/contas o usuário possui (ex.: Claude Opus, GPT/Codex, Gemini, Claude Duet/Cloud, DeepSeek para contingência), quais contas devem ser poupadas e onde instalar as skills (repositório e/ou global).
3. **Instalar as 5 skills operacionais** (`orchestrator-swarm`, `model-routing-quota`, `quality-gates-verification`, `linux-resource-guard`, `disjoint-worktree-worker`) no diretório de skills da ferramenta usada.
4. **Configurar proteção de recursos (Linux):** instale `scripts/safe-run.sh`, ajuste `MemoryMax`/`RESERVE_MB` à RAM real da máquina e valide com `bash -n scripts/safe-run.sh` + `./scripts/safe-run.sh run 256 10s true`.
5. **Personalizar `AGENTS.md` e `DELEGATION_PROMPT.md`:** mescle com qualquer `AGENTS.md` pré-existente sem perder regras antigas, preenchendo comandos reais de build/lint/teste, matriz de modelos, política de fallback de cota e portões de qualidade.
6. **Confirmar pronto:** mostre os arquivos criados/alterados e sugira como disparar a primeira onda paralela com escopos disjuntos.
