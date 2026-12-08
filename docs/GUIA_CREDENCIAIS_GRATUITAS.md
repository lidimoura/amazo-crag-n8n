# 🔐 Guia Prático: Credenciais Gratuitas no n8n (OCI) & Memória no Supabase

> **Regra de ouro:** Nunca cole chaves de API ou tokens diretamente em textos de nós ou arquivos JSON no GitHub. No n8n, tudo entra pelo menu **Credentials** (Cofre Criptografado).

---

## 1. Credenciais para o Roteador LLM Gratuito (`Gemini → Groq → OpenRouter`)

No seu n8n, você já possui **Google Gemini** e **Groq** cadastrados para a Mazô. Para o subworkflow HTTP de roteamento (`01_subworkflow_roteador_llm_free.json`) e para o subworkflow de áudio (`02_subworkflow_transcricao_audio.json`), crie/vincule estas 3 credenciais do tipo genérico:

1. **Google Gemini (Header Auth):**
   - Tipo no n8n: `Header Auth`
   - Name (cabeçalho): `x-goog-api-key`
   - Value: *sua chave gratuita do Google AI Studio*
   - Sugestão de nome da credencial: `Gemini Header Auth (Free)`

2. **Groq (Bearer Auth — serve para Chat + Transcrição Whisper):**
   - Tipo no n8n: `Bearer Auth`
   - Token: *sua chave gratuita do Groq Console*
   - Sugestão de nome da credencial: `Groq Bearer Auth (Free)`

3. **OpenRouter (Bearer Auth — reserva com modelos `:free`):**
   - Crie uma conta gratuita em `https://openrouter.ai/` → gere uma API Key.
   - Tipo no n8n: `Bearer Auth`
   - Token: *sua chave do OpenRouter*
   - Sugestão de nome da credencial: `OpenRouter Bearer Auth (Free)`

---

## 2. Bot Separado da Amazô no Telegram (Mantendo a Mazô Privada)

1. No Telegram, abra o `@BotFather` e envie `/newbot`.
2. Crie um bot exclusivo para atendimento público (ex.: `Amazô Hub (@AmazoHub_bot)`).
3. No n8n → **Credentials → Add Credential → Telegram API**, cole o token do novo bot com o nome `Telegram Amazô Pública`.
4. **Nunca** use o token da `@MazoHub_bot` no fluxo da Amazô.

---

## 3. WhatsApp Cloud API da Meta (Custo Zero na Janela de 24h)

- **Por que é gratuito para atendimento:** Na política oficial da Meta, conversas **iniciadas pelo usuário** (quando o lead ou cliente manda mensagem primeiro) têm **custo zero de serviço** dentro da janela de 24 horas.
- **O que você precisa configurar quando for ligar o WhatsApp:**
  1. Criar um App do tipo *Business* no **Meta for Developers** (`developers.facebook.com`) e adicionar o produto **WhatsApp**.
  2. Configurar um número exclusivo para o bot (não pode estar logado no WhatsApp Business comum ao mesmo tempo).
  3. Apontar o **Webhook** da Meta para a URL HTTPS fixa do seu n8n na OCI (usando Cloudflare Named Tunnel, ex.: `https://n8n.encontrodagua.com/webhook/amazo-whatsapp`).
  4. Cadastrar o token permanente de acesso em uma credencial `Bearer Auth` no n8n.

---

## 4. Como Conectar a Memória Persistente da Mazô no Supabase

1. Execute o arquivo `supabase/schema_crag_multitenant.sql` no **SQL Editor** do seu projeto Supabase — ele cria a tabela `public.n8n_chat_histories` com RLS ativado.
2. No Supabase, vá em **Project Settings → Database → Connection String (URI)** e copie os dados do **Transaction Pooler** (porta `6543`, compatível com IPv4/OCI).
3. No n8n → **Credentials → Add Credential → Postgres**, preencha Host, Database (`postgres`), User, Password, Port (`6543`) e ative SSL (`Require`).
4. No workflow `[Hub OS] Mazô - telegram`, basta trocar o nó `Simple Memory` (que hoje apaga quando reinicia) pelo nó **`Postgres Chat Memory`**, apontando para a tabela `n8n_chat_histories` e mantendo a `Session Key` como:
   ```text
   mazo:{{ $('Telegram Trigger').item.json.message.chat.id }}
   ```
   *(Isso evita misturar conversas da Mazô com sessões da Amazô na mesma tabela.)*
