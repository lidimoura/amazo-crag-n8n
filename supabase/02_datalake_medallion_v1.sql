-- ============================================================================
-- Encontro d'água hub — Data Lake Medalhão v1 (Etapa 1A)
-- Camada Prata (Governança, Linhagem, Cofre PO & Telemetria LGPD)
-- Camada Ouro (Views ao vivo, Busca Vetorial Blindada & Métricas BI/PO)
-- + Correção de segurança RLS em public.notifications
--
-- Projeto Supabase: bcdyxnauokxikrtmhnlm
-- Data: 23/12/2026
-- Idempotente: pode ser reexecutado com segurança.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1.1 Hardening de segurança: public.notifications (RLS + Policies)
-- ----------------------------------------------------------------------------
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "notifications_select_own_or_admin" ON public.notifications;
CREATE POLICY "notifications_select_own_or_admin"
    ON public.notifications
    FOR SELECT
    TO authenticated
    USING (user_id = auth.uid() OR public.get_is_super_admin());

DROP POLICY IF EXISTS "notifications_update_own_or_admin" ON public.notifications;
CREATE POLICY "notifications_update_own_or_admin"
    ON public.notifications
    FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid() OR public.get_is_super_admin())
    WITH CHECK (user_id = auth.uid() OR public.get_is_super_admin());

DROP POLICY IF EXISTS "notifications_admin_insert" ON public.notifications;
CREATE POLICY "notifications_admin_insert"
    ON public.notifications
    FOR INSERT
    TO authenticated
    WITH CHECK (public.get_is_super_admin());

DROP POLICY IF EXISTS "notifications_admin_delete" ON public.notifications;
CREATE POLICY "notifications_admin_delete"
    ON public.notifications
    FOR DELETE
    TO authenticated
    USING (public.get_is_super_admin());

-- ----------------------------------------------------------------------------
-- 1.2 Camada Prata: evolução de public.crag_documents (linhagem & escopo)
-- ----------------------------------------------------------------------------
ALTER TABLE public.crag_documents
    ADD COLUMN IF NOT EXISTS access_scope TEXT NOT NULL DEFAULT 'public_amazo',
    ADD COLUMN IF NOT EXISTS domain TEXT NOT NULL DEFAULT 'institucional',
    ADD COLUMN IF NOT EXISTS source_repo TEXT,
    ADD COLUMN IF NOT EXISTS source_path TEXT,
    ADD COLUMN IF NOT EXISTS chunk_index INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS content_hash TEXT,
    ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'crag_documents_access_scope_check'
          AND conrelid = 'public.crag_documents'::regclass
    ) THEN
        ALTER TABLE public.crag_documents
            ADD CONSTRAINT crag_documents_access_scope_check
            CHECK (access_scope IN ('public_amazo', 'private_mazo', 'client_tenant'));
    END IF;
END $$;

-- Índice único parcial para permitir UPSERT idempotente do pipeline n8n (sem conflitar com as 5 linhas legadas)
CREATE UNIQUE INDEX IF NOT EXISTS idx_crag_documents_lineage_unique
    ON public.crag_documents (tenant_id, source_repo, source_path, chunk_index)
    WHERE source_repo IS NOT NULL AND source_path IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_crag_documents_scope_approved
    ON public.crag_documents (tenant_id, access_scope, approved);

-- Backfill leve de domain nos registros existentes (mantendo access_scope = 'public_amazo' até Etapa 1B)
UPDATE public.crag_documents
SET domain = COALESCE(NULLIF(metadata->>'category', ''), domain)
WHERE metadata ? 'category'
  AND domain = 'institucional'
  AND COALESCE(NULLIF(metadata->>'category', ''), '') <> '';

-- ----------------------------------------------------------------------------
-- 1.3 Busca vetorial blindada (Secure by Default): public.match_crag_documents
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.match_crag_documents(vector, text, double precision, integer);

