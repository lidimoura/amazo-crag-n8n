# DEVLOG — amazo-crag-n8n

## [2026-12-26] — Hotfix Mazô `v1.3`: Memória Limpa Anti-400 (Gemini 3), Fallback Groq `llama-3.3-70b-versatile` & Guardrails de QA (`pnlkFsWccLd6RpqV`)

- **Incidente diagnosticado nas execuções `#136` (`25/12 18:24`, `/canais`) e `#137` (`25/12 21:51`, `?`):**
  1. `Postgres Chat Memory` (`contextWindowLength: 10`) gravava `AIMessage(tool_calls)` e `ToolMessage` SQL brutos (`19.109` tokens) em `public.n8n_chat_histories` (`mazo:<OWNER_CHAT_ID>`). Quando a janela deslizante cortou o `HumanMessage` inicial, uma chamada de ferramenta órfã ficou no topo do histórico e fez o `Google Gemini Chat Model` (`models/gemini-3-flash-preview`) retornar `[400 Bad Request] Please ensure that function call turn comes immediately after a user turn or after a function response turn`.
  2. `Groq Chat Model` (fallback) estava sem `model` explícito e usava o padrão descontinuado `llama3-8b-8192` (`8k` tokens < `19.109` tokens), derrubando também a rota reserva.
- **Correção publicada (`liveVersionId = a68e7421-d42d-463a-be5a-d8bd06c206c6`):**
  - Removido `Postgres Chat Memory` e substituído por **`Carregar Historico Limpo Mazo`** (lê até `12` turnos `human`/`ai` sem `tool_calls`, compatível com `message.content` e `message.data.content`) + **`Salvar Historico Limpo Mazo`** (limpa órfãos da sessão `mazo:` e grava apenas texto limpo após o envio no Telegram, `Y = 144 > -64`, `onError: continueRegularOutput`, `retryOnFail 3x/2s`).
  - `Google Gemini Chat Model` fixado em `models/gemini-3-flash-preview` (`temperature: 0.3`) e `Groq Chat Model` atualizado para `llama-3.3-70b-versatile` (`temperature: 0.3`).
  - `retryOnFail: true` (`3x/2s`) estendido para as 3 ferramentas operacionais (`Listar Clientes Ativos Link dAgua`, `Listar Cartoes Digitais Ativos`, `Listar Leads Recentes Link dAgua`).
  - **Guardrails dos achados de QA (`/dados` e `/nexus`):** adicionado filtro determinístico anti-radical `clar-` em `Send a text message` e `Salvar Historico Limpo Mazo`, além de regra explícita no `systemMessage` proibindo afirmar gravação em `mazo_po_decisions_backlog` ou ClickUp enquanto ferramentas de escrita não estiverem conectadas (Onda 3).
- **Validação concluída (`PASS`):** execução `#143` (`/canais prorrogação do lote R$ 97`) aprovada ao vivo no `@MazoHub_bot` com memória limpa preservada e zero radical `clar-`.

## [2026-12-24] — Etapa 1C: Mazô PO & Gerente do `link d'água` Conectada à Camada Ouro (`pnlkFsWccLd6RpqV`)

- **Workflow atualizado e publicado:** `[Hub OS] Mazô - telegram` (`pnlkFsWccLd6RpqV`, `liveVersionId = 14c6fb13-a930-4d25-aadf-c66311d41069`).
- **Novo papel e modos integrados no `AI Agent`:**
  - Braço direito privado da CEO/PO Lídi Moura (`chat_id = <OWNER_CHAT_ID>`), Mentora PO/PM, cérebro `hub-os-guIA` e gerente do `link d'água` na `SSOT V10.29.0` (descartando tabela legada `R$ 80/197` e LP legada `hub.encontrodagua.com`, com vocabulário antirracista sem radical `clar-` e grafia oficial).
  - Modos ativos: `/po`, `/pitch`, `/canais`, `/nexus`, `/dados`.
- **3 novas ferramentas (*Tools* `postgresTool`) lendo ao vivo a Camada Ouro:**
  - `Consultar Data Lake Hub` (`public.gold_mazo_private_knowledge`: `private_mazo` + `public_amazo` aprovados).
  - `Consultar Resumo e BI Link dAgua` (`public.vw_gold_linkdagua_resumo` + `public.gold_po_bi_metrics` em tempo real).
  - `Consultar Cofre PO e Ideias` (`public.mazo_po_decisions_backlog`).
  - Mantidas as 3 ferramentas operacionais anteriores (`Listar Clientes Ativos Link dAgua`, `Listar Cartoes Digitais Ativos`, `Listar Leads Recentes Link dAgua`) + ativado `retryOnFail` (`3x / 2000ms`) em `Send a text message`.

