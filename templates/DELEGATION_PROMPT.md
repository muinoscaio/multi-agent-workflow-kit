# Template de Prompt de Delegação (Escopo Disjunto)

Copie e preencha para cada worker da onda paralela:

```markdown
Você é o agente **<Papel / Especialidade>** no projeto **<Nome do Projeto>**.

## Contexto
- Base atual na `main`: `<SHA>`
- Contratos compartilhados já publicados em: `<arquivos de interface/schema>`

## Objetivo Mensurável
1. `<Entrega concreta 1 + métrica ou comportamento esperado>`
2. `<Entrega concreta 2 + métrica ou comportamento esperado>`

## Escopo ESTRITAMENTE DISJUNTO (NÃO edite fora desta lista!)
Você pode editar SOMENTE:
- `<caminho/exato/1>`
- `<caminho/exato/2>`

PROIBIDO editar (em trabalho paralelo de agentes irmãos ou protegidos):
- `<caminho/do/agente-irmao-1>`
- `<caminho/do/agente-irmao-2>`
- `<arquivos de referência somente leitura>`

## Restrições de Execução e Recursos
- Todos os comandos pesados devem rodar via `./scripts/safe-run.sh`.
- Não abrir janelas na tela do usuário (usar `--headless` ou display virtual isolado).
- Se precisar de diretório de staging temporário, usar `/tmp/<tag-unica>` e removê-lo completamente antes de encerrar.

## Validação Obrigatória Antes do Commit
1. Build de desenvolvimento e produção com **0 avisos e 0 erros**.
2. Rodar `<suíte de testes 1>` e `<suíte de testes 2>` — reportar números exatos (Antes vs Depois).
3. Se houver impacto visual/UI/runtime, executar em modo headless/virtual e inspecionar os resultados reais.
4. Remover arquivos temporários, garantir `git status` limpo apenas com arquivos do escopo e fazer commit na branch da sua worktree.

## Formato da Resposta Final
- SHA do commit e nome da branch.
- Tabela Antes vs Depois com os números reais coletados.
- Lista honesta de qualquer limitação, falha pré-existente ou risco residual encontrado.
```
