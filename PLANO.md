# Plano de execução — Sleep Cycle Calculator

## 1. Base científica e decisões de produto

| Fato | Fonte | Decisão no app |
|---|---|---|
| Ciclo de sono dura **~90 min em média** (faixa 90–110 min); 4–6 ciclos por noite (N1 → N2 → N3 → N2 → REM) | [StatPearls / NCBI](https://www.ncbi.nlm.nih.gov/books/NBK526132/) | 90 min é o padrão, mas **configurável (80–120 min)** |
| 1º ciclo costuma ser mais curto (70–100 min); os seguintes 90–120 min | [Sleep Foundation](https://www.sleepfoundation.org/stages-of-sleep) | Tela "Como funciona" explica que é uma aproximação |
| Latência normal para adormecer: **10–20 min**; < 8 min sugere privação de sono | [Sleep Foundation](https://www.sleepfoundation.org/sleep-latency); [meta-análise 2023](https://pubmed.ncbi.nlm.nih.gov/37442016/) | Flags 5/10/15/30 min mantidas; aviso ao escolher "Exausto" |
| Acordar em **sono profundo (N3)** causa mais *sleep inertia* que em N1/N2 (REM intermediário) | [Sleep Med Rev](https://pubmed.ncbi.nlm.nih.gov/12531174/); [PMC6710480](https://pmc.ncbi.nlm.nih.gov/articles/PMC6710480) | Justifica a premissa: acordar no fim do ciclo |
| Adultos: **≥ 7 h por noite** | [Consenso AASM/SRS 2015](https://aasm.org/seven-or-more-hours-of-sleep-per-night-a-health-necessity-for-adults/); [PMC4434546](https://pmc.ncbi.nlm.nih.gov/articles/PMC4434546/) | Classificação por **duração total de sono** |

Classificação de qualidade (baseada na duração total, para funcionar com qualquer duração de ciclo):

- 🟢 **Ideal:** ≥ 7 h (com 90 min: 5–6 ciclos)
- 🟡 **Aceitável:** 6 h a < 7 h (com 90 min: 4 ciclos) — "abaixo do recomendado"
- 🔴 **Ruim:** < 6 h (com 90 min: 1–3 ciclos)

O app é uma **estimativa educacional, não um dispositivo médico** — isso é dito na tela "Sobre".

## 2. Fases

| Fase | Conteúdo |
|---|---|
| 0 — Setup | `flutter create`, `flutter_lints`, CI (GitHub Actions: format, analyze, test) |
| 1 — Domínio | `lib/domain/` em Dart puro + testes (virada da meia-noite, janela, flags, classificação) |
| 2 — UI | Tema escuro M3 com contraste AA, tela inicial, resultados com cor **+ ícone + rótulo** |
| 3 — Janela | "Acordar antes de X" com destaque da melhor opção; modo inverso "quando dormir?" |
| 4 — Acabamento | Tela Sobre/Fontes, configurações persistidas, i18n pt-BR/en, botão "Criar alarme" (Android) |
| 5 — Entrega | Ícone, build release, README atualizado |

## 3. Estrutura

```
lib/
  core/      tema, formatação, utilitários
  domain/    regras de cálculo (sem Flutter)
  data/      persistência de configurações
  l10n/      traduções (ARB)
  ui/        telas e widgets
test/
```
