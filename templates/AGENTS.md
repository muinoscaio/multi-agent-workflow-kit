# AGENTS.md — Diretrizes do Repositório para Agentes de IA

> Copie este arquivo para a raiz do seu repositório e preencha os campos entre `<...>`.

## 1. Objetivo e Fidelidade do Produto
- **Produto:** `<nome e resumo claro do sistema>`
- **Objetivo real:** `<o que significa pronto — nunca simplificar ou substituir por mock/protótipo>`
- **Invariantes inegociáveis:**
  - `<ex.: integridade financeira / saldo fecha em zero>`
  - `<ex.: compatibilidade com migrações e dados existentes>`
  - `<ex.: zero regressão em contratos de API pública>`

## 2. Modelo de Coordenação (Orquestrador + Workers)
- **Orquestrador:** define escopos, publica contratos compartilhados na `main` antes das ondas paralelas, revisa evidências e é o **único** autorizado a integrar na `main` via `cherry-pick` ou merge verificado.
- **Workers:** atuam exclusivamente em `git worktree` isolada, respeitando estritamente a lista de arquivos `PODE editar` e `PROIBIDO editar`.
- **Nunca fazer merge automático** sem build limpa e verificação real.
- **Podar worktrees** imediatamente após a integração na `main`.

## 3. Distribuição de Modelos e Política de Cotas
- **Arquitetura crítica, bugs difíceis e performance:** Claude Opus.
- **Fluxos E2E, lógica de domínio e integrações:** GPT / Codex.
- **Testes em massa, refatorações delimitadas, UI sobre contrato e pipelines:** Workers rápidos (ex.: Gemini Helium).
- **Frente assíncrona em nuvem (zero RAM local):** Claude Duet / Cloud (módulos isolados, docs, scripts, copy/localização).
- **Contingência quando uma conta bater limite:** pausar **somente** a conta limitada (mantendo worktree intacta) e continuar a esteira com **DeepSeek V4.1 Flash (`high`)** sob contrato fechado e revisão do orquestrador.
- **Contas/cotas protegidas:** `<liste aqui contas que nunca devem ser gastas automaticamente>`.

## 4. Comandos Oficiais e Limites Físicos
- Sempre executar builds e testes pesados pelo wrapper de recursos (`./scripts/safe-run.sh`):
  - Build: `./scripts/safe-run.sh run 2048 300s <comando-de-build>`
  - Testes: `./scripts/safe-run.sh run 1536 300s <comando-de-testes>`
- **Nunca** encerrar aplicativos pessoais do usuário para liberar memória.
- **Nunca** abrir janelas de teste no monitor do usuário (usar modo `--headless` ou display virtual isolado como `Xvfb`).
- **Nunca** gravar segredos, tokens ou ambiente completo em logs/commits.

## 5. Portões de Qualidade Obrigatórios
1. Build de desenvolvimento e produção com **0 erros e 0 avisos novos**.
2. Suítes automatizadas passando (e qualquer falha pré-existente comprovada contra a linha de base).
3. Verificação real em runtime/UI (sem erros de console, sem vazamentos de memória/conexões, layout conferido).
4. Worktree e diretórios temporários (`/tmp/...`) limpos antes do commit final.
