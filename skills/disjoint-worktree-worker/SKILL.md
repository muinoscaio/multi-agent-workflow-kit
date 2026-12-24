---
name: disjoint-worktree-worker
description: "Define a disciplina operacional de um agente worker em git worktree isolada: respeitar escopo estrito de arquivos, usar staging temporário limpo, preservar quebras de linha/encoding e entregar commits prontos para cherry-pick. Use em qualquer subagente implementador."
---

# Disjoint Worktree Worker

## Regras de Ouro do Worker

### 1. Respeito Absoluto ao Escopo
- Leia as listas `PODE editar` e `PROIBIDO editar` antes de modificar qualquer arquivo.
- Se descobrir um bug em um arquivo fora do seu escopo, **não o edite silenciosamente**: registre o caminho exato, sintoma e evidência no relatório final para o orquestrador decidir.
- Nunca altere diretórios de referência somente leitura nem a branch `main`.

### 2. Higiene de Diff e Repositório
- Preserve o formato original dos arquivos (CRLF vs LF, indentação, encoding) para que `git diff` mostre apenas mudanças reais.
- Antes de commitar, rode `git status` e `git diff --stat` e confirme que nenhum arquivo temporário, log, binário de teste ou edição fora do escopo entrou no índice.

### 3. Staging e Limpeza
- Se precisar montar ambiente temporário para build/teste, use uma pasta exclusiva em `/tmp/<tag-do-worker>` (preferindo symlinks somente leitura para diretórios grandes de assets/dependências).
- **Remova completamente** seu diretório `/tmp/<tag-do-worker>` antes de finalizar a tarefa (preservando apenas diretórios de prova/screenshots explicitamente solicitados).

### 4. Entrega Pronta para `cherry-pick`
- Valide build + testes obrigatórios usando o wrapper de recursos do projeto (`./scripts/safe-run.sh` ou equivalente).
- Faça commit limpo e descritivo na branch da sua `worktree` (sem push, salvo instrução explícita).
- Retorne um resumo objetivo contendo:
  1. SHA do commit e nome da branch.
  2. Lista dos arquivos alterados.
  3. Tabela Antes vs Depois com os resultados reais das verificações.
  4. Limitações, falhas pré-existentes ou próximos passos recomendados.
