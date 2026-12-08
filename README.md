# Amazô CRAG — Atendimento Multi-Cliente, Áudio & Roteamento LLM Gratuito (n8n OCI)

> Repositório oficial da arquitetura **Amazô v2** no **n8n Self-Hosted (Oracle Cloud Infrastructure — OCI)**, unindo **CRAG** (*Corrective Retrieval-Augmented Generation* = Busca Corretiva em Documentos), **isolamento por cliente no Supabase**, **transcrição de áudio gratuita** e **cascata multi-API sem custo fixo**.

---

## 1. Dicionário Rápido (Termos em Português Claro)

- **CRAG (Busca Corretiva em Documentos):** evolução do RAG comum. Antes de responder, a IA verifica se os trechos encontrados realmente respondem à pergunta (`CORRETO`, `AMBIGUO` ou `IRRELEVANTE`). Se a base não tiver resposta, ela **não inventa** — pede esclarecimento ou encaminha para atendimento humano.
- **Multi-Tenant (`tenant_id`):** vários clientes compartilhando a mesma estrutura técnica, porém cada cliente enxerga **exclusivamente** os seus próprios documentos e regras de marca.
- **RLS (*Row-Level Security* = Isolamento por Linha no Banco):** trava de segurança no Supabase que impede vazamento de dados entre clientes ou acesso público não autorizado.
- **pgvector:** extensão do PostgreSQL (Supabase) que armazena vetores numéricos de textos para busca semântica (busca por significado, não só por palavra exata).
- **Human-in-the-Loop (Aprovação Humana):** nenhuma alteração oficial de regra ou conhecimento de cliente entra em produção sem aprovação explícita da Lídi Moura (`approved = true`).
- **SSOT (*Single Source of Truth* = Fonte Única de Verdade):** cada marca mantém um único conjunto oficial de Brand d'Água e regras de negócio.

---

## 2. Separação Estrita: Mazô vs. Amazô

| Agente | Público | Bot / Canal | Função |
| :--- | :--- | :--- | :--- |
| **Mazô** | **Privada** (uso exclusivo de Lídi Moura) | `@MazoHub_bot` (Telegram) | Sócia técnica e braço direito da CEO, com memória persistente em `public.n8n_chat_histories` (`session_id = mazo:<chat_id>`) |
| **Amazô** | **Pública** (leads, clientes e suporte segmentado) | Bot dedicado Amazô (Telegram) + WhatsApp Cloud API (Meta) | Atendimento de leads, transcrição/resumo de áudio e consultoria de comunicação baseada no **Brand d'Água** e regras isoladas por `tenant_id` |

---

## 3. Arquitetura do Fluxo (Diagrama)

```mermaid
flowchart TD
    IN["Entrada: Telegram (Bot Amazô) ou WhatsApp Cloud API (Meta)"] --> TYPE{"É áudio?"}
    TYPE -->|Sim| AUD["Subworkflow 02: Groq Whisper<br/>Transcreve e/ou Resume"]
    TYPE -->|Não| TXT["Texto direto"]
    AUD --> TEN["Supabase: Identifica tenant_id<br/>e carrega Brand d'Água + Regras"]
    TXT --> TEN
    TEN --> EMB["Gemini Embedding -> match_crag_documents<br/>(Filtro estrito: tenant_id + approved=true)"]
    EMB --> JUDGE["Juiz CRAG (Subworkflow 01)<br/>Classifica: CORRETO / AMBIGUO / IRRELEVANTE"]
    JUDGE -->|CORRETO| ANS["Subworkflow 01: Redige resposta no tom Brand d'Água<br/>Cascata: 1. Gemini -> 2. Groq -> 3. OpenRouter (:free)"]
    JUDGE -->|AMBIGUO| CLAR["Pede esclarecimento objetivo (sem inventar)"]
    JUDGE -->|IRRELEVANTE| HUM["Informa limite da base e oferece contato com Lídi"]
    ANS --> OUT["Resposta no Canal + Log/Memória no Supabase"]
    CLAR --> OUT
    HUM --> OUT
```

---

## 4. Por que essa stack cabe no orçamento gratuito (R$ 0 fixo)?

1. **Roteamento Multi-API (`01_subworkflow_roteador_llm_free.json`):** tenta primeiro o **Google Gemini**, se der erro ou cota esgotada cai automaticamente para o **Groq**, e se ambos limitarem cai para modelos `:free` no **OpenRouter** (e por último um fallback seguro humano).
2. **Transcrição de Áudio (`02_subworkflow_transcricao_audio.json`):** usa **Groq Whisper** (`whisper-large-v3-turbo`), gratuito e extremamente rápido.
3. **WhatsApp Cloud API (Meta):** pela política da Meta, mensagens de atendimento dentro da **janela de 24 horas iniciada pelo próprio usuário** têm custo zero de serviço (não é necessário pagar mensalidade de plataformas terceiras enquanto não houver recorrência).
4. **Infraestrutura:** **n8n Self-Hosted na OCI (Always Free)** + **Supabase Free** + **ClickUp Free**.

---

## 5. Estrutura do Repositório

```text
amazo-crag-n8n/
├── .env.example
├── .gitignore
├── README.md
├── docs/
│   ├── AI_CANVAS_AMAZO_CRAG.md           # AI Canvas Master (AS-IS / TO-BE + STAR)
│   └── GUIA_CREDENCIAIS_GRATUITAS.md     # Passo a passo para configurar no n8n OCI
├── supabase/
│   └── schema_crag_multitenant.sql       # Tabelas, pgvector, match_crag_documents, memória e RLS
└── workflows/
    ├── 01_subworkflow_roteador_llm_free.json
    ├── 02_subworkflow_transcricao_audio.json
    └── 03_amazo_crag_atendimento_v1.json
```

---

## 6. Ordem de Implantação (Quando Autorizado)

1. Rodar `supabase/schema_crag_multitenant.sql` no **SQL Editor** do Supabase.
2. Seguir `docs/GUIA_CREDENCIAIS_GRATUITAS.md` para cadastrar as credenciais no painel do n8n OCI (nunca colocar chaves dentro dos JSONs).
3. Importar os 3 arquivos de `workflows/` no n8n na ordem: `01` → `02` → `03`, vincular as credenciais e os IDs dos subworkflows nos nós `Execute Workflow`, testar e publicar.
