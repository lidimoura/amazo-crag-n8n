# DEVLOG — amazo-crag-n8n

## [2026-12-09] — AMAZÔ PÚBLICA G3 (`v1.1` → `v1.2` GOTAS D'ÁGUA) + SEPARAÇÃO ESTRITA MAZÔ vs. AMAZÔ 🌊🎙️

- **Separação Arquitetural Estrita & Linhagem (3 Gerações):**
  - **Mazô Privada (`@MazoHub_bot`, `[Hub OS] Mazô - telegram` `v1.2`):** assistente privada de uso exclusivo da CEO Lídi Moura.
  - **Amazô Pública G3 (`@Amazoagent_bot`, `GcshtxJYIVBxhsh5` `v1.2`):** guia digital pública oficial do Encontro d'Água Hub no n8n OCI + Supabase CRAG Multi-Cliente. Evolução da linha histórica **G1** (`amazo.ia-showcase`, Typebot) → **G2** (`amazo-guia-g10` / `amazo-g10-showcase`, Challenge ONE G10 em Streamlit) → **G3** (atual no n8n OCI com stack gratuita e Gotas d'Água).
- **Upgrade `v1.1` (Correção de Áudio Telegram & Política de Desconto Social):**
  - Adicionado nó `Normalizar Extensao Audio` (`prepareBinaryData`) convertendo `.oga` → `.ogg` (`audio/ogg`, preservando `pairedItem`) antes do Groq Whisper (`whisper-large-v3-turbo`), validado ao vivo em áudio real pelo celular (Execução `#26`).
  - Ajustados `Juiz CRAG (Subworkflow Router)` e `Redigir Resposta Brand dAgua` para explicar com acolhimento os descontos sociais avaliados caso a caso pela Lídi Moura, **sem abrir o percentual de 60% logo no início** e direcionando para os canais oficiais.
- **Upgrade `v1.2` ("Gotas d'Água" Gratuitas + Blindagem de Áudio Ruim):**
  - **Schema (`supabase/schema_crag_multitenant.sql`):** adicionada coluna `bot_mode` (`atendimento`, `transcrever`, `resumir`, `bullets`, `prompt`) em `public.chat_channel_tenants`.
  - **Comandos Telegram sem custo de LLM:** `/start` (com suporte a origem `?start=linkdagua` e `?start=showcase`), `/transcrever`, `/resumir`, `/bullets`, `/prompt` (Prompt Lab: transforma intenções/demandas em prompts prontos para copiar em outras IAs, com explicação do framework sob demanda ao incluir `"me explique"`), `/atendimento` e `/showcase`.
  - **Blindagem contra áudio mudo/falhado:** Groq Whisper configurado com `response_format = verbose_json` + `temperature = 0` + nó `Audio Com Falha?` para pedir reenvio educado em áudios com ruído forte/silêncio em vez de responder sobre alucinações curtas.
  - **Segurança no envio:** `Enviar Resposta Amazo` limita mensagens a 3950 caracteres antes do escape HTML.

## [2026-12-09] — SEED CRAG DO CLIENTE ZERO ('hub') & PUBLICAÇÃO DA AMAZÔ PÚBLICA NO N8N OCI
- **Base de Conhecimento Inicial (`supabase/seed_hub_crag_documents.sql`):**
  - Criado script SQL idempotente e sanitizado (zero dados pessoais sensíveis) inserindo os 5 documentos públicos oficiais do Encontro d'Água Hub (`01-perfil-lidi-moura.md`, `02-encontro-dagua-hub.md`, `03-catalogo-produtos-servicos.md`, `04-canais-e-roteamento.md`, `05-faq-publico-hub.md`) com `approved = true` (`Human-in-the-Loop`) e atualizando as regras oficiais do `tenant_id = 'hub'`.
- **Publicação ao vivo no n8n OCI:**
  - Publicado `[Hub OS] Roteador LLM Gratuito (Gemini -> Groq -> OpenRouter)` (`CjfbSxKwSU5NdJc4`, `v1.0`).
  - Publicado `[Hub OS] Amazô Pública — CRAG Multi-Cliente (@Amazoagent_bot)` (`GcshtxJYIVBxhsh5`, `v1.0`) para início dos testes no Telegram (texto, áudio via Groq Whisper e recusa segura CRAG).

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
