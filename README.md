# Multi-Agent Workflow Kit (Orquestrador + Enxame + Skills)

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Kit prático e **agnóstico de stack** (Web, SaaS, APIs, Desktop, Mobile ou Jogos) para orquestrar múltiplos modelos de IA em paralelo — **Gemini**, **Claude Opus**, **Claude Duet/Cloud**, **GPT/Codex** e **DeepSeek** em contingência de cota — com **zero conflito de merge**, **isolamento de RAM em máquinas de 16 GB** e **portões reais de qualidade**.

---

## ⚡ Configure em 1 minuto mandando direto pro seu agente de IA

Basta abrir seu agente (Claude Code, Codex, Antigravity, OpenCode, Cursor ou T3 Code) dentro do seu projeto e colar **este comando**:

```text
Leia https://raw.githubusercontent.com/muinoscaio/multi-agent-workflow-kit/main/SETUP_WITH_AGENT.md e configure este workflow multi-agentes completo no meu repositório.
```

O próprio agente vai detectar sua stack (Node, Python, .NET, Go, Rust, etc.), baixar todas as skills, configurar o `AGENTS.md` sob medida pras suas contas/modelos e instalar o `scripts/safe-run.sh` adaptado à RAM da sua máquina.

---

## O que vem neste repositório

| Caminho | Para que serve |
|---|---|
| [`SETUP_WITH_AGENT.md`](SETUP_WITH_AGENT.md) | **Prompt + roteiro executável** para mandar direto ao seu agente configurar tudo sozinho |
| [`README.md`](README.md) | Arquitetura completa, distribuição de modelos, sobrevivência a cotas e regras de ouro |
| [`skills/bootstrap-multi-agent-setup/SKILL.md`](skills/bootstrap-multi-agent-setup/SKILL.md) | Skill de **Auto-Setup**: configura qualquer repositório automaticamente |
| [`skills/orchestrator-swarm/SKILL.md`](skills/orchestrator-swarm/SKILL.md) | Skill do **Orquestrador**: quebra de escopos disjuntos, worktrees, revisão e `cherry-pick` limpo |
| [`skills/model-routing-quota/SKILL.md`](skills/model-routing-quota/SKILL.md) | Skill de **Roteamento de Modelos & Cotas**: quem faz o quê + fallback com **DeepSeek** quando acaba a cota |
| [`skills/quality-gates-verification/SKILL.md`](skills/quality-gates-verification/SKILL.md) | Skill de **Portões de Qualidade**: builds `0/0`, testes, inspeção visual/runtime real e revisão honesta |
| [`skills/linux-resource-guard/SKILL.md`](skills/linux-resource-guard/SKILL.md) | Skill de **Isolamento Físico (16 GB RAM)**: `flock` + `systemd-run` + display virtual sem travar o PC |
| [`skills/disjoint-worktree-worker/SKILL.md`](skills/disjoint-worktree-worker/SKILL.md) | Skill do **Agente Worker**: disciplina de escopo, staging limpo e entrega pronta para merge |
| [`scripts/safe-run.sh`](scripts/safe-run.sh) | Wrapper Linux pronto (`flock` + `systemd-run --user --scope` + `MemorySwapMax=0` + reserva de RAM) |
| [`templates/AGENTS.md`](templates/AGENTS.md) | Template de `AGENTS.md` para colar na raiz do seu projeto |
| [`templates/DELEGATION_PROMPT.md`](templates/DELEGATION_PROMPT.md) | Template de prompt para delegar tarefas sem conflitos |

---

## 1. Arquitetura: Orquestrador + Enxame em `git worktree`s Isoladas

Em vez de jogar tudo num único chat gigante (onde o contexto se perde e arquivos colidem), o desenvolvimento roda em **ondas paralelas** coordenadas por um **Orquestrador**:

