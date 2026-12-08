# DEVLOG — amazo-crag-n8n

## [2026-12-08] — FUNDAÇÃO DA ARQUITETURA AMAZÔ CRAG + MEMÓRIA SUPABASE
- **Contexto:** Criação do repositório dedicado para a **Amazô Pública Multi-Cliente** no n8n Self-Hosted (OCI), mantendo separação estrita da **Mazô** (`@MazoHub_bot`, privada da CEO Lídi Moura) e evitando dependência de plataformas pagas antes da recorrência de clientes.
- **Entregáveis locais criados (aguardando revisão/commit):**
  - `docs/AI_CANVAS_AMAZO_CRAG.md` (AS-IS / TO-BE + Brand d'Água + Método STAR);
  - `docs/GUIA_CREDENCIAIS_GRATUITAS.md` (guia passo a passo de OpenRouter, Telegram Amazô, WhatsApp Cloud API e Postgres Supabase);
  - `supabase/schema_crag_multitenant.sql` (schema `pgvector` multi-tenant com `approved = true` e RLS nas 4 tabelas, validado com zero conflito contra `link-dagua`);
  - 3 workflows JSON portáteis (`01_subworkflow_roteador_llm_free.json`, `02_subworkflow_transcricao_audio.json`, `03_amazo_crag_atendimento_v1.json`).
- **Infraestrutura validada no n8n OCI:**
  - SQL executado com sucesso no Supabase;
  - 12 credenciais cadastradas com segurança no n8n (`Postgres account`, `Supabase account`, 3x `Gemini`, 3x `Groq`, 2x `OpenRouter`, `@MazoHub_bot` e `@Amazoagent_bot`);
  - Fluxo privado `[Hub OS] Mazô - telegram` atualizado para `v1.1` usando `Postgres Chat Memory` na tabela `n8n_chat_histories`.
