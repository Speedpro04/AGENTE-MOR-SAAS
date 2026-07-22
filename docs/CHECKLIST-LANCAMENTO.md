# Checklist de Lançamento — Linha SaaS

Rodado pelo `qa-deploy`. Item não verificado = item reprovado. Não existe
"provavelmente está ok".

---

## 1. Build e código

- [ ] `npm run build` passa sem erro
- [ ] `npx tsc --noEmit` sem erro
- [ ] `npm run lint` sem erro
- [ ] Testes existentes passam
- [ ] Nenhum `console.log` de debug no `dist/`
- [ ] Nenhum `TODO`/`FIXME` bloqueante em caminho crítico

## 2. Segredos (bloqueio absoluto)

- [ ] `grep -rE "sk_live|sk_test|service_role|SUPABASE_SERVICE" dist/` → **zero
      resultados**
- [ ] Nenhuma `VITE_*` contendo segredo (tudo com esse prefixo é público)
- [ ] `.env` não está commitado; `.env.example` está, sem valores reais
- [ ] Chave de modelo de IA só em Edge Function, nunca no client

## 3. Supabase

- [ ] **RLS ativa em todas as tabelas** — tabela sem policy é bloqueio de
      lançamento, não observação
- [ ] Policies testadas com usuário de outra org: não enxerga dado alheio
- [ ] Migrations versionadas e aplicadas; nada alterado só por painel
- [ ] Índice nas colunas usadas em `where`/`join` das queries quentes
- [ ] Backup/point-in-time recovery ativo no plano do projeto
- [ ] Se há isolamento por região, ambientes não estão cruzando dados

## 4. Stripe

- [ ] Modo **live** (não test)
- [ ] Produtos e preços criados em live, com os mesmos IDs referenciados no app
- [ ] Webhook apontando para a **URL de produção**
- [ ] Assinatura do webhook (`stripe-signature`) verificada no handler
- [ ] Handler **idempotente** — `event.id` repetido é ignorado
- [ ] Fluxos testados: assinar, cancelar, falha de pagamento, reativação
- [ ] Customer Portal habilitado e com link funcionando

## 5. Auth e permissão

- [ ] Rota protegida redireciona quem não está logado
- [ ] Limite de plano validado **no servidor**, não só escondendo botão
- [ ] Recuperação de senha funciona e o e-mail chega
- [ ] Sessão expira e renova corretamente

## 6. Deploy

- [ ] **Dockerfile** (regra fixa — nunca Nixpacks)
- [ ] Build multi-stage; imagem final sem `node_modules` de desenvolvimento
- [ ] Fallback SPA para `index.html` — refresh em rota interna **não** dá 404
- [ ] Variáveis de ambiente configuradas no EasyPanel
- [ ] Domínio apontado, SSL válido, `www` e apex resolvidos
- [ ] Healthcheck respondendo

## 7. Produto

- [ ] Toda tela tem estado de carregando, vazio e erro
- [ ] Mensagem de erro diz o que fazer, não só que deu errado
- [ ] Onboarding leva o usuário novo até o primeiro valor real
- [ ] E-mails transacionais chegam (boas-vindas, pagamento falhou, trial acabando)
- [ ] Imagens em **WebP** (nenhum JPEG/PNG no `dist/`), com `width`/`height`
      declarados
- [ ] Mobile: testado em 375px, nada estourado ou cortado
- [ ] `prefers-reduced-motion` respeitado

## 8. Compliance — só se `compliance_required: true`

- [ ] `compliance-sec` auditou e reportou
- [ ] Base legal definida por finalidade de dado pessoal
- [ ] Retenção e exclusão implementáveis
- [ ] Consentimento registrado
- [ ] Hashing/WORM onde exigido

---

## Veredito

```
Status: PRONTO PARA PRODUÇÃO | NÃO ESTÁ PRONTO
Motivo (se não pronto):
Itens não verificáveis (e por quê):
Riscos aceitos conscientemente:
```
