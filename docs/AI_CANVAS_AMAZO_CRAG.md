# 🧠 AI Canvas Estratégico — Amazô CRAG Multi-Cliente (n8n OCI)
> **Ecossistema:** Hub OS Nexus & `hub-os-guIA` | **Versão:** Master 12 Blocos (AS-IS/TO-BE + STAR) | **Data:** 2026-12-08

---

## 🎯 Parte 1: Núcleo AI by Design (Padrão StartSe + AS-IS/TO-BE + STAR)

### 1. 🚨 Problema (Ponto de Partida)
- **Dor Principal:** Necessidade de atender leads do Hub e oferecer um consultor de comunicação com IA para clientes (ex.: suporte a anfitriã de Airbnb, respostas a avaliações e copys no tom da marca) **sem pagar mensalidades fixas** de ferramentas como GPTMaker/Kommo antes de ter clientes em recorrência, e **sem misturar** o bot privado da CEO (**Mazô**) com o atendimento público.
- **Impacto hoje:** Risco de ficar sem tokens gratuitos em uma única API, dificuldade de atender áudios enviados por leads/clientes e ausência de isolamento rigoroso entre documentos de clientes diferentes.

### 2. 🐢 AS-IS — Como Resolver SEM IA (Estado Atual)
- **Processo Atual:** Responder dúvidas manualmente no WhatsApp/Telegram, ouvir áudios longos à mão, copiar e colar regras do Brand d'Água ou políticas do cliente (como regras do Airbnb) no ChatGPT/Manus caso a caso.
- **Gargalos e Custos:** Alto consumo de tempo da Lídi Moura, dependência manual para cada pergunta e risco de perder contexto entre ferramentas.

### 3. ⚡ TO-BE — Como Resolver COM IA (Estado Futuro)
- **Visão da Solução:** Agente **Amazô CRAG** no **n8n Self-Hosted (OCI)** com:
  1. Separação por canal/usuário (`tenant_id`) no Supabase;
  2. Transcrição e resumo automático de áudios via **Groq Whisper**;
  3. Verificação corretiva **CRAG** (só responde se houver evidência aprovada na base daquele cliente);
  4. Cascata gratuita de modelos (**Google Gemini → Groq → OpenRouter :free**) mantendo 100% o **Brand d'Água** da marca atendida.

### 4. 👥 Para Quem? (Personas & Usuários)
- **Usuários Diretos:** Leads do Encontro d'Água Hub e clientes em consultoria (ex.: anfitriãs, pequenos negócios locais).
- **Operadora / Governança:** Lídi Moura (aprovação humana para atualização de bases e monitoramento no ClickUp).

### 5. 🗄️ Dados, Fontes RAG & Brand d'Água
- **Identidade & Regras da Marca:** Tabela `public.tenants` com `brand_dagua_prompt` e `regras_negocio` isolados por `tenant_id`.
- **Dados Não-Estruturados / CRAG:** Tabela `public.crag_documents` (`pgvector`) alimentada por fontes sanitizadas do Drive/GitHub e liberadas somente com `approved = true`.
- **Memória de Conversa:** Tabela `public.n8n_chat_histories` (compartilhada com segurança por `session_id` distinto para Mazô e Amazô).

### 6. 🛠️ Ferramentas & Stack Tecnológico
- **Orquestração:** n8n Self-Hosted (Oracle Cloud Infrastructure — OCI Always Free)
- **LLMs & Áudio (Camada Gratuita):** Google Gemini, Groq (LLM + Whisper), OpenRouter (`:free`)
- **Banco & Vetores:** Supabase (PostgreSQL + `pgvector` + RLS)
- **Canais:** Telegram (bot exclusivo Amazô) e WhatsApp Cloud API (Meta — janela gratuita de 24h iniciada pelo usuário)

### 7. 📈 Indicadores de Sucesso (KPIs & Método STAR)
- **Métrica de Ouro STAR:**
  - **S (Situação):** Atendimento público e suporte de comunicação a clientes feitos manualmente, sem canal próprio separado da assistente privada (Mazô) e com dependência de plataformas pagas.
  - **T (Tarefa):** Estruturar a arquitetura da Amazô CRAG Multi-Cliente no n8n OCI com roteamento gratuito de LLMs, transcrição de áudio e isolamento por cliente no Supabase.
  - **A (Ação):** Criação do schema multi-tenant com RLS, subworkflows modulares (Roteador LLM Free + Transcrição Whisper) e fluxo CRAG principal respeitando o Brand d'Água.
  - **R (Resultado esperado):** Operação funcional a custo fixo zero, sem bloqueio por limite de tokens de uma única API, zero vazamento entre clientes e validação pronta no Cliente Zero (Hub) para replicação comercial.

---

## 🛡️ Parte 2: Camada de Governança & Escala (Blocos 8 a 12)

### 8. 🤖 Orquestração, Skills & Personas IA
- **Skills Acionadas:** `hub-os-nexus`, `hub-os-ai-canvas`, `hub-os-brand-negocios`, `hub-os-esquadrao-qualidade`, `n8n-*`.
- **Personas:** **Amazô** (pública/multi-cliente, acolhedora e objetiva) — estritamente separada da **Mazô** (privada da CEO).

### 9. 🔒 Governança, Segurança & LGPD (Tolerância Zero)
- **Isolamento Multi-Cliente:** RLS ativo em todas as tabelas do Supabase + filtro obrigatório `p_tenant_id` na função `match_crag_documents`.
- **Zero Hardcoding:** Nenhuma chave de API nos JSONs de workflow ou no Git; tudo gerenciado via Cofre de Credenciais do n8n.
- **Anti-Alucinação (CRAG):** Se o juiz classificar como `IRRELEVANTE`, a Amazô recusa inventar e encaminha para Lídi.

### 10. 👩‍💼 Human-in-the-Loop (Validação Obrigatória da CEO)
- Documentos novos só entram na busca quando `approved = true` (aprovado pela Lídi Moura).
- Sugestões de alteração nas regras de um cliente (ex.: mudança de política do Airbnb) passam por aprovação antes de gravar na base oficial.

### 11. 🌊 Ecossistema & Estratégia "Prova d'Água"
- Conecta com o cartão digital **Link d'Água**, agenda oficial de consultoria e gestão de demandas no **ClickUp (`M0–M6`)**.

### 12. 💎 Cofre de Ideias & Próximos Passos
- **MVP Agora (Sprint 1):** Estrutura SQL + 3 JSONs n8n + teste no Cliente Zero (Hub) via Telegram.
- **Cofre de Ideias (Backlog Futuro):** Conector automático com pastas do Google Drive por cliente + WhatsApp Cloud API em produção + painel Streamlit de auditoria de aprovações.
