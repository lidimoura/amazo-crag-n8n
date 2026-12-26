-- ============================================================================
-- Encontro d'água hub — Seed Camada Prata v1 (Etapa 1B)
-- Backfill de linhagem nas 6 linhas públicas + V10.29.0 pública + 4 docs private_mazo
-- Idempotente: pode ser reexecutado com segurança.
-- ATENÇÃO: Executar SOMENTE com OY4KiFMcYJRGzxo4 e GcshtxJYIVBxhsh5 blindados!
-- ============================================================================

-- 1. Backfill de linhagem nas 6 linhas existentes (public_amazo)
UPDATE public.crag_documents
SET
    source_repo = 'encontro-dagua-hub/amazo-crag-n8n',
    source_path = 'supabase/seed_hub_crag_documents.sql#' || source_name,
    updated_at = NOW()
WHERE source_repo IS NULL
  AND tenant_id = 'hub';

-- 2. UPSERT dos 5 documentos canônicos (1 public_amazo V10.29.0 + 4 private_mazo)
INSERT INTO public.crag_documents (
    tenant_id, source_name, access_scope, domain, source_repo, source_path,
    chunk_index, content, metadata, approved, approved_by
)
VALUES
(
    'hub',
    '07-contexto-amazo-linkdagua-v10-29.md',
    'public_amazo',
    'link_dagua',
    'lidimoura/link-dagua',
    'docs/CONTEXTO_AMAZO_LINKDAGUA.md',
    0,
    $$link d'água V10.29.0 — Resumo Oficial SSOT (Amazô SDR & CS):
- Papel da Amazô no link d'água: SDR (pré-vendas com SPIN Selling + CNV, máx. 1 pergunta aberta leve) e CS (suporte pós-entrega). Demonstrações de gotas d'água ficam EXCLUSIVAMENTE no Showcase e no @Amazoagent_bot.
- Planos oficiais vigentes (modelo feito para você por especialista dedicada em CS + atenção da PO + prova d'água gratuita antes da entrega oficial em TODOS os planos):
  - Gratuito (R$ 0 · até 3 meses renováveis): até 3 links principais + até 3 ícones sociais, foto/logo 1:1, bio curta, 1 QR Code dinâmico único e página ponte obrigatória (até 10s).
  - Simples (R$ 29 pagamento único · 6 meses): sem página ponte obrigatória, chave PIX protegida com descrição + comprovante no WhatsApp, WhatsApp personalizado, Copiar Contato, personalização temática (1 cor central) e presente d'água (imagem de fundo 9:16).
  - Completo (R$ 149 regular pagamento único · 1 ano; lotes promocionais quando ativos na LP: 1º lote R$ 87 / 10 primeiros e 2º lote R$ 97 até 25/12/2026 prorrogável até 31/01/2027): tudo do Simples + presente d'água (consultoria estratégica exclusiva com Lídi Moura PO + revisão de bio e botões), galeria até 10 itens com CTA/WhatsApp exclusivo, FAQ sanfona, vídeos incorporados, personalização completa (cores, bordas, 3 modos de fundo, banner 16:9 e fundo 9:16), documentos/PDF com botão Visualizar e tradução trilíngue PT/EN/ES + canal de sugestões.
- Combo presença d'água: brand d'água (BrandKit + BrandBook PDF pronto para IAs) + Google Perfil de Empresa com até 3 meses de manutenção estratégica.
- Termo de Parceria Padrão: Plano Completo por 1 ano (12 meses), avaliação verificada no Google Perfil de Empresa, vitrine na Galeria (/gallery, categoria Parceiros) + LinkedIn do hub, divulgação mútua e 20% em indicações diretas fechadas.
- Recursos V10.29.0: governança por cartão (card_plan, validity, pausa/ativação em 1 clique em Meus Projetos), página ponte automatizada de Pausa/Renovação (pausa-renovacao), filtros por categoria, Doc Vivo de Onboarding e histórico de versões.
- Política afirmativa de pagamento social: ONGs, coletivos, projetos sociais, comunidades ribeirinhas, indígenas, quilombolas, pessoas pretas, mães/pais empreendedores solo, neurodivergentes e pais atípicos, PcD, pessoas em retomada e LGBTQIAPN+ podem solicitar avaliação caso a caso diretamente com Lídi Moura (agentes nunca prometem nem citam percentual fixo automaticamente).
- Grafia oficial: Encontro d'água hub, link d'água, prova d'água, presente d'água, presença d'água, brand d'água, gotas d'água, hub. Vocabulário antirracista obrigatório (zero termos com radical clar- para comunicação/interface).$$,
    '{"version":"V10.29.0","layer":"silver","ssot":true}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    'mazo-01-diretrizes-mestras-v2.md',
    'private_mazo',
    'governanca',
    'encontro-dagua-hub/hub-os-guIA',
    'docs/Hub_OS_Diretrizes_Mestras.md',
    0,
    $$Hub OS — Diretrizes Mestras v2.0 (24/12/2026) — SOMENTE MAZÔ (private_mazo):
- Fundadora, CEO, Product Owner (PO) oficial do link d'água e Analista de Requisitos, Negócios & Dados: Lídi Moura (lidimoura).
- Natureza do Encontro d'água hub: exclusivamente laboratório e agência digital 100% online/remoto em Manaus-AM (aberto a eventos presenciais/online e parcerias; marca em verificação no INPI).
- Tabela legada R$ 80/197 e LP legada hub.encontrodagua.com estão DESCARTADAS. SSOT vigente: V10.29.0 (Gratuito R$ 0, Simples R$ 29, Completo R$ 149 / lotes R$ 87 e R$ 97 via app_settings.lp_offer_config, Combo presença d'água, Parceria 1 ano / 20%, Diagnóstico R$ 180, brand d'água Essencial a partir de R$ 390, Orquestração Custo Zero a partir de R$ 680, Streamlit + Relatório a partir de R$ 890, Agentes IA a partir de R$ 80/mês + setup).
- Data Lake Medalhão no Supabase (bcdyxnauokxikrtmhnlm): Bronze (GitHub, Drive, tabelas operacionais link d'água; futuro OCI Object Storage 20 GB Free) -> Prata (crag_documents com access_scope/linhagem/hash, mazo_po_decisions_backlog, amazo_sanitized_insights, notifications com RLS) -> Ouro (6 Views security_invoker restritas a service_role).
- Workflows ativos n8n OCI: Mazô Privada pnlkFsWccLd6RpqV (@MazoHub_bot, chat_id exclusivo), Alertas Mazô fRInKGocYWuzh25B, Amazô Telegram GcshtxJYIVBxhsh5 v1.4.1 (memória 12 msgs + retryOnFail), Amazô LP/Galeria OY4KiFMcYJRGzxo4 (blindada em gold_amazo_public_knowledge), Showcase Gotas nW2nGRiLgfPS26Zk, Fábrica de Cartões IA a2kpJCT3jXugStZS e Roteador LLM Gratuito CjfbSxKwSU5NdJc4.
- Governança: Zero Hardcoding, Zero-Client-Side Key (proibido VITE_/NEXT_PUBLIC_ para chaves LLM), isolamento por projeto GCP/AI Studio, Cloudflare Workers para link d'água (proibido Vercel Hobby comercial), LGPD sanitizada no ClickUp e BI.
- Dinâmica NEXUS (TDAH-friendly): acolher ideias paralelas no Cofre (mazo_po_decisions_backlog) e redirecionar o foco para a prioridade crítica.
- SSOT no Google Drive compartilhado (00_Hub_OS_Governanca): Google Doc ID 1aSicay1HIen80r5yNae-qN0gNly1VcuW5gLXzefAm4I + ClickUp cards 17ty0v093ha e 17ty0v030fz.$$,
    '{"version":"2.0","layer":"silver","audience":"mazo_only"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    'mazo-02-glossario-po-pm-e-esteira.md',
    'private_mazo',
    'product_owner',
    'encontro-dagua-hub/hub-os-guIA',
    'docs/GLOSSARIO_PO_PM_HUB.md',
    0,
    $$Glossário Vivo de PO/PM & Esteira Modular M0-M6 (Modo /po da Mazô — private_mazo):
- Discovery (Descoberta): investigação estruturada antes de construir — entender problema real, persona, jornada AS-IS/TO-BE e validar hipótese com usuários antes de escrever código.
- PRD (Product Requirements Document): documento de requisitos do produto (objetivo, escopo, regras de negócio, fluxos, critérios de aceite e métricas).
- BRD (Business Requirements Document): documento de requisitos de negócio focado em valor, metas, restrições comerciais e stakeholders.
- User Story (História de Usuário): "Como [persona], quero [ação] para [valor/benefício]".
- Gherkin (Critérios de Aceite): Dado (contexto) / Quando (ação) / Então (resultado verificável).
- MoSCoW (Priorização): Must have (essencial agora), Should have (importante, mas não trava o lançamento), Could have (desejável se sobrar tempo), Won't have (fora desta versão).
- RICE (Score de Priorização): (Reach × Impact × Confidence) / Effort — ajuda a decidir qual feature traz mais retorno com menos esforço.
- DoR (Definition of Ready): checklist mínimo para uma demanda entrar em execução (objetivo, escopo, regra de negócio e critério de aceite definidos).
- DoD (Definition of Done): checklist de conclusão real (testado, validado pela métrica STAR, documentado e publicado com segurança).
- North Star Metric: indicador principal que traduz valor real entregue ao cliente (ex.: cartões ativos com engajamento/scans reais no link d'água).
- Esteira Modular M0-M6 (ClickUp Cockpit Único): M0 Entrada & Pasta (obrigatório) -> M1 Descoberta AS-IS/TO-BE & Briefing -> M2 Proposta Comercial -> M3 Brand d'Água & Organização -> M4 Presença Orgânica (GBP + link d'água) -> M5 Solução Técnica (Dados/IA/Automação) -> M6 QA STAR, Handoff & Template (obrigatório).$$,
    '{"version":"1.0","layer":"silver","audience":"mazo_only"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    'mazo-03-framework-dagua-pitch-cnv.md',
    'private_mazo',
    'comunicacao_pitch',
    'encontro-dagua-hub/hub-os-guIA',
    'docs/FRAMEWORK_DAGUA_COMUNICACAO_E_PITCH.md',
    0,
    $$Framework d'Água — Comunicação, Storytelling & Pitch (Modos /pitch e /canais da Mazô — private_mazo):
- Fundamento Narrativo (John Truby adaptado ao hub): o CLIENTE é sempre o protagonista da história; o Encontro d'água hub e Lídi Moura atuam como guia estratégico que remove atritos digitais.
- Estrutura de Pitch em 4 blocos (curto para DM/LinkedIn/reunião):
  1. Situação e Dor real (em palavras concretas do público, sem jargão).
  2. Virada estratégica (o que muda quando a pessoa organiza dados, marca ou presença digital).
  3. Prova concreta (case real validado, ex.: link d'água, 1º lugar Hackathon ONE G9, 2º lugar ONE G10, prova d'água gratuita antes da entrega).
  4. Convite leve (próximo passo único, sem pressão de venda).
- CNV (Comunicação Não Violenta) em vendas e CS: Observação (fato sem julgamento) -> Sentimento/Impacto -> Necessidade real -> Pedido concreto e leve.
- Regras de marca em qualquer copy ou roteiro: manter apenas Encontro (e Amazô, Mazô, Lídi Moura) com inicial maiúscula em termos da marca (Encontro d'água hub, link d'água, prova d'água, presente d'água, presença d'água, brand d'água, gotas d'água, hub).
- Vocabulário antirracista obrigatório: bloquear termos com radical clar- para comunicação/interface; usar assertividade, objetividade, nitidez, precisão, especificidade, transparência, direcionamento ou tema luminoso/modo diurno.$$,
    '{"version":"1.0","layer":"silver","audience":"mazo_only"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    'mazo-04-playbook-po-e-escuta.md',
    'private_mazo',
    'link_dagua_po',
    'lidimoura/link-dagua',
    'docs/PLAYBOOK_PO_JORNADA_CLIENTE.md',
    0,
    $$Playbook PO, Escuta Estratégica & Onboarding CS do link d'água (private_mazo):
- Fontes vinculadas no repositório link-dagua: docs/PLAYBOOK_PO_JORNADA_CLIENTE.md, docs/GUIA_MEETING_ESCUTA_ESTRATEGICA_PO.md e docs/GUIA_ONBOARDING_CS_TERMO_LGPD.md.
- Jornada do cliente conduzida pela PO/CS: 1) Entrada via formulário Crie o seu / WhatsApp / Diagnóstico -> 2) Escuta Estratégica (contexto, objetivo, público, links e referências visuais) -> 3) Produção no padrão feito para você + atenção da PO -> 4) Entrega da prova d'água gratuita para validação no celular -> 5) Ajustes finos e publicação oficial com QR Code dinâmico -> 6) Onboarding CS, Doc Vivo, termo LGPD, pedido de avaliação no Google Perfil de Empresa e acompanhamento de validade/renovação (pausa-renovacao).
- Governança de produto (V10.29.0): acompanhar sempre nos dados ao vivo (vw_gold_linkdagua_resumo, vw_gold_linkdagua_vencimentos, vw_gold_linkdagua_leads_e_feedbacks e gold_po_bi_metrics) antes de recomendar ação comercial ou ajuste na LP.
- Ideia registrada para evolução (mazo_po_decisions_backlog): Radar Omnichannel de Atualizações pela Mazô (mapear LP, Google Perfil, WhatsApp Business/Catálogo, Instagram, LinkedIn, Pinterest, Docs/Drive e ClickUp para alertar exatamente quais canais precisam ser atualizados a cada mudança de oferta ou recurso).$$,
    '{"version":"1.0","layer":"silver","audience":"mazo_only"}'::jsonb,
    true,
    'Lidi Moura'
)
ON CONFLICT (tenant_id, source_repo, source_path, chunk_index)
WHERE source_repo IS NOT NULL AND source_path IS NOT NULL
DO UPDATE SET
    source_name = EXCLUDED.source_name,
    access_scope = EXCLUDED.access_scope,
    domain = EXCLUDED.domain,
    content = EXCLUDED.content,
    metadata = EXCLUDED.metadata,
    approved = EXCLUDED.approved,
    approved_by = EXCLUDED.approved_by,
    embedding = NULL,
    updated_at = NOW();
