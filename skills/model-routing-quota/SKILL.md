---
name: model-routing-quota
description: "Distribui tarefas entre múltiplos modelos de IA (Gemini, Claude Opus, GPT/Codex, Claude Cloud/Duet e DeepSeek V4.1 Flash) conforme a complexidade e gerencia limites de cota sem parar o projeto. Use ao planejar ondas multi-modelo ou ao lidar com rate limits."
---

# Model Routing & Quota Survival

## Matriz de Roteamento por Complexidade

1. **Orquestração, Arquitetura e Revisão → Modelo de Raciocínio Alto (ex.: Gemini High Reasoning)**
   - Mantém visão global do repositório, quebra escopos disjuntos, revisa diffs/capturas e coordena merges.
   - Evite gastar essa cota em varreduras mecânicas ou tarefas repetitivas.

2. **Bugs Difíceis, Performance Crítica e Acabamento Exigente → Claude Opus**
   - Ideal para: memory leaks, race conditions, profiling de latência/frame time, arquitetura sensível, iluminação/UI de alto rigor visual.
   - Não desperdice a janela de cota (ex.: limite de 5h) em CRUD simples, boilerplate ou tarefas repetitivas.

3. **Fluxos E2E, Lógica de Domínio e Integrações → GPT / Codex**
   - Ideal para: regras de negócio, fluxos ponta a ponta, persistência, permissões, controles/inputs e simulações longas de validação.
   - Sempre exija build + testes executados antes do commit final.

4. **Produção Rápida e Disciplinada → Workers Secundários (ex.: Gemini Helium)**
   - Ideal para: varrer dezenas/centenas de suítes de testes, corrigir smokes/tipagem/NREs, ingestão e auditoria de assets, telas estruturadas sobre contrato fechado e scripts de pipeline.

5. **Frente Assíncrona em Nuvem (Zero RAM Local) → Claude Duet / Cloud**
   - Ideal para: módulos puros sem dependência de runtime local, shaders/algoritmos isolados, copy/localização, documentação técnica, áudio e auditorias.
   - Sempre revise a saída antes de integrar (descarte sem hesitar o que não atingir o padrão visual ou técnico).

6. **Contingência / Quando Acaba a Cota → DeepSeek V4.1 Flash (`high`)**
   - Acione quando contas principais baterem limite de janela/cota.
   - Recorte tarefas em **contratos fechados, módulos isolados e critérios de teste objetivos** (parsers, testes unitários, correções pontuais, módulos C#/TS/Python bem especificados).
   - O orquestrador sempre revisa e testa antes de integrar na `main`.

## Protocolo de Rate Limit (Sobrevivência a Cotas)
1. **Pause somente a conta que atingiu o limite** — nunca interrompa as demais frentes.
2. **Preserve a `worktree` e o staging** do agente pausado para retomada instantânea no reset da janela.
3. **Redistribua novas tarefas independentes** para os modelos/contas disponíveis (ou fallback DeepSeek) enquanto aguarda o reset.
4. **Respeite contas/cotas protegidas** declaradas no `AGENTS.md`: nunca substitua provedor silenciosamente nem consuma cotas bloqueadas pelo usuário.
