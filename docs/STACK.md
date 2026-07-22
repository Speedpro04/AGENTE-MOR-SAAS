# Stack da Linha SaaS — o quê e por quê

Stack fixo. Muda só por decisão explícita de Henrique, e a decisão vira nota
aqui embaixo.

| Camada | Escolha | Por quê |
|---|---|---|
| Build | **Vite 6** | SaaS é app atrás de login: SEO não importa dentro do app. Build rápido, HMR instantâneo, saída estática que qualquer container serve. Sem lock-in de framework fullstack. |
| UI | **React 19 + TypeScript** | Ecossistema maior, tipagem pega erro de contrato antes do runtime. |
| Estilo | **Tailwind + shadcn/ui** | shadcn entra como código no repo, não como dependência — dá para editar. Zero CSS órfão. |
| Animação | **Framer Motion** (`motion/react`) | Dentro de app, animação é feedback, não espetáculo. 150–250ms. |
| Rotas | **React Router v7** | Padrão de SPA. Rotas protegidas por auth. |
| Dados | **TanStack Query** | Cache, revalidação e estados de loading/erro resolvidos. Elimina `useEffect + fetch`. |
| Formulário | **React Hook Form + Zod** | Um schema Zod valida no front e documenta o contrato do backend. |
| Backend | **Supabase** | Postgres de verdade + Auth + RLS + Storage + Edge Functions. Multi-tenant sai barato com RLS. |
| Pagamento | **Stripe** | Checkout + Customer Portal prontos. Webhook como fonte da verdade. |
| IA | **Solara** | Regra da Axos Hub: toda feature de IA carrega Solara. Chamada sempre via Edge Function. |
| Deploy | **Docker + EasyPanel** | Regra fixa: Dockerfile, **nunca Nixpacks**. |

## Fronteira com a linha-web

O app SaaS **não hospeda** a landing page pública. Home, pricing público, blog e
qualquer página que precise ranquear no Google ou ser citada por IA são
construídos na **`linha-web`** (SSG, SEO/GEO resolvidos), apontando para o app
via subdomínio (`app.dominio.com`).

Separar isso evita o pior dos dois mundos: SPA que não indexa e app inchado de
conteúdo de marketing.

## Limites que você não atravessa

- `VITE_*` vai inteiro para o bundle público. Só chave anon/publishable.
- `service_role` e chave secreta do Stripe só em Edge Function.
- Regra de acesso vive em RLS. Esconder botão no front não é permissão.
- Limite de plano é checado no servidor, sempre.

## Decisões registradas

<!-- Data — decisão — motivo -->
- 2026-07-22 — Vite em vez de Next.js — SaaS é app autenticado; conteúdo público
  fica na linha-web.