## [2026-12-24] — Etapa 1B: Blindagem Amazô LP, Seed Silver (`V10.29.0` + `private_mazo`) & Vetorizador Prata (`Gemini 768d`)

- **Cofre PO (`public.mazo_po_decisions_backlog`):** registrada 1ª ideia futura (*Radar Omnichannel de Atualizações pela Mazô*, ID `37966582-cc46-4c2a-a87b-5eacf52f9d20`).
- **Blindagem da Amazô LP/Galeria (`OY4KiFMcYJRGzxo4`):** nó `Buscar Contexto CRAG e Oferta` atualizado e publicado (`liveVersionId = 0a0de1de-c0f5-4a16-875b-091e13401b69`) para ler exclusivamente `public.gold_amazo_public_knowledge` com `retryOnFail` (`3x / 2000ms`), antes da carga de qualquer documento privado.
- **Seed da Camada Prata (`supabase/03_seed_datalake_silver_v1.sql`):**
  - Backfill de linhagem (`source_repo` / `source_path`) nas 6 linhas públicas existentes.
  - Upsert idempotente de 5 documentos canônicos: `07-contexto-amazo-linkdagua-v10-29.md` (`public_amazo`) + 4 documentos `private_mazo` (`mazo-01-diretrizes-mestras-v2.md`, `mazo-02-glossario-po-pm-e-esteira.md`, `mazo-03-framework-dagua-pitch-cnv.md`, `mazo-04-playbook-po-e-escuta.md`).
- **Novo Workflow ELT (`[Hub OS] Data Lake — Vetorizador Prata (Gemini 768d)` · `3scTmzilPRdT7jba`):**
  - 5 nós (`Executar Manualmente` + `Agendamento 6h (Manaus)` → `Buscar Docs Pendentes` → `Gerar Embedding Gemini 768d` → `Gravar Vetor e Hash na Prata`), `timezone = America/Manaus`, tags `hub-os`, `datalake`, `elt`.
  - Publicado (`liveVersionId = d7873999-ae1f-453b-8af5-082825337332`) e executado ao vivo com `status: "success"` em `4,4s` (Execução `#118`, processando os 11 documentos aprovados).
- **Verificação final pendente:** execução da bateria SQL de auditoria e prova matemática de 0% vazamento (`private_mazo` vs `public_amazo`) no SQL Editor do Supabase pela CEO.

## [2026-12-24] — Amazô Telegram v1.4: Memória Persistente (12 msgs), Conversa Fluida, Oferta ao Vivo & Blindagem de Escopo

- **Workflow atualizado e publicado:** `[Hub OS] Amazô Pública — CRAG Multi-Cliente (@Amazoagent_bot)` (`GcshtxJYIVBxhsh5`, `liveVersionId = 1ab030f6-3448-4100-a12d-9b33025736fb`).
- **Memória persistente isolada por pessoa (`public.n8n_chat_histories`):**
  - `Carregar Brand e Docs CRAG` agora carrega as últimas **12 mensagens (6 trocas completas)** da sessão `amazo_tg:<chat_id>` (separada da Mazô `mazo:<chat_id>` e isolada entre clientes).
  - Novo nó `Salvar Historico Amazo` (`n8n-nodes-base.postgres`, `onError: continueRegularOutput`, `position: [2912, 416]`) conectado às 3 saídas de atendimento (`Redigir Resposta Brand dAgua`, `Pedir Esclarecimento`, `Recusa Segura CRAG`) executando **após** o envio no Telegram (`position: [2912, 192]`).
- **Conversa fluida e natural (anti-repetição):**
  - `Juiz CRAG (Subworkflow Router)` passa a receber `historico_recente` e `offer_json` para não cortar continuações naturais (`"sim"`, `"e o completo?"`, `"obrigado"`).
  - `Redigir Resposta Brand dAgua` proíbe repetir apresentação fixa quando há histórico ou pergunta direta, mantendo CNV (máx. 1 pergunta aberta por resposta) e tom acolhedor.
- **Oferta ao vivo & blindagem de escopo:**
  - `Carregar Brand e Docs CRAG` aplica filtro estrito `access_scope = 'public_amazo'` (para `hub`) ou `'client_tenant'` (para clientes isolados), e carrega `app_settings.lp_offer_config` em tempo real (0s).