CREATE OR REPLACE FUNCTION public.match_crag_documents(
    query_embedding VECTOR(768),
    p_tenant_id TEXT,
    match_threshold DOUBLE PRECISION DEFAULT 0.65,
    match_count INTEGER DEFAULT 5,
    p_allowed_scopes TEXT[] DEFAULT ARRAY['public_amazo']
)
RETURNS TABLE (
    id UUID,
    tenant_id TEXT,
    source_name TEXT,
    access_scope TEXT,
    domain TEXT,
    source_repo TEXT,
    source_path TEXT,
    content TEXT,
    metadata JSONB,
    similarity DOUBLE PRECISION
)
LANGUAGE sql
STABLE
SET search_path = public
AS $$
    SELECT
        d.id,
        d.tenant_id,
        d.source_name,
        d.access_scope,
        d.domain,
        d.source_repo,
        d.source_path,
        d.content,
        d.metadata,
        1 - (d.embedding <=> query_embedding) AS similarity
    FROM public.crag_documents d
    JOIN public.tenants t ON t.tenant_id = d.tenant_id
    WHERE d.tenant_id = p_tenant_id
      AND d.approved = true
      AND t.ativo = true
      AND d.access_scope = ANY(p_allowed_scopes)
      AND d.embedding IS NOT NULL
      AND (1 - (d.embedding <=> query_embedding)) >= match_threshold
    ORDER BY d.embedding <=> query_embedding
    LIMIT match_count;
$$;

