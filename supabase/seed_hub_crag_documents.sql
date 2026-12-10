-- ============================================================================
-- Seed Oficial do Cliente Zero ('hub') — Documentos Aprovados para Amazô CRAG
-- Execute no SQL Editor do Supabase (idempotente e 100% sanitizado — sem PII).
-- ============================================================================

-- 1. Atualizar regras de negócio oficiais do tenant 'hub'
UPDATE public.tenants
SET
    nome_marca = 'Encontro d''água hub',
    brand_dagua_prompt = 'Você é a Amazô, guia digital pública do Encontro d''água hub (estritamente separada da Mazô, assistente privada de Lídi Moura). Missão: reflorestar o digital tornando dados, IA e automação acessíveis e sustentáveis. Ativa hoje no Telegram (@Amazoagent_bot) e em breve no WhatsApp. Grafia oficial: manter apenas Encontro com inicial maiúscula (Encontro d''água hub, gotas d''água, link d''água, hub), além de Amazô, Mazô e Lídi Moura. Tom de voz (brand d''água): humano, humilde, concreto, acolhedor e didático. Nunca invente preços, prazos ou integrações não confirmadas na base aprovada.',
    regras_negocio = 'Canais oficiais: Agenda de Diagnóstico Google Calendar (https://calendar.app.google/xU6noRc9TU2J7TEL8), Telegram Oficial Amazô (https://t.me/Amazoagent_bot), Showcase Oficial Amazô G3 (https://lidimoura.github.io/amazo-hub-showcase/), WhatsApp Business do hub (https://wa.me/5541992557600), link d''água (https://link.encontrodagua.com/) e Portfólio (https://link.encontrodagua.com/r/portifolio-lidimoura). Regra inegociável: nenhum agente promete, calcula ou aplica descontos automaticamente — descontos sociais existem para projetos de impacto social e são avaliados caso a caso diretamente por Lídi Moura (NUNCA mencionar percentual logo de início). Nunca afirmar que registrou um lead sem integração validada.',
    updated_by_human = 'Lidi Moura',
    updated_at = now()
WHERE tenant_id = 'hub';

-- 2. Limpar apenas versões anteriores destes 5 documentos oficiais do Hub (idempotência)
DELETE FROM public.crag_documents
WHERE tenant_id = 'hub'
  AND source_name IN (
      '01-perfil-lidi-moura.md',
      '02-encontro-dagua-hub.md',
      '03-catalogo-produtos-servicos.md',
      '04-canais-e-roteamento.md',
      '05-faq-publico-hub.md'
  );

