# LINHA SAAS — Axos Hub

Fábrica de produtos SaaS. Esta pasta **não é um projeto** — é a linha de
produção que gera projetos.

## O que tem aqui

```
CLAUDE.md                  Mor — o orquestrador desta linha (leia primeiro)
.claude/agents/            os 5 subagentes, escopados só nesta pasta
docs/PLAYBOOK.md           o pipeline de produção, passo a passo
docs/CHECKLIST-LANCAMENTO.md  o portão antes de qualquer coisa ir ao ar
docs/STACK.md              stack fixo e por que cada escolha
template/                  esqueleto que vira um SaaS novo
```

## Stack fixo

Vite 6 + React 19 + TypeScript · Tailwind + shadcn/ui · Framer Motion ·
Supabase (Postgres/Auth/RLS/Edge Functions) · Stripe · Solara (IA) ·
Docker + EasyPanel.

## Como parir um SaaS novo

Abra o Claude Code **nesta pasta** e diga:

```
novo saas: <nome do produto>
```

O Mor faz a descoberta com você, copia o `template/` para uma pasta irmã, e
aciona o time. **Nunca trabalhe direto dentro de `template/`.**

## Regras da casa

- Repositório sempre **privado**
- Deploy **sempre Dockerfile**, nunca Nixpacks
- Toda feature de IA usa **Solara**, nunca IA genérica
- RLS em toda tabela do Supabase, desde a primeira
- `VITE_*` é público — segredo nunca entra ali