REVOKE ALL ON FUNCTION public.match_crag_documents(vector, text, double precision, integer, text[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.match_crag_documents(vector, text, double precision, integer, text[]) TO service_role;

-- ----------------------------------------------------------------------------
-- 1.4 Novas tabelas da Camada Prata (com RLS ativo desde o nascimento)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.mazo_po_decisions_backlog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entry_type TEXT NOT NULL DEFAULT 'ideia'
        CHECK (entry_type IN ('ideia', 'decisao_po', 'termo_glossario', 'aprendizado', 'backlog_produto')),
    command_origin TEXT NOT NULL DEFAULT 'manual'
        CHECK (command_origin IN ('/po', '/nexus', '/pitch', '/canais', '/dados', 'manual')),
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    tags TEXT[] NOT NULL DEFAULT '{}',
    priority_moscow TEXT
        CHECK (priority_moscow IN ('must', 'should', 'could', 'wont')),
    status TEXT NOT NULL DEFAULT 'captured'
        CHECK (status IN ('captured', 'reviewed', 'in_progress', 'done', 'archived')),
    reviewed_by_human BOOLEAN NOT NULL DEFAULT false,
    clickup_task_id TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.mazo_po_decisions_backlog ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mazo_po_decisions_super_admin_all" ON public.mazo_po_decisions_backlog;
CREATE POLICY "mazo_po_decisions_super_admin_all"
    ON public.mazo_po_decisions_backlog
    FOR ALL
    TO authenticated
    USING (public.get_is_super_admin())
    WITH CHECK (public.get_is_super_admin());

CREATE INDEX IF NOT EXISTS idx_mazo_po_backlog_type_status
    ON public.mazo_po_decisions_backlog (entry_type, status, created_at DESC);

CREATE TABLE IF NOT EXISTS public.amazo_sanitized_insights (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id TEXT NOT NULL DEFAULT 'hub' REFERENCES public.tenants(tenant_id),
    channel TEXT NOT NULL DEFAULT 'lp_chat'
        CHECK (channel IN ('lp_chat', 'gallery_chat', 'telegram_public', 'showcase_gotas', 'whatsapp_public')),
    page TEXT,
    lang TEXT NOT NULL DEFAULT 'pt'
        CHECK (lang IN ('pt', 'en', 'es')),
    topic_category TEXT NOT NULL DEFAULT 'geral',
    intent_type TEXT NOT NULL DEFAULT 'duvida_produto'
        CHECK (intent_type IN (
            'duvida_produto',
            'duvida_preco',
            'suporte_cs',
            'parceria',
            'impacto_social',
            'recrutador_portfolio',
            'investidor',
            'fora_escopo'
        )),
    sanitized_summary TEXT NOT NULL,
    answered_from_crag BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.amazo_sanitized_insights ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "amazo_insights_super_admin_all" ON public.amazo_sanitized_insights;
CREATE POLICY "amazo_insights_super_admin_all"
    ON public.amazo_sanitized_insights
    FOR ALL
    TO authenticated
    USING (public.get_is_super_admin())
    WITH CHECK (public.get_is_super_admin());

CREATE INDEX IF NOT EXISTS idx_amazo_insights_created_intent
    ON public.amazo_sanitized_insights (tenant_id, intent_type, created_at DESC);

-- ----------------------------------------------------------------------------
-- 1.5 Camada Ouro: 6 Views SQL (security_invoker = true + restritas a service_role)
-- ----------------------------------------------------------------------------

-- View Ouro 1: Conhecimento estritamente público da Amazô
CREATE OR REPLACE VIEW public.gold_amazo_public_knowledge
WITH (security_invoker = true) AS
SELECT
    d.id,
    d.tenant_id,
    t.nome_marca,
    d.source_name,
    d.domain,
    d.source_repo,
    d.source_path,
    d.chunk_index,
    d.content,
    d.metadata,
    d.updated_at
FROM public.crag_documents d
JOIN public.tenants t ON t.tenant_id = d.tenant_id
WHERE d.access_scope = 'public_amazo'
  AND d.approved = true
  AND t.ativo = true;

-- View Ouro 2: Conhecimento unificado da Mazô (privado + público do hub)
CREATE OR REPLACE VIEW public.gold_mazo_private_knowledge
WITH (security_invoker = true) AS
SELECT
    d.id,
    d.tenant_id,
    t.nome_marca,
    d.access_scope,
    d.source_name,
    d.domain,
    d.source_repo,
    d.source_path,
    d.chunk_index,
    d.content,
    d.metadata,
    d.updated_at
FROM public.crag_documents d
JOIN public.tenants t ON t.tenant_id = d.tenant_id
WHERE d.tenant_id = 'hub'
  AND d.access_scope IN ('private_mazo', 'public_amazo')
  AND d.approved = true
  AND t.ativo = true;

-- View Ouro 3: Snapshot operacional ao vivo do link d'água (tempo real)
CREATE OR REPLACE VIEW public.vw_gold_linkdagua_resumo
WITH (security_invoker = true) AS
SELECT
    (SELECT COUNT(*) FROM public.profiles) AS total_profiles,
    (SELECT COUNT(*) FROM public.profiles WHERE status = 'active' AND archived_at IS NULL) AS profiles_ativos,
    (SELECT COUNT(*) FROM public.profiles WHERE COALESCE(is_demo, false) = true) AS profiles_demo,
    (SELECT COUNT(*) FROM public.qr_links) AS total_cartoes,
    (SELECT COUNT(*) FROM public.qr_links WHERE COALESCE(is_public, false) = true) AS cartoes_publicos,
    (SELECT COALESCE(SUM(total_scans), 0) FROM public.qr_links) AS total_scans,
    (SELECT COUNT(*) FROM public.qr_links WHERE expires_at IS NOT NULL AND expires_at >= NOW() AND expires_at <= NOW() + INTERVAL '30 days') AS vencendo_30_dias,
    (SELECT COUNT(*) FROM public.qr_links WHERE expires_at IS NOT NULL AND expires_at >= NOW() AND expires_at <= NOW() + INTERVAL '7 days') AS vencendo_7_dias,
    (SELECT COUNT(*) FROM public.qr_links WHERE expires_at IS NOT NULL AND expires_at < NOW()) AS cartoes_vencidos,
    (SELECT COUNT(*) FROM public.contacts WHERE COALESCE(is_demo_data, false) = false) AS total_leads_reais,
    (SELECT COUNT(*) FROM public.contacts WHERE COALESCE(is_demo_data, false) = false AND created_at >= NOW() - INTERVAL '7 days') AS leads_ultimos_7_dias,
    (SELECT COUNT(*) FROM public.contacts WHERE COALESCE(is_demo_data, false) = false AND created_at >= NOW() - INTERVAL '30 days') AS leads_ultimos_30_dias,
    (SELECT COUNT(*) FROM public.testimonials WHERE status = 'pending') AS avaliacoes_pendentes,
    (SELECT COUNT(*) FROM public.testimonials WHERE status IN ('approved', 'featured')) AS avaliacoes_publicadas,
    (SELECT COUNT(*) FROM public.crm_feedbacks) AS total_feedbacks,
    (SELECT COUNT(*) FROM public.crm_feedbacks WHERE created_at >= NOW() - INTERVAL '30 days') AS feedbacks_ultimos_30_dias,
    (SELECT value FROM public.app_settings WHERE key = 'lp_offer_config' LIMIT 1) AS oferta_ativa_json,
    (SELECT updated_at FROM public.app_settings WHERE key = 'lp_offer_config' LIMIT 1) AS oferta_atualizada_em,
    NOW() AS snapshot_at;

-- View Ouro 4: Cartões com vencimento próximo (ou já vencidos), sem e-mail PII
CREATE OR REPLACE VIEW public.vw_gold_linkdagua_vencimentos
WITH (security_invoker = true) AS
SELECT
    q.id,
    q.name,
    q.short_code,
    q.plan_type,
    COALESCE(q.is_public, false) AS is_public,
    COALESCE(q.total_scans, 0) AS total_scans,
    q.expires_at,
    q.validity_months,
    CEIL(EXTRACT(EPOCH FROM (q.expires_at - NOW())) / 86400.0)::INTEGER AS dias_restantes
FROM public.qr_links q
WHERE q.expires_at IS NOT NULL
  AND q.expires_at <= NOW() + INTERVAL '30 days'
ORDER BY q.expires_at ASC;

-- View Ouro 5: Feed unificado de leads reais, feedbacks e avaliações recentes
CREATE OR REPLACE VIEW public.vw_gold_linkdagua_leads_e_feedbacks
WITH (security_invoker = true) AS
(
    SELECT
        'lead'::TEXT AS tipo,
        COALESCE(NULLIF(c.name, ''), 'Lead sem nome') AS nome,
        COALESCE(NULLIF(c.source, ''), 'nao_informado') AS origem,
        COALESCE(NULLIF(c.status, ''), 'novo') AS status,
        COALESCE(c.stage, '') AS resumo,
        COALESCE(c.tags, ARRAY[]::TEXT[]) AS tags,
        c.created_at
    FROM public.contacts c
    WHERE COALESCE(c.is_demo_data, false) = false
    ORDER BY c.created_at DESC
    LIMIT 20
)
UNION ALL
(
    SELECT
        'feedback'::TEXT AS tipo,
        COALESCE(NULLIF(f.category, ''), 'feedback') AS nome,
        COALESCE(NULLIF(f.source, ''), 'app') AS origem,
        'recebido'::TEXT AS status,
        LEFT(COALESCE(f.message, ''), 240) AS resumo,
        ARRAY[COALESCE(NULLIF(f.category, ''), 'geral')]::TEXT[] AS tags,
        f.created_at
    FROM public.crm_feedbacks f
    ORDER BY f.created_at DESC
    LIMIT 15
)
UNION ALL
(
    SELECT
        'avaliacao'::TEXT AS tipo,
        COALESCE(NULLIF(t.reviewer_name, ''), 'Avaliador') AS nome,
        COALESCE(NULLIF(t.reviewer_niche, ''), 'link_dagua') AS origem,
        COALESCE(NULLIF(t.status, ''), 'pending') AS status,
        LEFT(COALESCE(t.review_text, ''), 240) AS resumo,
        ARRAY['nota_' || COALESCE(t.rating::TEXT, '0')]::TEXT[] AS tags,
        t.created_at
    FROM public.testimonials t
    ORDER BY t.created_at DESC
    LIMIT 15
)
ORDER BY created_at DESC;

-- View Ouro 6: Métricas consolidadas de PO / BI (pronta para /dados da Mazô e Power BI)
CREATE OR REPLACE VIEW public.gold_po_bi_metrics
WITH (security_invoker = true) AS
WITH funnel_by_event AS (
    SELECT COALESCE(jsonb_object_agg(event_name, cnt), '{}'::JSONB) AS breakdown
    FROM (
        SELECT COALESCE(NULLIF(event_name, ''), 'desconhecido') AS event_name, COUNT(*) AS cnt
        FROM public.lp_funnel_events
        WHERE created_at >= NOW() - INTERVAL '30 days'
        GROUP BY 1
    ) s
),
funnel_by_batch AS (
    SELECT COALESCE(jsonb_object_agg(batch, cnt), '{}'::JSONB) AS breakdown
    FROM (
        SELECT COALESCE(NULLIF(batch, ''), 'sem_lote') AS batch, COUNT(*) AS cnt
        FROM public.lp_funnel_events
        WHERE created_at >= NOW() - INTERVAL '30 days'
        GROUP BY 1
    ) s
),
insights_by_topic AS (
    SELECT COALESCE(jsonb_object_agg(topic_category, cnt), '{}'::JSONB) AS breakdown
    FROM (
        SELECT COALESCE(NULLIF(topic_category, ''), 'geral') AS topic_category, COUNT(*) AS cnt
        FROM public.amazo_sanitized_insights
        WHERE created_at >= NOW() - INTERVAL '30 days'
        GROUP BY 1
    ) s
),
insights_by_intent AS (
    SELECT COALESCE(jsonb_object_agg(intent_type, cnt), '{}'::JSONB) AS breakdown
    FROM (
        SELECT COALESCE(NULLIF(intent_type, ''), 'duvida_produto') AS intent_type, COUNT(*) AS cnt
        FROM public.amazo_sanitized_insights
        WHERE created_at >= NOW() - INTERVAL '30 days'
        GROUP BY 1
    ) s
),
docs_by_scope AS (
    SELECT COALESCE(jsonb_object_agg(access_scope, cnt), '{}'::JSONB) AS breakdown
    FROM (
        SELECT access_scope, COUNT(*) AS cnt
        FROM public.crag_documents
        GROUP BY 1
    ) s
)
SELECT
    (SELECT COUNT(*) FROM public.lp_funnel_events WHERE created_at >= NOW() - INTERVAL '7 days') AS funnel_events_7d,
    (SELECT COUNT(*) FROM public.lp_funnel_events WHERE created_at >= NOW() - INTERVAL '30 days') AS funnel_events_30d,
    (SELECT breakdown FROM funnel_by_event) AS funnel_por_evento_30d,
    (SELECT breakdown FROM funnel_by_batch) AS funnel_por_lote_30d,
    (SELECT COUNT(*) FROM public.amazo_sanitized_insights WHERE created_at >= NOW() - INTERVAL '7 days') AS duvidas_amazo_7d,
    (SELECT COUNT(*) FROM public.amazo_sanitized_insights WHERE created_at >= NOW() - INTERVAL '30 days') AS duvidas_amazo_30d,
    (SELECT COALESCE(ROUND(100.0 * COUNT(*) FILTER (WHERE answered_from_crag = true) / NULLIF(COUNT(*), 0), 1), 0.0)
     FROM public.amazo_sanitized_insights
     WHERE created_at >= NOW() - INTERVAL '30 days') AS pct_respondido_crag_30d,
    (SELECT breakdown FROM insights_by_topic) AS duvidas_por_tema_30d,
    (SELECT breakdown FROM insights_by_intent) AS duvidas_por_intencao_30d,
    (SELECT COUNT(*) FROM public.mazo_po_decisions_backlog) AS backlog_po_total,
    (SELECT COUNT(*) FROM public.mazo_po_decisions_backlog WHERE reviewed_by_human = false AND status <> 'archived') AS backlog_po_pendente_revisao,
    (SELECT COUNT(*) FROM public.crag_documents) AS crag_docs_total,
    (SELECT COUNT(*) FROM public.crag_documents WHERE approved = true) AS crag_docs_aprovados,
    (SELECT COUNT(*) FROM public.crag_documents WHERE embedding IS NOT NULL) AS crag_docs_vetorizados,
    (SELECT breakdown FROM docs_by_scope) AS crag_docs_por_escopo,
    NOW() AS calculated_at;

-- Revogar leitura direta pública em todas as 6 Views Ouro (acesso exclusivo service_role / n8n)
REVOKE ALL ON TABLE public.gold_amazo_public_knowledge FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.gold_mazo_private_knowledge FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.vw_gold_linkdagua_resumo FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.vw_gold_linkdagua_vencimentos FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.vw_gold_linkdagua_leads_e_feedbacks FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.gold_po_bi_metrics FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.gold_amazo_public_knowledge TO service_role;
GRANT SELECT ON TABLE public.gold_mazo_private_knowledge TO service_role;
GRANT SELECT ON TABLE public.vw_gold_linkdagua_resumo TO service_role;
GRANT SELECT ON TABLE public.vw_gold_linkdagua_vencimentos TO service_role;
GRANT SELECT ON TABLE public.vw_gold_linkdagua_leads_e_feedbacks TO service_role;
GRANT SELECT ON TABLE public.gold_po_bi_metrics TO service_role;
