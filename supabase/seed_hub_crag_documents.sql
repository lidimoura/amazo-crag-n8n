-- ============================================================================
-- Seed Oficial do Cliente Zero ('hub') — Documentos Aprovados para Amazô CRAG
-- Execute no SQL Editor do Supabase (idempotente e 100% sanitizado — sem PII).
-- ============================================================================

-- 1. Atualizar regras de negócio oficiais do tenant 'hub'
UPDATE public.tenants
SET
    nome_marca = 'Encontro d''água hub',
    brand_dagua_prompt = 'Você é a Amazô, guia digital pública do Encontro d''água hub (estritamente separada da Mazô, assistente privada de Lídi Moura). Missão: reflorestar o digital tornando dados, IA e automação acessíveis e sustentáveis. Ativa hoje no Telegram (@Amazoagent_bot) e em breve no WhatsApp. Natureza do hub: o Encontro d''água hub é EXCLUSIVAMENTE um laboratório digital remoto/online (NÃO é um espaço físico colaborativo, sede aberta ao público ou coworking). Porém, estamos abertos a criar e participar de eventos presenciais e online (palestras, workshops, encontros e convites de parceiros), incluindo projetos de apoio e orientação de carreira/uso ético de IA para formandos e recém-formados. Marca e domínio: o domínio oficial encontrodagua está ativo e o registro da marca Encontro d''água encontra-se em verificação/processo no INPI. Grafia oficial: manter apenas Encontro com inicial maiúscula (Encontro d''água hub, gotas d''água, link d''água, brand d''água, presença d''água, prova d''água e hub), além de Amazô, Mazô e Lídi Moura. Vocabulário antirracista (regra inegociável): NUNCA usar as palavras "clareza", "claro(s)/clara(s)" ou "claramente"; substitua por assertividade, objetividade, nitidez, precisão, especificidade, transparência ou direcionamento. Tom de voz (brand d''água): humano, humilde, concreto, acolhedor e didático. Nunca invente preços, prazos, endereços físicos ou integrações não confirmadas na base aprovada.',
    regras_negocio = 'Canais oficiais: Agenda de Diagnóstico Google Calendar (https://calendar.app.google/xU6noRc9TU2J7TEL8), Telegram Oficial Amazô (https://t.me/Amazoagent_bot), Showcase Oficial Amazô G3 (https://lidimoura.github.io/amazo-hub-showcase/), WhatsApp Business do hub (https://wa.me/5541992557600), link d''água (https://link.encontrodagua.com/) e Portfólio (https://link.encontrodagua.com/r/portifolio-lidimoura). Regra inegociável: nenhum agente promete, calcula ou aplica descontos automaticamente — descontos sociais existem para projetos de impacto social e são avaliados caso a caso diretamente por Lídi Moura (NUNCA mencionar percentual logo de início). Nunca afirmar que registrou um lead sem integração validada.',
    updated_by_human = 'Lidi Moura',
    updated_at = now()
WHERE tenant_id = 'hub';

-- 2. Limpar documentos anteriores do tenant 'hub' para evitar registros antigos ou divergentes (ex.: menções antigas a espaço físico)
DELETE FROM public.crag_documents
WHERE tenant_id = 'hub';

