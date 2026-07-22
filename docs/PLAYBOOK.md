# Playbook da Linha SaaS

O pipeline que o Mor executa. Cada etapa tem dono e critério de saída — sem
critério de saída atendido, não passa para a próxima.

---

## Etapa 0 — Descoberta

**Dono:** Mor, direto com Henrique. **Não se delega.**

Perguntas obrigatórias. Se alguma ficar sem resposta, a linha para:

1. Qual problema o produto resolve, e para quem exatamente?
2. Como cobra? (assinatura mensal/anual, tiers, trial, cobrança por uso)
3. Quais regiões ativas? Há exigência regulatória? (define
   `compliance_required`)
4. Tem feature de IA? (se sim → **Solara obrigatório**)
5. Precisa de página pública indexável? (se sim → abre projeto irmão na
   `linha-web`)

**Saída:** bloco `PROJETO ATUAL` preenchido no `CLAUDE.md` do repo novo.
Nada inventado.

---

## Etapa 1 — Scaffold

**Dono:** Mor.

- Copia `template/` → `../<nome-do-produto>/`
- Preenche o `CLAUDE.md` do novo repo com o contexto da Etapa 0
- `git init` + primeiro commit
- Repositório **privado**

**Saída:** `npm install && npm run build` passa limpo no repo novo.

---

## Etapa 2 — Fundação (paralelo)

Os três rodam ao mesmo tempo. Não espere um para começar o outro.

| Dono | Entrega |
|---|---|
| `backend-dev` | Schema Supabase com `org_id`, **RLS em toda tabela**, tabela `subscriptions`, produtos e preços no Stripe (modo test), webhook idempotente |
| `frontend-dev` | Shell do app: auth, layout, rotas protegidas, design tokens no Tailwind, estados de loading/vazio/erro |
| `copy-seo` | Naming, tom de voz, copy de onboarding, copy da tela de pricing |

**Saída:** login funciona ponta a ponta; usuário novo cria org e chega no
dashboard vazio com copy que ensina o que fazer.

---

## Etapa 3 — Feature loop

Repete por feature. Ciclo curto: uma feature de cada vez, inteira.

1. Mor recorta a feature e define o contrato de dado (formato exato que o front
   vai consumir)
2. `backend-dev` e `frontend-dev` **em paralelo**, contra o contrato acordado
3. **Mor revisa a costura** — é aqui que quase todo bug nasce: o backend
   entregou `snake_case` e o front esperava `camelCase`, o campo é nullable e o
   front não trata, o limite de plano não existe no servidor
4. `qa-deploy` valida: build limpo, `tsc --noEmit`, testes, nada quebrado
5. Se algo falhou, volta para o dono — **não escala para Henrique antes de
   tentar resolver**

**Saída da feature:** funciona no caminho feliz **e** nos estados de erro,
vazio e sem permissão.

---

## Etapa 4 — Portão de lançamento

**Dono:** `qa-deploy`, com `compliance-sec` antes se `compliance_required:
true`.

Roda o `CHECKLIST-LANCAMENTO.md` **inteiro**. Veredito explícito:
**"pronto para produção"** ou **"não está pronto, motivo X"**. Não existe
"acho que está ok".

---

## Anti-padrões desta linha

- Começar feature sem contrato de dado definido → retrabalho garantido
- Tabela sem RLS "para resolver depois" → nunca é depois, é vazamento
- Confiar no redirect de sucesso do Stripe em vez do webhook → assinatura fantasma
- Landing page de marketing dentro do app → nasce sem SEO e morre sem tráfego
- Refatoração grande não pedida no meio de uma feature
- Aprovar deploy sem rodar build
