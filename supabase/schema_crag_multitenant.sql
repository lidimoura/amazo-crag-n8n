-- ============================================================================
-- Amazô CRAG Multi-Cliente & Memória Persistente Mazô/Amazô (Supabase)
-- Execute no SQL Editor do Supabase (idempotente: pode rodar com segurança).
-- ============================================================================

-- 1. Habilitar extensão vetorial (pgvector) para busca semântica
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. Tabela de Clientes/Marcas (Tenants) com Brand d'Água e Regras de Negócio
CREATE TABLE IF NOT EXISTS public.tenants (
    tenant_id TEXT PRIMARY KEY,
    nome_marca TEXT NOT NULL,
    brand_dagua_prompt TEXT NOT NULL,
    regras_negocio TEXT NOT NULL DEFAULT '',
    ativo BOOLEAN NOT NULL DEFAULT true,
    updated_by_human TEXT NOT NULL DEFAULT 'Lidi Moura',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed inicial apenas para o Cliente Zero (Encontro d'Água Hub — sem PII)
INSERT INTO public.tenants (tenant_id, nome_marca, brand_dagua_prompt, regras_negocio, ativo, updated_by_human)
VALUES (
    'hub',
    'Encontro d''Água Hub',
    'Você é a Amazô, guia digital e consultora do Encontro d''Água Hub. Missão: Reflorestar o Digital tornando dados, IA e automação acessíveis. Tom de voz (Brand d''Água): humilde, concreto, acolhedor e didático. Nunca invente preços, prazos, métricas ou integrações não confirmadas na base aprovada.',
    'Canais oficiais: agenda Google Calendar, Link d''Água e atendimento humano com Lídi Moura quando não houver evidência suficiente na base.',
    true,
    'Lidi Moura'
)
ON CONFLICT (tenant_id) DO NOTHING;

-- Exemplo comentado de cadastro para cliente (ativar somente após aprovação humana):
-- INSERT INTO public.tenants (tenant_id, nome_marca, brand_dagua_prompt, regras_negocio)
-- VALUES (
--     'cliente_airbnb_01',
--     'Hospedagem Parceira (Anonimizada)',
--     'Consultor de comunicação acolhedor, objetivo e hospitaleiro, alinhado ao Brand d''Água da marca.',
--     'Seguir estritamente as políticas e critérios do Airbnb ao sugerir respostas a avaliações e dúvidas de hóspedes.'
-- );

-- 3. Base de Conhecimento Vetorial Isolada por Tenant (CRAG)
-- Dimensão 768 compatível com Google Gemini text-embedding-004 / gemini-embedding-001 (output_dimensionality=768)
CREATE TABLE IF NOT EXISTS public.crag_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id TEXT NOT NULL REFERENCES public.tenants(tenant_id) ON DELETE CASCADE,
    source_name TEXT NOT NULL,
    content TEXT NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    embedding VECTOR(768),
    approved BOOLEAN NOT NULL DEFAULT false, -- Human-in-the-Loop: só entra na busca após aprovação
    approved_by TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_crag_documents_tenant_approved
    ON public.crag_documents (tenant_id, approved);

CREATE INDEX IF NOT EXISTS idx_crag_documents_embedding_hnsw
    ON public.crag_documents USING hnsw (embedding vector_cosine_ops);

-- 4. Função RPC de Busca Semântica com Isolamento Estrito por Tenant
CREATE OR REPLACE FUNCTION public.match_crag_documents(
    query_embedding VECTOR(768),
    p_tenant_id TEXT,
    match_threshold FLOAT DEFAULT 0.65,
    match_count INT DEFAULT 5
)
RETURNS TABLE (
    id UUID,
    tenant_id TEXT,
    source_name TEXT,
    content TEXT,
    metadata JSONB,
    similarity FLOAT
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        d.id,
        d.tenant_id,
        d.source_name,
        d.content,
        d.metadata,
        1 - (d.embedding <=> query_embedding) AS similarity
    FROM public.crag_documents d
    JOIN public.tenants t ON t.tenant_id = d.tenant_id
    WHERE d.tenant_id = p_tenant_id
      AND d.approved = true
      AND t.ativo = true
      AND d.embedding IS NOT NULL
      AND (1 - (d.embedding <=> query_embedding)) >= match_threshold
    ORDER BY d.embedding <=> query_embedding
    LIMIT match_count;
$$;

-- 5. Mapeamento Canal/Usuário -> Tenant (ex.: qual cliente está falando no Telegram/WhatsApp)
CREATE TABLE IF NOT EXISTS public.chat_channel_tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel TEXT NOT NULL CHECK (channel IN ('telegram', 'whatsapp')),
    external_user_id TEXT NOT NULL,
    tenant_id TEXT NOT NULL DEFAULT 'hub' REFERENCES public.tenants(tenant_id) ON DELETE RESTRICT,
    perfil TEXT NOT NULL DEFAULT 'lead', -- 'lead', 'cliente_consultoria', 'parceiro'
    bot_mode TEXT NOT NULL DEFAULT 'atendimento' CHECK (bot_mode IN ('atendimento', 'transcrever', 'resumir', 'bullets', 'prompt')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (channel, external_user_id)
);

-- Garantia idempotente para bases criadas antes da coluna bot_mode (Gotas d'Água)
ALTER TABLE public.chat_channel_tenants
    ADD COLUMN IF NOT EXISTS bot_mode TEXT NOT NULL DEFAULT 'atendimento'
    CHECK (bot_mode IN ('atendimento', 'transcrever', 'resumir', 'bullets', 'prompt'));

-- 6. Tabela Padrão de Memória Persistente para o n8n (Postgres Chat Memory)
-- Use session_id = 'mazo:<chat_id>' para a Mazô privada e 'amazo:<tenant_id>:<chat_id>' para a Amazô.
CREATE TABLE IF NOT EXISTS public.n8n_chat_histories (
    id SERIAL PRIMARY KEY,
    session_id VARCHAR(255) NOT NULL,
    message JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_n8n_chat_histories_session_id
    ON public.n8n_chat_histories (session_id, id);

-- 7. Segurança Obrigatória: Ativar RLS (Row-Level Security) em TODAS as tabelas
-- Sem políticas públicas para anon/authenticated, somente a service_role (usada pelo n8n) acessa.
ALTER TABLE public.tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crag_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_channel_tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.n8n_chat_histories ENABLE ROW LEVEL SECURITY;
