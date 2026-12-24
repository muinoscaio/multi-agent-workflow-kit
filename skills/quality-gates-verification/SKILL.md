---
name: quality-gates-verification
description: "Impõe portões objetivos de qualidade antes de aceitar qualquer entrega de agente (compilação 0/0, testes comparados com a base, auditoria de memória/runtime e inspeção visual real). Use antes de aprovar commits ou integrar branches na main."
---

# Quality Gates & Verification

Nenhum código entra na `main` baseado apenas em "parece certo" ou "compilou localmente sem rodar testes".

## Portões Obrigatórios

### 1. Compilação e Análise Estática (`0/0`)
- Rode tanto o build de **desenvolvimento** quanto o de **produção/release**.
- Exija **0 erros e 0 avisos novos**.

### 2. Testes Automatizados & Linha de Base
- Execute todas as suítes afetadas (unitários, integração, E2E/smokes).
- Quando encontrar uma falha, **nunca presuma** que é ruído ou bug antigo: rode o mesmo teste na linha de base (`main`) para provar se é pré-existente ou regressão introduzida.
- Para lógica crítica (finanças, estado, simulação), verifique **determinismo** (duas execuções com a mesma entrada produzem o mesmo resultado) e **invariantes** (saldos fecham, hashes canônicos intactos).

### 3. Saúde de Memória e Performance
- Verifique encerramento limpo (zero leaks de objetos/conexões/handles, zero `SIGABRT`/crashes ao sair).
- Para loops frequentes ou rotas quentes, meça **Antes vs Depois** (latência p95/p99, alocações por operação/quadro, consumo de RAM/VRAM) em tabela comparativa real.

### 4. Inspeção Visual / Runtime Real ("Olho Real")
- Para qualquer mudança de UI, layout ou renderização:
  - Execute em ambiente headless ou display virtual isolado (`Xvfb`).
  - Gere screenshots reais (múltiplas resoluções e estados, ex.: dia/noite, vazio/cheio, mobile/desktop).
  - **Abra e inspecione visualmente cada captura** procurando cortes de texto, sobreposições, clipping, desalinhamento ou artefatos — corrija e recapture antes de commitar.

### 5. Honestidade Radical no Relatório
- Reporte exatamente o que passou, o que falhou, o que não foi testado e quais gargalos ainda restam fora do escopo.
- Nunca declare "100% pronto" escondendo falhas intermitentes ou limitações conhecidas.