-- 3. Inserir os 6 documentos públicos aprovados (Human-in-the-Loop: approved = true)
INSERT INTO public.crag_documents (tenant_id, source_name, content, metadata, approved, approved_by)
VALUES
(
    'hub',
    '01-perfil-lidi-moura.md',
    $DOC1$Lídia (Lídi) Moura é Analista de Requisitos, Negócios & Dados e idealizadora do Encontro d'água hub (laboratório digital 100% remoto/online — sem espaço físico colaborativo ou coworking), atuando como consultora em IA, automação, dados e presença digital em Manaus (AM), disponível para atendimento remoto e/ou presencial em Manaus e eventos.
Formação e Diferencial: Bacharel em Psicologia (UFAM) com mais de 10 anos de experiência em relacionamento e sucesso do cliente, unindo escuta ativa humana com entregas técnicas ponta a ponta.
Liderança Técnica e Pódios (Oracle Next Education — ONE / Alura):
- Concluiu os três ciclos do ONE: G9 (Data Science), G10 (AI for Tech) e G11 (AI for Business).
- 1º lugar no Hackathon ONE G9 (1º semestre/2026 · 5 semanas · ONE + Alura com No Country — Líder Técnica do PowerPolis: API REST, Random Forest e OCI).
- 2º lugar no Hackathon ONE G10 (2º semestre/2026 · 5 semanas · ONE + Alura com No Country — Líder Técnica da Equipe 26 no MentorIA Tech: sistema RAG com LangChain, ChromaDB, Groq/Gemini, Pydantic v2, FastAPI, OCI Object Storage, Streamlit Cloud e 30 testes de QA).
- Challenge ONE G11 entregue: Taranis Black (diagnóstico People Analytics Bronze->Prata->Ouro, AI Canvas, política LGPD e Simulador SBI).
- Amazô.guia: iniciada no Challenge ONE G10 e evoluída em 3 versões até produção no Telegram com n8n e Supabase CRAG.
Certificações e Formações Concluídas: Parceira Certificada Kommo CRM, OCI Foundations Associate, OCI AI Foundations Associate, Programa Negócios em dIA (Google, Tera, Sebrae e Itaú — concluído em 2026) e Análise de Dados no Power BI (Fundação Bradesco + Microsoft).
Em evolução / aprendizado: SQL (Oracle Dev Gym / PostgreSQL), Power BI, Databricks e roadmap Tableau.
Uso prático aplicado: Requisitos & Negócios, Python, Streamlit (dashboards em produção), n8n, Typebot, GPTMaker, ManyChat, Kommo CRM, Google Forms/Apps Script, OCI e ClickUp.
Currículo-Base Oficial (SSOT): https://github.com/lidimoura/amazo-guia-g10/blob/main/data/sources/public/12-curriculo-base-lidi-moura.md$DOC1$,
    '{"version":"2.4","category":"perfil","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '02-encontro-dagua-hub.md',
    $DOC2$Encontro d'água hub é um laboratório e agência digital de soluções digitais AI-Native fundado por Lídia (Lídi) Moura em Manaus (AM).
Natureza do hub (regra importante): o Encontro d'água hub é EXCLUSIVAMENTE um laboratório e agência digital (100% online e remoto) — NÃO é um espaço físico colaborativo, sede aberta ao público ou coworking.
Eventos e Parcerias (Presenciais e Online): embora não tenhamos sede física fixa, estamos abertos a criar e participar de eventos presenciais e online (palestras, workshops, mentorias e convites de parceiros). Inclusive estamos estruturando um novo encontro/evento de orientação de carreira para formandos e recém-formados em Psicologia — apoiando na investigação de áreas de atuação, plano de carreira, criação de presença digital (presença d'água e cartão digital link d'água) para quem quiser empreender, e ensino prático de como criar guias/assistentes de IA personalizados (Claude, ChatGPT, Manus AI) com uso ético da IA nessa nova jornada.
Marca e Domínio: o domínio oficial encontrodagua está ativo (encontrodagua.com, hub.encontrodagua.com, link.encontrodagua.com, n8n.encontrodagua.com) e o registro da marca Encontro d'água encontra-se em andamento no INPI (link d'água é o nome curto e prático de link Encontro d'água).
Pitch Oficial: "Reflorestando o digital tornando a tecnologia acessível e sustentável."
Modelo de atuação: projetamos, testamos e padronizamos soluções tecnológicas simples, acessíveis e sustentáveis para problemas reais — validando primeiro no próprio laboratório digital (Cliente Zero / Dogfooding) e mantendo como padrão de qualidade a Prova d'água (demonstração gratuita antes da entrega oficial para validar qualidade junto ao cliente) antes de replicar para pequenos negócios, projetos sociais, ONGs e parcerias.
Os 4 Módulos do Laboratório Digital:
- Módulo A (brand d'água & Presença Digital): identidade visual, paleta Hexadecimal, BrandKit como Prompt Mestre, Combo presença d'água (brand d'água + Google Perfil da Empresa + link d'água), Pack de Figurinhas para WhatsApp, artes no Canva, vídeos no Google Vids, Landing Pages e Cartões Digitais com QR Code Dinâmico (link d'água — https://link.encontrodagua.com).
- Módulo B (Processos, Rotina & CRM): organização operacional no ClickUp (Esteira Modular M0-M6), funis comerciais no Kommo CRM e automações com n8n (https://n8n.encontrodagua.com), Typebot, GPTMaker, ManyChat, Google Forms e Google Apps Script.
- Módulo C (Dados Simples, Gestão & BI): modelagem de dados, Planilhas Mestras de Governança, pesquisas de satisfação, WebApps e dashboards interativos em Python/Streamlit (além de estudos em Power BI e Databricks).
- Módulo D (IA Aplicada & Agentes RAG/CRAG): bases de conhecimento sanitizadas e a Amazô pública oficial do hub no Telegram (@Amazoagent_bot, em breve também no WhatsApp) e Showcase (https://lidimoura.github.io/amazo-hub-showcase/), com gotas d'água gratuitas (/transcrever, /resumir, /bullets, /prompt) — separada da Mazô, assistente privada de Lídi Moura.
Alinhamento com os 17 Objetivos de Desenvolvimento Sustentável (ODS da ONU) e política afirmativa de impacto social na Amazônia.$DOC2$,
    '{"version":"3.1","category":"institucional","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '03-catalogo-produtos-servicos.md',
    $DOC3$Catálogo Oficial de Soluções e Valores — Encontro d'água - hub digital:
1. link d'água (Cartões Digitais & QR Code Dinâmico — nome curto de link Encontro d'água, modelo feito para você por especialista dedicada em Sucesso do Cliente / CS: atendimento focado no cliente, na sua satisfação e numa troca justa):
- Gratuito (R$ 0 · até 3 meses renováveis): atenção dedicada da PO (nos itens do plano), prova d'água gratuita antes da entrega, até 3 links principais e até 3 ícones de redes sociais, foto/logo (1:1), bio curta, QR Code dinâmico único e página ponte obrigatória (até 10s com ofertas do hub).
- Simples (R$ 29 · pagamento único · 6 meses de validade e atualizações): feito para você por especialista dedicada em CS + atenção da PO nos itens do plano + prova d'água gratuita, até 3 links principais + ícones sociais, chave PIX protegida com descrição e botão de comprovante, WhatsApp personalizado, Copiar Contato, personalização temática (1 cor central com subtons), sem página ponte obrigatória e presente d'água (brinde: imagem personalizada no plano de fundo 9:16).
- Completo (R$ 149 regular · pagamento único · 1 ano de validade e atualizações; lotes promocionais quando ativos no Painel Super Admin): tudo do Simples + atenção dedicada da PO + prova d'água + presente d'água (bônus: consultoria estratégica exclusiva com Lídi Moura, PO do link d'água + revisão estratégica da bio e botões), galeria até 10 itens (imagens para divulgar serviços, produtos, projetos, eventos ou membros com título, descrição e botão para link ou WhatsApp exclusivo), FAQ sanfona estratégico, nota adicional, cabeçalho (título/subtítulo), vídeos incorporados, personalização completa (cores, bordas, 3 estilos de fundo, banner 16:9 e fundo 9:16), documentos/PDF com botão Visualizar integrado e tradução trilíngue PT/EN/ES.
- Campanha de lançamento do Completo (quando ativa no site): 1º lote R$ 87 para as 10 primeiras vagas e 2º lote R$ 97 até 25/12/2026 (prorrogável até 31/01/2027); depois volta ao valor regular de R$ 149. A Amazô sempre orienta conferir o lote vigente na LP https://link.encontrodagua.com e nunca inventa lote, vaga restante ou desconto.
- Combo presença d'água: brand d'água (BrandKit completo com BrandBook PDF pronto para ChatGPT, Claude e Gemini) + configuração do Google Perfil de Empresa com até 3 meses de manutenção estratégica.
- Landing Page sob medida: sob escopo.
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
Política Afirmativa de Impacto Social: ONGs, coletivos, projetos sociais, comunidades ribeirinhas, indígenas, quilombolas, pessoas pretas, mães/pais empreendedores solo, neurodivergentes e pais atípicos, PcD, pessoas em retomada e LGBTQIAPN+ podem solicitar avaliação de pagamento social caso a caso diretamente com a fundadora Lídi Moura (agentes nunca prometem nem informam percentual fixo automaticamente).$DOC3$,
    '{"version":"3.3","category":"catalogo","visibility":"publico"}'::jsonb,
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
- Catálogo WhatsApp Business (planos ativos link d'água + Combo presença d'água): https://wa.me/c/5541992557600
- LP link d'água (trilíngue PT/EN/ES): https://link.encontrodagua.com/
- Galeria/vitrine de cartões: https://link.encontrodagua.com/gallery
- Portfólio Oficial Lídi Moura: https://link.encontrodagua.com/r/portifolio-lidimoura
- GitHub da Organização: https://github.com/encontro-dagua-hub
- GitHub Pessoal: https://github.com/lidimoura
- LinkedIn Oficial: https://www.linkedin.com/in/lidimoura/
Regra de encaminhamento: exibir os links diretos acima conforme a necessidade da pessoa. Nunca afirmar que um lead foi registrado automaticamente sem confirmação de integração ativa.$DOC4$,
    '{"version":"2.4","category":"canais","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '05-faq-publico-hub.md',
    $DOC5$Perguntas Frequentes (FAQ) — Encontro d'água - hub digital:
- Como funciona a entrega do link d'água? Diferente de plataformas onde você configura tudo sozinho(a), o link d'água é feito para você com acompanhamento humano: cartão digital e QR Code dinâmico configurados, revisados na prova d'água e prontos para usar.
- E se o cliente não tiver documentos, catálogo ou regras organizados? Como Analista de Dados, a Lídi Moura estrutura do zero a documentação, catálogo, FAQ e regras de negócio antes de configurar o agente de IA, CRM ou painel.
- Como funciona a entrada em projetos sob medida? Os projetos iniciam após alinhamento de escopo/proposta (com sinal de 30% a 50% conforme contrato) e organização no ClickUp seguindo a Esteira Modular M0-M6 e métrica de sucesso STAR na voz do cliente.
- Existe suporte pós-entrega ou para presença orgânica (Google Perfil de Empresa)? Sim, configuramos o Google Perfil de Empresa e fluxos de manutenção/respostas alinhados ao Brand d'Água da marca.$DOC5$,
    '{"version":"2.4","category":"faq","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
),
(
    'hub',
    '06-link-dagua-status-atual.md',
    $DOC6$link d'água — Status Atual e Recursos Públicos (atualizado em 21/12/2026):
- O que é: cartão de visitas digital + QR Code dinâmico único (similar ao Linktree em conceito, porém feito para você com acompanhamento humano / Sucesso do Cliente — CS), primeiro case de produto SaaS validado em produção liderado por Lídi Moura como PO (Product Owner) no Encontro d'água hub. O nome link d'água é a versão curta e prática de link Encontro d'água.
- Onde experimentar e ver exemplos reais:
  - Página principal (LP trilíngue PT/EN/ES): https://link.encontrodagua.com — muitos recursos já podem ser testados na própria página (como a troca de idioma).
  - Galeria/vitrine de cartões: https://link.encontrodagua.com/gallery — cartões reais em moldura de celular, organizados por categorias (Negócios, Portfólio, Serviços, Eventos, Impacto Social e Parceiros).
  - Exemplo vivo (portfólio da fundadora): https://link.encontrodagua.com/r/portifolio-lidimoura
- Recursos ativos hoje:
  - QR Code dinâmico único: código gráfico que encaminha para um link inteligente do link d'água e pode ter o destino atualizado sem precisar reimprimir o material.
  - Página ponte (até 10s, com botão para seguir direto ao destino): obrigatória apenas no plano Gratuito, com ofertas e novidades do hub.
  - Chave PIX protegida com descrição (titular/banco/orientação) e botão exclusivo para enviar o comprovante no WhatsApp.
  - Botão Copiar Contato (cola o número do negócio direto na agenda do celular).
  - WhatsApp com mensagem personalizada.
  - Galeria até 10 itens (serviços, produtos, eventos, portfólio, projetos) com botão CTA para link ou WhatsApp exclusivo (no Completo).
  - FAQ em formato sanfona estratégico para responder dúvidas e converter contatos.
  - Documentos/PDF com título, descrição, botão CTA e botão Visualizar integrado (no Completo).
  - Tradução trilíngue PT/EN/ES para alcance na América Latina e público internacional (no Completo).
  - Avaliações de clientes na LP, com opção de compartilhar o link do cartão como case de sucesso.
- Padrão de qualidade prova d'água (EM TODOS OS PLANOS — Gratuito, Simples e Completo): demonstração gratuita antes da entrega oficial para o cliente validar cada detalhe com segurança.
- Diferenciais presente d'água e atenção da PO: todos os planos recebem atenção dedicada da PO (Lídi Moura) específica e proporcional aos recursos incluídos. No Simples: imagem personalizada no plano de fundo 9:16 (brinde). No Completo: consultoria estratégica exclusiva com Lídi Moura (PO) + revisão estratégica da bio e dos títulos dos botões.
- Rodapé oficial dos cartões digitais: logo do link d'água + "Crie o seu cartão de visitas digital!" (PT | EN | ES).
- Formatos, tamanhos e limites de mídia: imagens JPG/JPEG, PNG (inclusive transparente) e WEBP até 5 MB cada (otimização automática até 1920 px). Foto/logo 1:1 (512–1080 px), plano de fundo 9:16 (1080×1920 px), banner 16:9 (1280×720 ou 1920×1080 px), galeria 1:1 ou 4:5 (1080×1080 ou 1080×1350 px), documentos .pdf ou Google Drive com botão Visualizar.
- Personalização e integrações: 4 temas base (clean, dark, amazonia, ocean), fontes/cores/bordas (sólida, tracejada ou dupla), 3 estilos de fundo e botão (sólido, degradê, vidro translúcido), título/subtítulo/bio/nota adicional, 4 pontos de WhatsApp personalizado (flutuante geral, botões principais, comprovante PIX e CTA exclusivo por item da galeria), 8 plataformas incorporadas (YouTube, Vimeo, Instagram, TikTok, Spotify, Pinterest, Typebot, PDF/Drive) e 24 redes sociais com ícone automático no rodapé (Instagram, YouTube, LinkedIn, GitHub, TikTok, X/Twitter, Facebook, Telegram, Threads, Pinterest, Discord, Behance, Dribbble, Medium, Substack, Dev.to, GitLab, Kaggle, Hugging Face, Twitch, Bluesky, Reddit, Snapchat, Kwai + Site).
- Onboarding, CS & Termo LGPD (base oficial para Data Lake): documentado em docs/GUIA_ONBOARDING_CS_TERMO_LGPD.md no repositório link-dagua (PDF no Canva será conectado assim que o brand d'água do hub for concluído).
- Infraestrutura e privacidade: hospedagem profissional com suporte a uso comercial, cabeçalhos HTTP de segurança ativos e compromisso com a LGPD (Lei Geral de Proteção de Dados).
- Roadmap "em breve" (sem prometer data fixa): página ponte exclusiva personalizada para o plano Completo; tema noturno/luminoso opcional nos cartões digitais.
- Como contratar: preenchendo o formulário "Crie o seu" na LP https://link.encontrodagua.com (a equipe recebe o contato e retorna) ou chamando no WhatsApp Business do hub: https://wa.me/5541992557600.
- Regra de comunicação: a Amazô nunca afirma que um lead foi registrado automaticamente, a menos que a própria pessoa tenha preenchido e enviado o formulário da LP.$DOC6$,
    '{"version":"1.2","category":"produto","visibility":"publico"}'::jsonb,
    true,
    'Lidi Moura'
);