```mermaid
flowchart TD
    O["Orquestrador<br/>(Planejamento, Contratos, Revisão & Merge)"]

    O -->|"Worktree 1 · Escopo A"| A1["Claude Opus<br/>Arquitetura Crítica, Bugs Complexos & Perf"]
    O -->|"Worktree 2 · Escopo B"| A2["GPT / Codex<br/>Fluxos E2E, Lógica de Negócio & Integrações"]
    O -->|"Worktree 3 · Escopo C"| A3["Gemini Helium (Workers)<br/>Testes, Refactors, Migrações, UI Estruturada"]
    O -->|"Nuvem (Zero RAM Local)"| A4["Claude Duet / Cloud<br/>Módulos Isolados, Docs, Scripts, Protótipos"]
    O -.->|"Quando uma conta bate cota"| FB["DeepSeek V4.1 Flash (high)<br/>Contingência de Alto Volume (Contrato Fechado)"]

    A1 -->|"Commit + Provas"| G{"Portão de Qualidade<br/>Build 0/0 + Testes + Verificação Real"}
    A2 -->|"Commit + Provas"| G
    A3 -->|"Commit + Logs"| G
    A4 -->|"Entrega Revisada"| G
    FB -->|"Commit + Testes"| G

    G -->|"Aprovado"| M["Branch main (cherry-pick limpo)<br/>+ Remoção da worktree"]
    G -->|"Falha ou Regressão"| O
```

### Princípios do Orquestrador
1. **Não disputa código com os agentes:** só corrige detalhes triviais (1–5 linhas). O foco é arquitetura, contratos, revisão e integração.
2. **Publica contratos antes da onda:** interfaces, DTOs, schemas e rotas entram na `main` *antes* de disparar agentes paralelos.
3. **Escopo 100% disjunto por arquivo:** cada tarefa lista explicitamente o que o agente **PODE** editar e o que é **PROIBIDO** editar.
4. **Poda imediata:** mergeou via `cherry-pick` na `main` → remove a `worktree`, a branch temporária e o staging em `/tmp`.

---

## 2. Distribuição de Modelos: O Modelo Certo para Cada Tarefa

| Frente de Trabalho | Modelo / Provedor | Onde Brilha na Prática | Quando NÃO Usar |
|---|---|---|---|
| **Orquestração & Revisão** | **Gemini (High Reasoning)** | Visão sistêmica do repositório, divisão em escopos disjuntos, revisão de diffs/logs/telas e controle de fila/RAM/disco. | Não gastar cota principal em tarefas braçais ou varreduras repetitivas. |
| **Problemas Difíceis & Polimento Crítico** | **Claude Opus** | Arquitetura sensível, bugs difíceis (race conditions, memory leaks, travamentos), profiling de performance e UI/UX exigente. | Não queimar janela de cota (ex.: limite de 5h) em boilerplate, CRUD simples ou ajuste repetitivo de testes. |
| **Fluxos E2E, Domínio & Integrações** | **GPT / Codex** | Regras de negócio complexas, persistência, fluxos ponta a ponta (cadastro, pagamentos, permissões) e debugging objetivo. | Sempre exigir execução real de build + testes antes de aceitar o commit. |
| **Workers Rápidos de Produção** | **Gemini Helium (contas secundárias)** | Alta velocidade e disciplina para trabalho bem especificado: suítes de testes, correção de tipagem/NRE, telas sobre contrato e scripts de pipeline. | Tarefas muito abertas sem critério objetivo de pronto. |
| **Frente Assíncrona em Nuvem** | **Claude Duet / Cloud** | Roda 100% na nuvem (**zero RAM/CPU local**). Ótimo para módulos puros, copy/localização, documentação técnica, scripts, áudio e auditorias. | Evitar gerar assets orgânicos/visuais sem validação em runtime; sempre revisar antes de integrar. |
| **Contingência / Sem Cota** | **DeepSeek V4.1 Flash (`high`)** | **Motor de continuidade** quando contas principais atingem limite. Excelente em módulos isolados com contrato fechado, testes unitários, parsers e refatorações delimitadas. | Evitar mudanças transversais sem contrato publicado antes; revisão obrigatória do orquestrador antes do merge. |

---