- **Vocabulário inclusivo / antirracista:** removidos termos residuais com radical `clar-` em `Montar Resposta Comando` e `Executar Gota LLM (Subworkflow Router)`.
- **Observação de validação:** `validate_workflow` apontou apenas aviso pré-existente (`TOP_LEVEL_ITEMS_OVER_CEILING` — 24 nós sem agrupamento visual no canvas); nenhuma falha de execução ou conexão.
- **Hotfix `v1.4.1` (Resiliência `ECONNRESET` — `liveVersionId = f5648319-afff-4b13-92b7-d6de24e0efdf`):**
  - Execução `#111` confirmou que memória (`historico_recente`), `Juiz CRAG`, oferta ao vivo (`lp_offer_config`) e redação fluida funcionaram 100% (zero apresentação repetitiva e preços `V10.28.1` corretos), mas `Enviar Resposta Amazo` sofreu queda transitória `read ECONNRESET` na API do Telegram por falta de retentativa.
  - Ativado `retryOnFail: true` em `Enviar Resposta Amazo` (`4x / 2000ms`), `Baixar Audio Telegram` (`3x / 3000ms`), `Transcrever Audio (Groq Whisper)` (`3x / 3000ms`), `Carregar Brand e Docs CRAG` (`3x / 2000ms`) e `Salvar Historico Amazo` (`3x / 2000ms` mantendo `continueRegularOutput`).

## [2026-12-23] — Etapa 1A: Fundação do Data Lake Medalhão (Camada Prata + Ouro + RLS) no Supabase

- **Arquivo versionado:** `supabase/02_datalake_medallion_v1.sql` aplicado em produção (`bcdyxnauokxikrtmhnlm`) via migration `datalake_medallion_v1_silver_gold_and_rls`.
- **Segurança (`RLS`):**
  - Habilitado **RLS** (*Row-Level Security*) + 4 policies (`SELECT`/`UPDATE` próprio usuário ou Super Admin; `INSERT`/`DELETE` Super Admin) em `public.notifications`.
  - Criadas tabelas `public.mazo_po_decisions_backlog` (Cofre de Ideias, Decisões de PO e Aprendizados da Mazô) e `public.amazo_sanitized_insights` (telemetria sanitizada sem PII/LGPD) com **RLS ativo desde o nascimento** (Super Admin / `service_role`).
- **Camada Prata (`public.crag_documents`):**
  - Adicionadas colunas `access_scope` (`CHECK`: `'public_amazo'`, `'private_mazo'`, `'client_tenant'`, padrão `'public_amazo'`), `domain`, `source_repo`, `source_path`, `chunk_index`, `content_hash` e `updated_at`.
  - Criado índice único parcial (`idx_crag_documents_lineage_unique`) para *UPSERT* idempotente no pipeline ELT do n8n sem conflitar com as 6 linhas existentes (todas `public_amazo`, `approved = true`, `embedding = NULL` até Etapa 1B).
  - Atualizada `public.match_crag_documents` removendo a assinatura antiga de 4 parâmetros e aplicando `p_allowed_scopes text[] DEFAULT ARRAY['public_amazo']` (*Secure by Default*) + `SET search_path = public`, com execução restrita a `service_role`.
- **Camada Ouro (6 Views SQL com `security_invoker = true`, restritas a `service_role`):**
  - `public.gold_amazo_public_knowledge` (estritamente `public_amazo` + `approved = true` + tenant ativo).
  - `public.gold_mazo_private_knowledge` (`private_mazo` + `public_amazo` do tenant `hub`).
  - `public.vw_gold_linkdagua_resumo` (snapshot ao vivo: `6` profiles / `4` ativos / `1` demo, `47` cartões / `7` públicos / `1.999` scans, `36` leads reais, `1` avaliação publicada, `1` feedback, `lp_offer_config`).
  - `public.vw_gold_linkdagua_vencimentos` (cartões vencendo em até 30 dias ou vencidos, sem `client_email` PII).
  - `public.vw_gold_linkdagua_leads_e_feedbacks` (feed unificado: leads reais + feedbacks + avaliações).
  - `public.gold_po_bi_metrics` (funil `lp_funnel_events`, dúvidas sanitizadas `amazo_sanitized_insights`, backlog PO e saúde dos documentos CRAG).
