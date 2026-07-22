-- ============================================================
-- Fundação multi-tenant. Multi-tenant não se adiciona depois:
-- nasce junto com a primeira tabela.
--
-- REGRA: toda tabela criada neste projeto precisa de RLS.
-- Tabela sem policy é bloqueio de lançamento.
-- ============================================================

create extension if not exists "pgcrypto";

-- ---------- Organizações (o tenant) ----------
create table public.orgs (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  created_at  timestamptz not null default now()
);

-- ---------- Vínculo usuário <-> org ----------
create type public.member_role as enum ('owner', 'admin', 'member');

create table public.org_members (
  org_id     uuid not null references public.orgs(id) on delete cascade,
  user_id    uuid not null references auth.users(id) on delete cascade,
  role       public.member_role not null default 'member',
  created_at timestamptz not null default now(),
  primary key (org_id, user_id)
);

create index org_members_user_id_idx on public.org_members(user_id);

-- ---------- Assinatura (espelho do Stripe) ----------
-- O app consulta esta tabela, nunca a API do Stripe a cada request.
-- Quem escreve aqui é o webhook, não o client.
create table public.subscriptions (
  org_id               uuid primary key references public.orgs(id) on delete cascade,
  stripe_customer_id   text unique,
  stripe_subscription_id text unique,
  status               text not null default 'inactive',
  price_id             text,
  current_period_end   timestamptz,
  updated_at           timestamptz not null default now()
);

-- ---------- Idempotência do webhook do Stripe ----------
-- Stripe reenvia eventos. Sem isto, cobrança duplicada é questão de tempo.
create table public.stripe_events (
  id           text primary key,
  processed_at timestamptz not null default now()
);

-- ============================================================
-- RLS
-- ============================================================
alter table public.orgs           enable row level security;
alter table public.org_members    enable row level security;
alter table public.subscriptions  enable row level security;
alter table public.stripe_events  enable row level security;
-- stripe_events fica sem policy de propósito: só service_role acessa.

-- Helper: orgs do usuário autenticado.
-- security definer para evitar recursão de RLS ao consultar org_members.
create or replace function public.user_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select org_id from public.org_members where user_id = auth.uid()
$$;

create policy "membro lê a própria org"
  on public.orgs for select
  using (id in (select public.user_org_ids()));

create policy "membro lê membros da própria org"
  on public.org_members for select
  using (org_id in (select public.user_org_ids()));

create policy "membro lê a assinatura da própria org"
  on public.subscriptions for select
  using (org_id in (select public.user_org_ids()));

-- Escrita em subscriptions é exclusiva do webhook (service_role, que ignora
-- RLS). Nenhuma policy de insert/update aqui é intencional.