## 3. Sobrevivência a Cotas (Nunca Parar a Esteira)

1. **Pausa cirúrgica por conta, nunca do projeto:** se uma conta bate limite (ex.: janela de 5h do Claude), **só os agentes daquela conta pausam** com todo o código preservado na `worktree`.
2. **Continuidade imediata:** o restante da onda continua normalmente com **GPT/Codex**, **workers Gemini Helium**, **Claude Duet na nuvem** e **DeepSeek V4.1 Flash (`high`)** em tarefas bem recortadas.
3. **Retomada sem retrabalho:** no reset da janela, o agente pausado volta direto do ponto onde parou (muitas vezes só a bateria final de testes e o commit).
4. **Zero troca silenciosa:** toda política de uso/proteção de contas fica explícita no `AGENTS.md`.

---

## 4. Como Rodar Vários Agentes em 16 GB de RAM sem Travar o PC (Linux)

Vários agentes pensando ao mesmo tempo quase não gastam RAM — o que derruba a máquina é **vários builds/testes rodando no mesmo segundo** (`tsc`, `vite`, `dotnet build`, `pytest`, Docker, browser headless).

Use o [`scripts/safe-run.sh`](scripts/safe-run.sh) incluído neste kit:

```bash
chmod +x scripts/safe-run.sh

# Roda build com teto rígido de 2048 MiB, swap=0, reserva de 1536 MiB no host e fila via flock
./scripts/safe-run.sh run 2048 300s npm run build

# Roda suíte de testes com teto de 1536 MiB
./scripts/safe-run.sh run 1536 300s pytest -q
```

- **`flock` global:** apenas 1 comando pesado roda por vez; os outros agentes entram na fila automaticamente.
- **`systemd-run --user --scope` com `MemoryMax` e `MemorySwapMax=0`:** se um processo vazar memória, só aquele escopo morre (`CONSTRAINT_MEMCG`) — seu desktop e os outros agentes continuam intactos.
- **Reserva de RAM (`MemAvailable >= MemoryMax + 1536 MiB`):** impede que builds sufoquem o sistema.

---

## 5. Como Usar as Skills no Seu Agente

As skills em `skills/*/SKILL.md` seguem o formato padrão Markdown (`name` + `description` no frontmatter), compatível com **Claude Code**, **Codex**, **Antigravity**, **OpenCode**, **T3 Code** e outros agentes com suporte a skills.

### Instalação rápida no seu repositório

```bash
# 1. Copie as skills desejadas para o diretório de skills do seu projeto ou agente
cp -r skills/* /caminho/do/seu/projeto/.agents/skills/
# (ou ~/.claude/skills/ | ~/.codex/skills/ | ~/.gemini/config/skills/ conforme a ferramenta)

# 2. Copie o template de regras do repositório
cp templates/AGENTS.md /caminho/do/seu/projeto/AGENTS.md

# 3. Copie o wrapper de proteção de memória (Linux)
cp scripts/safe-run.sh /caminho/do/seu/projeto/scripts/safe-run.sh
chmod +x /caminho/do/seu/projeto/scripts/safe-run.sh
```

---

## 6. As 5 Regras de Ouro

1. **Escopo disjunto por arquivo** antes de disparar agentes em paralelo — conflito de merge é sintoma de má coordenação.
2. **Especialize os modelos:** modelo forte para arquitetura/bugs difíceis/perf; workers rápidos para testes e pipelines; nuvem para módulos paralelos sem RAM local; **DeepSeek** como contingência de cota sob contrato fechado.
3. **Trate RAM e disco como recursos de primeira classe** (`flock` + `systemd-run` + poda imediata de worktrees).
4. **Exija evidência executável e visual** (compile `0/0`, rode testes comparando com a base, inspecione runtime/telas reais e aceite descartar o que ficou ruim).
5. **Mantenha um `AGENTS.md` vivo na raiz** para que qualquer modelo entre alinhado no primeiro segundo.

---

## Licença

MIT — use, adapte e compartilhe livremente.