- **Próximos passos (Onda 1):**
  - **Etapa 1B:** blindar `OY4KiFMcYJRGzxo4` e `@Amazoagent_bot` para ler exclusivamente `gold_amazo_public_knowledge` (e verificar `lp_offer_config` dinâmico) antes de carregar qualquer documento `private_mazo`; criar pipeline ELT automático no n8n (GitHub Webhook → Embeddings Gemini → Supabase Prata) com fontes `V10.28.1` + `private_mazo`.
  - **Etapa 1C:** evoluir Mazô (`pnlkFsWccLd6RpqV`) com modos `/po`, `/pitch`, `/canais`, `/nexus` e `/dados` lendo `gold_mazo_private_knowledge`, Views ao vivo e `gold_po_bi_metrics`.
  - **Etapa 1D:** `Benchmark v2.0` & QA (incluindo 0% de vazamento `private_mazo` → Amazô).

## [2026-12-21] — Blindagem `V10.25.3` (remoção de URL interna n8n do doc público `02`)

- Removida a URL interna `n8n.encontrodagua.com` de `02-encontro-dagua-hub.md` (`v3.2`) no seed local e no Supabase em produção, mantendo apenas canais públicos voltados ao cliente.

## [2026-12-21] — Alinhamento `V10.25.2` (CS/PO em todos os planos, especificações de mídia/24 redes & Catálogo WhatsApp)

- **Seed `supabase/seed_hub_crag_documents.sql` atualizado e reaplicado em produção (`bcdyxnauokxikrtmhnlm`):**
  - `03-catalogo-produtos-servicos.md` (`v3.3`): *"feito para você por especialista dedicada em Sucesso do Cliente (CS)"*, `prova d'água` gratuita e atenção dedicada da *PO* em **todos** os planos (Gratuito, Simples e Completo).
  - `04-canais-e-roteamento.md`: incluído link oficial do Catálogo WhatsApp Business (`https://wa.me/c/5541992557600`).
  - `06-link-dagua-status-atual.md` (`v1.2`): incluídas dimensões/formatos de mídia (`5 MB`, `1:1`, `9:16`, `16:9`, `4:5`), bordas/fundos/temas, 8 plataformas incorporadas, 4 pontos de WhatsApp personalizado, 24 redes sociais automáticas e novo rodapé *"Crie o seu cartão de visitas digital!"*.

## [2026-12-21] — Alinhamento `V10.25.1` (`feito para você`, `presente d'água` & PO Lídi Moura)

- **Seed `supabase/seed_hub_crag_documents.sql` atualizado e reaplicado em produção (`bcdyxnauokxikrtmhnlm`):**
  - `03-catalogo-produtos-servicos.md` (`v3.2`): substituído *"Concierge"* por **"feito para você com acompanhamento humano"** e adicionados os bônus **`presente d'água`** (Simples: imagem personalizada no fundo; Completo: consultoria estratégica com Lídi Moura, *PO* + revisão de bio e botões).
  - `05-faq-publico-hub.md` (`v2.4`): alinhado à grafia `link d'água` e ao modelo *"feito para você"*.
  - `06-link-dagua-status-atual.md` (`v1.1`): incluído posicionamento de Lídi Moura como *PO* do case validado em produção e ponteiro para `docs/GUIA_ONBOARDING_CS_TERMO_LGPD.md` (futuro Data Lake).

## [2026-12-21] — SSOT `link d'água` pós-migração Cloudflare + seed aplicado em produção

- **Sincronização ao vivo no Supabase (`bcdyxnauokxikrtmhnlm`):** aplicado `supabase/seed_hub_crag_documents.sql` em produção (antes a base da Amazô estava defasada desde `2026-12-10`, com 5 documentos antigos e catálogo `v3.0`). Agora a tabela `public.crag_documents` (`tenant_id = 'hub'`) conta com **6 documentos aprovados** (`approved = true`).
- **Atualizações em `supabase/seed_hub_crag_documents.sql`:**
  - `03-catalogo-produtos-servicos.md` (`v3.1`): adicionada regra da campanha de lançamento do Completo (1º lote R$ 87 para as 10 primeiras vagas; 2º lote R$ 97 até 25/12/2026, prorrogável até 31/01/2027; valor regular R$ 149) com trava para a Amazô sempre orientar conferir o lote vigente na LP e nunca inventar vaga ou desconto.
  - `04-canais-e-roteamento.md` (`v2.4`): adicionada a rota oficial da galeria/vitrine (`https://link.encontrodagua.com/gallery`).
  - `06-link-dagua-status-atual.md` (`v1.0`, novo): visão consolidada do `link d'água` pós-migração para Cloudflare Workers (recursos ativos, padrão de qualidade prova d'água, compromisso LGPD, roadmap "em breve" sem datas fixas, canais de contratação e regra de não afirmar registro de lead fora do formulário da LP).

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
