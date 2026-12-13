# Miudoo — Design Principles

**Status:** direção de design; não é design system final nem especificação de telas.

## 1. Intenção

Miudoo deve parecer uma marca educacional contemporânea, afetiva e autoral, destinada a adultos. A interface deve transmitir confiança pedagógica, curiosidade, calma e vontade de experimentar. A criança é beneficiária, não usuária da interface. O melhor design ajuda o adulto a guardar o celular.

Referências de princípios: Duolingo (clareza da progressão e feedback), Flo (relevância contextual), Headspace (ilustração e personalidade), Lovevery (experiências físicas e linguagem editorial). Não reproduzir layouts, mascotes, ativos ou identidade de terceiros.

## 2. Direção artística

Editorial afetivo combinado com ilustração autoral. Composição com respiro, hierarquia tipográfica evidente, imagens humanas e imperfeições naturais. Uma identidade adulta, acolhedora e não clínica; evitar aparência de dashboard corporativo ou brinquedo digital infantil.

Paleta conceitual, não definitiva: creme quente #F3EEE3, verde profundo #354C35, verde suave #829A73, terracota #BC8955, tinta escura #292D27. Validar contraste antes de transformar em tokens. Disciplinas podem ter acentos próprios dentro de uma identidade comum; nunca depender exclusivamente de cor para comunicar estado.

Tipografia: explorar combinação de títulos editoriais expressivos e texto funcional legível, com suporte a português e internacionalização. Escolher fontes com licença adequada. Logotipo, mascote, ilustrações, fontes e paleta definitiva dependem de exploração e validação da marca. Os dois Os de Miudoo podem inspirar um elemento visual, sem obrigação de fazê-lo.

## 3. Composição e componentes

Priorizar superfícies abertas, separadores discretos, espaçamento e tipografia antes de criar contêineres. Cards são úteis quando agrupam conteúdo independente, não como padrão universal. Cantos arredondados moderados e consistentes; sombras apenas quando comunicam elevação real. Uma ação principal por contexto; ações secundárias discretas e previsíveis. Usar componentes nativos ou acessíveis quando adequados. Definir tokens semânticos para cores, espaçamento, tipografia, raio, movimento e estados; evitar valores arbitrários espalhados no código.

## 4. Experiência central

Hoje apresenta uma ação clara e relevante. Explorar facilita escolha de jornada. Jornada torna a progressão compreensível sem transformar o percurso em obrigação. Atividade reúne instruções curtas, duração, materiais, cuidados e alternativa. Detalhes, palavras-chave e pronúncia ficam acessíveis sob demanda. Jardim representa o percurso da criança. Família concentra configurações e direitos de privacidade. Nomes e navegação são conceitos, não layout aprovado.

O fluxo ideal é abrir, consultar as instruções necessárias, guardar o celular, vivenciar e registrar. Permitir retomar de onde parou. Não bloquear atividade por falta de material, perda de sequência ou ausência de foto. Áudios com controles explícitos e transcrição; nunca reprodução inesperada. Instruções críticas de segurança sempre visíveis, não escondidas em tooltip.

## 5. Gamificação e linguagem

Jardim simbólico, capítulos, metas flexíveis e celebrações pequenas. Sem ranking, punição, vidas, contagem regressiva artificial ou comparação entre crianças. Animações breves e significativas, com respeito a redução de movimento. O jardim não deve morrer por ausência. Cada prática confirmada, inclusive repetida, gera uma mudança visível e descrita em texto, mesmo após o florescimento. Consultar instruções não altera o jardim. Não apresentar a evolução da planta como medida de habilidade.

Tom próximo, claro, respeitoso, inclusivo e não culpabilizante. Preferir “Vamos experimentar?”, “No ritmo de vocês”, “Experiência vivida”. Evitar “Seu filho está atrasado”, “Não perca sua sequência”, “Garanta fluência” e promessas de inteligência. Explicar termos técnicos quando necessários. Usar traduções naturais, não literais.

## 6. Antipadrões de design gerado por IA

- Cards dentro de cards, bordas fortes em todos os elementos e excesso de pílulas.
- Gradientes roxos genéricos, glassmorphism, sombras decorativas e ícones em quadrados coloridos sem função.
- Layout de dashboard com métricas, gráficos e badges como decoração.
- Ilustrações plásticas genéricas, emojis como identidade visual e excesso de mascotes.
- Hover como requisito de interação mobile, animações gratuitas, microinterações que atrasam tarefas.
- Telas lotadas, títulos repetitivos, textos promocionais em todo fluxo e botões concorrentes.
- Copiar screenshots de referências ou gerar uma identidade diferente a cada tela.

Não proibir categoricamente cards, bordas, gradientes ou arredondamento: exigir justificativa visual e funcional.

## 7. Acessibilidade e estados

Usar WCAG 2.2 AA como referência de contraste e acessibilidade, complementada pelas diretrizes nativas Android/iOS. Alvos de toque confortáveis (referências 48 dp Android e 44 pt iOS), suporte a ampliação de texto, leitores de tela, ordem de foco, rótulos semânticos e redução de movimento. Não truncar instruções essenciais. Não depender de áudio, cor ou gesto único. Testar textos longos e localização. Prever estados de carregamento, vazio, erro, offline, permissão negada, sucesso e recuperação. Não apresentar controles falsos ou indisponíveis sem explicação.

## 8. Privacidade na interface

Explicar por que cada dado é solicitado, permitir pular o opcional e tornar revogação, exportação e exclusão encontráveis. Não expor nome, foto ou idade de criança em notificações por padrão. Permissões contextuais, sem padrões manipulativos de assinatura ou consentimento.

## 9. Critérios de revisão visual

Antes de aprovar uma tela, verificar: objetivo claro em poucos segundos; hierarquia e ação principal; coerência com tokens e identidade; ausência de ornamentação genérica; legibilidade e acessibilidade; estados reais; utilidade fora da tela; respeito ao ritmo familiar. Revisar em dispositivos e tamanhos reais. Usar Figma ou referência aprovada como fonte visual quando disponível; não tratar mockups exploratórios como especificações finais. Registrar decisões duráveis no design system quando criado, sem duplicar este documento.