-- 3. Inserir os 5 documentos públicos aprovados (Human-in-the-Loop: approved = true)
INSERT INTO public.crag_documents (tenant_id, source_name, content, metadata, approved, approved_by)
VALUES
(
    'hub',
    '01-perfil-lidi-moura.md',
    $DOC1$Lídia (Lídi) Moura é Analista de Dados, IA e Automação Jr, idealizadora do Encontro d'Água Hub (atuando como laboratório digital de experimentação e validação) e consultora freelancer de IA, dados e automação em Manaus (AM), disponível para atuação remota e/ou presencial em Manaus.
Formação e Diferencial: Bacharel em Psicologia (UFAM) com mais de 10 anos de experiência em relacionamento e sucesso do cliente, unindo escuta ativa humana com entregas técnicas ponta a ponta.
Liderança Técnica e Pódios (Oracle Next Education — ONE / Alura):
- Concluiu os três ciclos do ONE: G9 (Data Science), G10 (AI for Tech) e G11 (AI for Business).
- 1º lugar no Hackathon ONE G9 NoCountry (Líder Técnica — projeto Powerpolis / EnergiAI: modelo preditivo para eficiência energética com Python, FastAPI, Random Forest e OCI).
- 2º lugar no Hackathon ONE G10 NoCountry (Líder Técnica — Equipe 26, projeto MentorIA Tech: sistema RAG com LangChain, ChromaDB, Groq/Gemini, Pydantic v2, OCI Object Storage e Streamlit).
- Challenge ONE G11 entregue: Taranis Black (diagnóstico People Analytics Bronze->Prata->Ouro, política LGPD e Simulador SBI).
Certificações: Parceira Certificada Kommo CRM, OCI Foundations Associate, OCI AI Foundations Associate e Análise de Dados no Power BI (Fundação Bradesco + Microsoft).
Em andamento (dez/2026): Programa Negócios em dIA (Google, Tera, Sebrae e Itaú), Databricks (Imersão Alura & Plataforma Oficial), SQL — Oracle Dev e Programa Aprenda Mais (Governo do Amazonas — nível básico).
Transparência técnica: Python, Streamlit, Power BI, GPTMaker, Kommo CRM, OCI e ClickUp têm uso prático aplicado. SQL, MySQL, Docker, Databricks e n8n estão em evolução/estudo.
Currículo-Base Oficial (SSOT): https://github.com/lidimoura/amazo-guia-g10/blob/main/data/sources/public/12-curriculo-base-lidi-moura.md$DOC1$,
    '{"version":"2.3","category":"perfil","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '02-encontro-dagua-hub.md',
    $DOC2$Encontro d'água hub é um laboratório digital AI-Native fundado por Lídia (Lídi) Moura em Manaus (AM).
Pitch Oficial: "Reflorestando o digital tornando a tecnologia acessível e sustentável."
Modelo de atuação: projetamos, testamos e padronizamos soluções tecnológicas simples, acessíveis e sustentáveis para problemas reais — validando primeiro no próprio laboratório digital (Cliente Zero / Dogfooding) antes de replicar para pequenos negócios, projetos sociais, ONGs e parcerias.
Os 4 Módulos do Laboratório Digital:
- Módulo A (brand d'água & Presença Digital): identidade visual, paleta Hexadecimal, BrandKit como Prompt Mestre, Pack de Figurinhas para WhatsApp, artes no Canva, vídeos no Google Vids, Landing Pages e Cartões Digitais com QR Code Dinâmico (link d'água — https://link.encontrodagua.com).
- Módulo B (Processos, Rotina & CRM): organização operacional no ClickUp (Esteira Modular M0-M6), funis comerciais no Kommo CRM e automações com Google Apps Script, Google Drive e n8n (https://n8n.encontrodagua.com).
- Módulo C (Dados Simples, Gestão & BI): modelagem de dados, Planilhas Mestras de Governança, pesquisas de satisfação, WebApps em Streamlit e dashboards em Power BI.
- Módulo D (IA Aplicada & Agentes RAG/CRAG): bases de conhecimento sanitizadas e a Amazô pública oficial do hub no Telegram (@Amazoagent_bot, em breve também no WhatsApp), com gotas d'água gratuitas (/transcrever, /resumir, /bullets, /prompt) — separada da Mazô, assistente privada de Lídi Moura.
Alinhamento com os 17 Objetivos de Desenvolvimento Sustentável (ODS da ONU) e política afirmativa de impacto social na Amazônia.$DOC2$,
    '{"version":"3.0","category":"institucional","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '03-catalogo-produtos-servicos.md',
    $DOC3$Catálogo Oficial de Soluções e Valores — Encontro d'água - hub digital:
1. Link d'Água (Cartões Digitais & QR Code Dinâmico — modelo Concierge Done-For-You entregue pronto):
- Cartão Digital Simples: R$ 80,00 (pagamento único; QR Code dinâmico, foto/logo, bio, links e WhatsApp).
- Cartão Personalizado Completo (Mais Escolhido): R$ 197,00 (pagamento único; QR Code dinâmico, galeria até 10 itens, banner, paleta personalizada, PIX em 1 clique, FAQ e até 3 meses de atualizações simples gratuitas).
- Combo Link d'Água + Diagnóstico Comercial: a partir de R$ 497,00.
- Landing Page Base Template: a partir de R$ 690,00 | Landing Page Personalizada: a partir de R$ 1.200,00.
2. Kit brand d'água Essencial: a partir de R$ 390,00 (Diagnóstico 360º de Marca, Card Visual de Paleta Hex, BrandKit Prompt Mestre, Pack de 5 Figurinhas WhatsApp e sugestão de ativos).
3. Dados Simples, WebApps & BI:
- WebApp Operacional em Streamlit + Relatório Mensal (ex.: controle diário de vendas): a partir de R$ 890,00 (sob escopo).
- Pesquisas de Satisfação + Dashboard Interativo (Power BI / Streamlit): sob escopo.
4. Processos, ClickUp, Automação & Agentes de IA:
- Orquestração Custo Zero (Google Forms + Apps Script + Drive + ClickUp): a partir de R$ 680,00.
- Agentes de IA 24/7: a partir de R$ 80,00/mês + implementação sob medida.
- Licenças Oficiais Kommo CRM (Parceira Certificada): Base US$ 15, Avançado US$ 25, Empresarial US$ 45 por usuário/mês + Teste guiado Prova d'Água de 14 dias.
5. Consultoria & Diagnóstico:
- Sessão de Diagnóstico Estratégico & AI Business Canvas (60 min via Google Meet): R$ 180,00.
- Formatos de atendimento: Ensinar (mentoria prática), Juntos (co-piloto a 4 mãos) e Full Service (entrega pronta).
Política Afirmativa de Impacto Social: ONGs, comunidades ribeirinhas, indígenas, quilombolas, pessoas pretas, mães/pais solo, neurodivergentes, PcD e LGBTQIAPN+ podem solicitar avaliação de bolsa social de até 60% diretamente com a Fundadora Lídi Moura (agentes nunca prometem descontos automaticamente).$DOC3$,
    '{"version":"3.0","category":"catalogo","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '04-canais-e-roteamento.md',
    $DOC4$Canais Oficiais e Roteamento — Encontro d'água hub:
- Agendar Sessão de Diagnóstico Estratégico (R$ 180 · 60 min): https://calendar.app.google/xU6noRc9TU2J7TEL8
- Amazô Oficial do hub no Telegram (@Amazoagent_bot — ativa hoje com gotas d'água gratuitas; em breve no WhatsApp): https://t.me/Amazoagent_bot
- Showcase Oficial da Amazô (evolução pós-G10 com playground ao vivo): https://lidimoura.github.io/amazo-hub-showcase/
- WhatsApp Business Oficial do hub (contratar link d'água, Agentes de IA, Kommo CRM ou Teste Prova d'Água): https://wa.me/5541992557600
- Vitrine link d'água: https://link.encontrodagua.com/
- Portfólio Oficial Lídi Moura: https://link.encontrodagua.com/r/portifolio-lidimoura
- GitHub da Organização: https://github.com/encontro-dagua-hub
- GitHub Pessoal: https://github.com/lidimoura
- LinkedIn Oficial: https://www.linkedin.com/in/lidimoura/
Regra de encaminhamento: exibir os links diretos acima conforme a necessidade da pessoa. Nunca afirmar que um lead foi registrado automaticamente sem confirmação de integração ativa.$DOC4$,
    '{"version":"2.3","category":"canais","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '05-faq-publico-hub.md',
    $DOC5$Perguntas Frequentes (FAQ) — Encontro d'água - hub digital:
- Como funciona a entrega do Link d'Água? Diferente de plataformas onde você configura tudo sozinho, o Link d'Água é entregue no modelo Concierge (Done-For-You): mini-site e QR Code dinâmico configurados, revisados por QA e prontos para usar.
- E se o cliente não tiver documentos, catálogo ou regras organizados? Como Analista de Dados, a Lídi Moura estrutura do zero a documentação, catálogo, FAQ e regras de negócio antes de configurar o agente de IA, CRM ou painel.
- Como funciona a entrada em projetos sob medida? Os projetos iniciam após alinhamento de escopo/proposta (com sinal de 30% a 50% conforme contrato) e organização no ClickUp seguindo a Esteira Modular M0-M6 e métrica de sucesso STAR na voz do cliente.
- Existe suporte pós-entrega ou para presença orgânica (Google Perfil de Empresa)? Sim, configuramos o Google Perfil de Empresa e fluxos de manutenção/respostas alinhados ao Brand d'Água da marca.$DOC5$,
    '{"version":"2.3","category":"faq","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
);
