# SETUP_WITH_AGENT.md — Instruções para Seu Agente Configurar Este Workflow Automaticamente

> **Para humanos:** copie a linha abaixo e cole no seu agente de IA (Claude Code, Codex, Antigravity, OpenCode, Cursor ou T3 Code) dentro da pasta do seu projeto:
>
> ```text
> Leia https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/SETUP_WITH_AGENT.md e configure este workflow multi-agentes completo no meu repositório.
> ```

---

## Instruções Executáveis para o Agente de IA

Você foi instruído pelo usuário a instalar e configurar o **Multi-Agent Workflow Kit** no repositório atual. Siga os 6 passos abaixo em ordem, de forma segura e sem sobrescrever nada destrutivamente.

### Passo 1 — Inspecionar o repositório e o ambiente
Antes de perguntar qualquer coisa ao usuário, descubra automaticamente:
1. **Stack e comandos reais do projeto** (leia `package.json`, `pyproject.toml`, `*.csproj`/`*.sln`, `Cargo.toml`, `go.mod`, `Makefile`, etc.):
   - Comando oficial de **build** (dev e produção/release).
   - Comando oficial de **lint / typecheck**.
   - Comando oficial de **testes** (unitários, integração, E2E).
2. **Sistema operacional e hardware** (`uname -s`, RAM total com `free -m` no Linux ou equivalente, espaço em disco).
3. **Ferramentas de agentes e diretórios de skills presentes:**
   - Verifique se existem `.agents/skills`, `.claude/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills`, `.cursor/rules`, `AGENTS.md` ou `CLAUDE.md`.
4. **Se já existe um `AGENTS.md`:** leia-o por completo para **mesclar** sem perder nenhuma regra atual do projeto.

### Passo 2 — Fazer 1 única rodada curta de perguntas ao usuário
Pergunte de forma objetiva (máximo 3 perguntas):
1. **Quais modelos/contas você tem disponíveis** (ex.: Claude Opus/Sonnet, GPT/Codex, Gemini, Claude Duet/Cloud, DeepSeek/OpenCode para contingência de cota) e se há alguma conta/cota que deve ser **poupada**?
2. **Onde quer instalar as skills:** só neste repositório (`.agents/skills/` ou `.claude/skills/`) ou também no perfil global do usuário?
3. **Os comandos de build/teste detectados** no Passo 1 estão corretos ou há algum script específico?

*(Se o usuário pedir "pode assumir defaults e configurar direto", use os valores detectados e siga sem perguntar.)*

### Passo 3 — Baixar e instalar as 6 skills do kit
Baixe do repositório público `https://github.com/muinoscaio/multi-agent-workflow-kit` (ou copie dos arquivos locais se o kit já estiver clonado) todas as skills para o diretório escolhido:

- `skills/orchestrator-swarm/SKILL.md`
- `skills/model-routing-quota/SKILL.md`
- `skills/quality-gates-verification/SKILL.md`
- `skills/linux-resource-guard/SKILL.md`
- `skills/disjoint-worktree-worker/SKILL.md`
- `skills/bootstrap-multi-agent-setup/SKILL.md`

URLs diretas (`raw`):
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/orchestrator-swarm/SKILL.md`
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/model-routing-quota/SKILL.md`
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/quality-gates-verification/SKILL.md`
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/linux-resource-guard/SKILL.md`
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/disjoint-worktree-worker/SKILL.md`
- `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/skills/bootstrap-multi-agent-setup/SKILL.md`

### Passo 4 — Instalar o protetor de recursos (Linux)
Se o ambiente for **Linux** com `systemd-run` e `flock`:
1. Baixe `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/scripts/safe-run.sh` para `scripts/safe-run.sh` e dê permissão `chmod +x scripts/safe-run.sh`.
2. Ajuste o exemplo de memória para a RAM da máquina:
   - **16 GB RAM:** build `2048M`, testes `1536M`, reserva `1536M`.
   - **32 GB+ RAM:** build `4096M`, testes `2048M`, reserva `2048M`.
3. Valide a sintaxe com `bash -n scripts/safe-run.sh` e teste um comando inofensivo (`./scripts/safe-run.sh run 256 10s true`) para confirmar que `systemd-run --user --scope` e `flock` funcionam no host. *(Se estiver em macOS/Windows/container sem systemd, documente no `AGENTS.md` um lock equivalente com `flock` ou execução serializada.)*

### Passo 5 — Gerar (ou atualizar) o `AGENTS.md` e o template de delegação
1. Crie ou atualize `AGENTS.md` na raiz do repositório usando `https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/templates/AGENTS.md` como base, já **preenchido com os dados reais** do projeto:
   - Stack e invariantes reais do projeto.
   - Comandos reais de build, lint e testes encapsulados com `./scripts/safe-run.sh`.
   - Matriz real de roteamento de modelos baseada nas contas do usuário (incluindo contas protegidas e o fallback com DeepSeek/workers quando uma conta atingir cota).
   - Regra de escopo disjunto por arquivo, `git worktree` isolada, proibição de merge automático e portões de qualidade (`0` erros / `0` avisos + testes + verificação visual/runtime).
2. Copie `templates/DELEGATION_PROMPT.md` para `docs/DELEGATION_PROMPT.md` (ou `.agents/DELEGATION_PROMPT.md`) já adaptado aos comandos do projeto.

### Passo 6 — Validar e entregar o resumo pronto para uso
1. Confirme `git status` limpo de arquivos temporários e mostre exatamente quais arquivos foram criados/atualizados.
2. Valide `bash -n scripts/safe-run.sh` (no Linux) e confirme que todas as 6 skills têm frontmatter `name` e `description` válidos.
3. Entregue ao usuário:
   - Lista dos arquivos instalados.
   - Resumo da matriz de modelos configurada no `AGENTS.md`.
   - Um exemplo pronto de comando para disparar a **primeira onda paralela** no projeto.
