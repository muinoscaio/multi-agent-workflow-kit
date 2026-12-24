---
name: linux-resource-guard
description: "Protege máquinas Linux (especialmente 16 GB RAM) contra OOM, travamentos e invasão de tela ao rodar vários agentes de IA em paralelo usando flock, systemd-run --user --scope e displays virtuais isolados. Use sempre que executar builds, testes ou apps gráficos com múltiplos agentes."
---

# Linux Resource Guard (16 GB RAM sem OOM)

## Por Que Máquinas Travam com Multi-Agentes
Agentes pensando e editando arquivos usam pouca RAM. O que causa OOM é **dois ou mais builds/testes pesados executando ao mesmo tempo** (compiladores, bundlers, containers, navegadores headless ou engines gráficas).

## Regras Obrigatórias

### 1. Serializar Comandos Pesados com `flock`
- Todo comando pesado (build, suíte de testes, render, export, container) deve passar por um lock global (ex.: `./scripts/safe-run.sh`).
- Agentes continuam pensando e editando código em paralelo, enquanto comandos pesados entram ordenadamente na fila.

### 2. Escopo Isolado com Teto Rígido (`systemd-run`)
- Execute cada comando pesado dentro de um cgroup temporário:
  - `systemd-run --user --scope --quiet --collect -p MemoryMax=<MB>M -p MemorySwapMax=0`
- Se um processo vazar memória, o kernel encerra **apenas aquele escopo** (`CONSTRAINT_MEMCG`), preservando o desktop, IDE, navegador e os outros agentes.
- Exija uma reserva mínima no host antes de iniciar (`MemAvailable >= MemoryMax + 1536 MiB`).
- Aplique `timeout` **somente depois** de adquirir o `flock` (para o tempo na fila não estourar o timeout).

### 3. Domar Compiladores e Runners
- **.NET / Roslyn:** `DOTNET_PROCESSOR_COUNT=1`, `DOTNET_GCHeapHardLimit=0x58000000`, `-m:1`, `/p:UseSharedCompilation=false`, `/p:BuildInParallel=false`.
- **Node / TS / Vite:** `NODE_OPTIONS=--max-old-space-size=2048` e `--maxWorkers=2`.
- **Rust / C++:** limitar jobs com `-j 2`.

### 4. Proteção do Ambiente do Usuário
- **Nunca encerre aplicativos pessoais do usuário** para liberar memória. Se a RAM livre ficar abaixo da reserva obrigatória, pare, reporte a causa e peça orientação ao usuário.
- **Nunca abra janelas de teste no monitor do usuário:** use `--headless` (removendo `DISPLAY`, `WAYLAND_DISPLAY`, `XAUTHORITY`) ou um display virtual isolado (`Xvfb`).
- **Limpe `/tmp` e worktrees encerradas** continuamente para evitar lotar o disco raiz (`/`) ou o volume do projeto.
