# Miudoo — Design Principles

**Direção visual · O universo das pequenas descobertas.** O Caderno de campo evolui para um caderno de descobertas da infância. As referências de PM-02 e PM-02.5 abaixo documentam o ensaio anterior. A [execução visual](visual-roadmap.md) tem revisão própria por entrega.

## 1. Intenção

Miudoo deve parecer uma marca educacional contemporânea, afetiva e autoral, destinada a adultos. A interface deve transmitir confiança pedagógica, curiosidade, calma e vontade de experimentar. A criança é beneficiária, não usuária da interface. O melhor design ajuda o adulto a guardar o celular.

Referências de princípios: Duolingo (clareza da progressão e feedback), Flo (relevância contextual), Headspace (ilustração e personalidade), Lovevery (experiências físicas e linguagem editorial). Não reproduzir layouts, mascotes, ativos ou identidade de terceiros.

## 2. Direção artística

Editorial afetivo combinado com ilustração autoral. Composição com respiro, hierarquia tipográfica evidente, imagens humanas e imperfeições naturais. Uma identidade adulta, acolhedora e não clínica; evitar aparência de dashboard corporativo ou brinquedo digital infantil.

Combinar a proximidade de um álbum de família com o ritmo de um livro ilustrado contemporâneo. Priorizar, nesta ordem, interação familiar, primeira infância, comunicação e aprendizado, objetos da rotina, imaginação e natureza contextual. O gesto e a relação entre pessoas e objetos devem explicar a cena antes da leitura. Preservar silhuetas claras, proporções naturais, sobreposição de planos e textura sutil.

Manter os tokens funcionais de papel, tinta, ação e texto secundário do ensaio Android. Nas gravuras, usar amarelo solar `#F6D98B` para acolhimento e manhã, lilás `#DFD8F2` para despedida e descanso, pêssego `#F5D7C4` para brincar e azul suave `#C9E3EE` para água e descoberta. Terracota clara `#D98968` serve à ilustração e tem contraste insuficiente para texto sobre papel. Os acentos acompanham o contexto em qualquer disciplina. Comunicar estado também por forma, texto ou ícone.

Tipografia: explorar combinação de títulos editoriais expressivos e texto funcional legível, com suporte a português e internacionalização. Escolher fontes com licença adequada. Logotipo, mascote, ilustrações, fontes e paleta definitiva dependem de exploração e validação da marca. Os dois Os de Miudoo podem inspirar um elemento visual, sem obrigação de fazê-lo.

### Linguagem visual da infância e do aprendizado

A identidade principal é a educação familiar. Reservar o jardim à tela Jardim, a resumos explícitos de progresso e a celebrações diretamente ligadas ao crescimento do Jardim. Fora desses contextos, evitar metáforas de cultivo, ícones botânicos de marca e molduras vegetais automáticas. A natureza pode fazer parte da experiência real, como árvores em um passeio ou a folha de uma fruta. O verde profundo identifica a marca, os controles e a navegação.

Hoje, Atividade e Explorar compartilham a classificação da rotina. Adaptar enquadramento, detalhe e movimento à faixa panorâmica, cena ampla e vinheta. Para uma rotina desconhecida, representar a descoberta por um livro ilustrado aberto. Preservar o nome recebido e deixar o texto acessível independentemente da arte.

Usar mãos de adultos e de bebês, balões de fala, palavras flutuando, móbile de berço, blocos de montar, livro ilustrado, chocalho, pegadas pequenas e estrelinhas de descoberta. O sol e a lua situam momentos da rotina, como acordar, tomar banho, comer e dormir.

Manter o traço e o grão da gravura autoral. Representar a diversidade de tons de pele, corpos e composições familiares. Sem mascote, ilustração plástica ou emoji como identidade.

### Movimento

Usar como referências pressão de 100–150 ms, seleção de 150–250 ms, transição de conteúdo de 200–350 ms, entrada da gravura de 400–800 ms e gesto contextual de 600–1400 ms. Reservar até 3000 ms para movimento ambiental discreto com finalidade clara. Priorizar um gesto por vez, sem bloquear ações, repetir ao rolar ou celebrar uma consulta. Com movimento reduzido, apresentar a composição estática imediatamente. Para confirmações, seguir os limites de celebração da seção 5.

## 3. Composição e componentes

Priorizar superfícies abertas, separadores discretos, espaçamento e tipografia antes de criar contêineres. Cards são úteis quando agrupam conteúdo independente, não como padrão universal. Cantos arredondados moderados e consistentes; sombras apenas quando comunicam elevação real. Uma ação principal por contexto; ações secundárias discretas e previsíveis. Usar componentes nativos ou acessíveis quando adequados. Definir tokens semânticos para cores, espaçamento, tipografia, raio, movimento e estados; evitar valores arbitrários espalhados no código.

## 4. Experiência central

Na versão Android local, a tela Hoje destaca uma atividade por vez. O menu da atividade reúne ajustes, explicação, registro direto e adiamento. A navegação inferior conecta Hoje, Explorar, Jornada e Perfil. Jardim e Histórico ficam em Jornada. Conta, lembretes e privacidade ficam em Perfil. Os dias com práticas confirmadas recebem uma folha, sem metas de sequência. As cenas de rotina usam acentos de sol, pêssego, azul e lilás sobre papel quente e permanecem estáticas quando a redução de movimento está ativa.

### Referência conceitual

Hoje apresenta uma ação clara e relevante. Explorar organiza a descoberta de atividades por faixa etária e momento da rotina. Cada gravura acompanha o título, a duração e os materiais em uma única área de toque. Jornada torna a progressão compreensível sem transformar o percurso em obrigação. Atividade reúne instruções curtas, duração, materiais, cuidados e alternativa. Detalhes, palavras-chave e pronúncia ficam acessíveis sob demanda. Jardim representa o percurso da criança. Família concentra configurações e direitos de privacidade. Nomes e navegação são conceitos, não layout aprovado.

O fluxo ideal é abrir, consultar as instruções necessárias, guardar o celular, vivenciar e registrar. Permitir retomar de onde parou. Não bloquear atividade por falta de material, perda de sequência ou ausência de foto. Áudios com controles explícitos e transcrição; nunca reprodução inesperada. Instruções críticas de segurança sempre visíveis, não escondidas em tooltip.

## 5. Gamificação e linguagem

Manter capítulos e metas flexíveis. Sem ranking, punição, vidas, sequência de dias (streak), contagem regressiva ou comparação entre crianças. Dias sem prática não geram cobrança nem fazem o jardim morrer. Cada prática confirmada, inclusive repetida, gera uma mudança visível e descrita em texto, mesmo após o florescimento. Não apresentar a evolução da planta como medida de habilidade.

Celebrar somente após a gravação bem-sucedida de uma vivência confirmada com a criança. Abrir, consultar ou ler a ficha nunca gera recompensa nem altera o progresso. A celebração deve ser proporcional, discreta no dia a dia e com destaque nos marcos e conclusões. Limitar a 1,6 s, sem som automático, excesso de confete, bloqueio da tela ou avanço automático. Manter sempre o resultado equivalente em texto. Com redução de movimento, omitir a animação ou mostrar a versão estática.

Tom próximo, claro, respeitoso, inclusivo e não culpabilizante. Preferir “Vamos experimentar?”, “No ritmo de vocês”, “Experiência vivida”. Evitar “Seu filho está atrasado”, “Não perca sua sequência”, “Garanta fluência” e promessas de inteligência. Explicar termos técnicos quando necessários. Usar traduções naturais, não literais.

### Tokens de movimento

O movimento comunica estado ou significado e nunca atrasa a tarefa. Usar durações de 140, 240, 360, 600 e 1200 ms e curvas `easeOut` e `easeOutBack`.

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

Antes de aprovar uma tela, verificar: objetivo claro em poucos segundos; hierarquia e ação principal; coerência com tokens e identidade; ausência de ornamentação genérica; legibilidade e acessibilidade; estados reais; utilidade fora da tela; respeito ao ritmo familiar. Revisar em dispositivos e tamanhos reais. Usar Figma ou referência aprovada como fonte visual quando disponível; não tratar mockups exploratórios como especificações finais. Registrar decisões duráveis no sistema abaixo.


## Caderno de campo no Android

Referência inspecionada em tamanho original, [A](caderno.png), SHA-256 iniciado por `bb0ca0c5`. As medidas abaixo orientam a implementação e a crítica. A aprovação visual cobre a direção. O responsável também aprovou os caminhos do [ensaio](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/ensaio.md) e da [mesa](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/mesa.md) ao retomar PM-02. Para PM-02 aplicar apenas o [recorte móvel](../product/product-roadmap.md) com fichas sintéticas. Manter a comparação L/G, a avaliação, as metas e o retorno após vários dias fora desta entrega.

### Tinta, papel e composição

| Token | Uso |
| --- | --- |
| `paper` e `onAction` · `#FAF5E8` | Fundo integral, texto e seta sobre a ação principal |
| `ink` e `focus` · `#26392D` | Corpo, nomes da lista e anel externo de foco |
| `action` · `#214635` | Marca, títulos, minutos em destaque, links, filete principal, seleção e fundo do botão |
| `accent` · `#8B4026` | Chamada editorial, motivo de incompatibilidade ou falha acompanhado de texto explícito |
| `rule` · `#C9CBB5` | Filetes decorativos de 1 dp entre alternativas. Usar `action` para limites essenciais |

Usar famílias do sistema Android via Flutter, sem incorporar os arquivos das fontes do estudo. Pares em sp para tamanho e altura de linha, sujeitos à escala do aparelho. Em `serif`, marca 18/24 peso 700, Hoje 32/38 itálico 400, título 46/50 regular, seção 23/29 e nome da alternativa 20/26 regulares. Em sans padrão, texto 16/22 peso 400, contexto e links 16/22 peso 600, metadados 15/20 peso 400 com duração 700, ação 18/24 peso 600. Preservar acentos e quebras naturais. Aumentar a altura da linha para acomodar a fonte efetiva quando necessário.

- **Ritmo em dp.** 4 entre título de linha e dados, 8 entre elementos relacionados, 12 no interior das linhas, 16 entre blocos de leitura, 20 no interior lateral do botão, 24 entre seções, 32 antes do encerramento. Coluna central de até 560 com margem mínima de 24. Uma superfície plana, sem sombra. Cabeçalho mínimo de 54 com marca à esquerda, fase à direita e filete inferior.
- **Gravura.** Em Hoje, reservar cerca de 150 de altura a 390 de largura após o cabeçalho. Estender até as bordas. Sol laranja à direita atrás da colina ocre, planos verdes sobrepostos, ramos laterais, aves pequenas e grão irregular estável restrito à gravura. Manter o céu de papel livre à esquerda para “Hoje” em texto real. Desenhar em camada decorativa isolada. Nas páginas de leitura, conservar a tipografia e o filete, liberando o espaço da paisagem para os cuidados.
- **Adaptação.** Abaixo de 360 de largura usar margens de 16. Em altura útil abaixo de 700 reduzir a gravura para cerca de 96, mantendo o horizonte. Se houver colisão, mover Hoje acima da imagem e empilhar marca e fase, disponibilidade e chamada, metadados, escolhas e links na ordem de leitura. Usar a medida efetiva do texto ampliado. Uma rolagem vertical em área segura, com espaço para teclado, sem rodapé fixo ou reticências.

### Controles e resposta

Usar controles Flutter com semântica nativa e estados de foco e toque. Uma ação principal de largura disponível, altura mínima 54 e raio 8, texto à esquerda, seta fina de avanço à direita. Setas de 20 a 24 dp, traço de 2, espelhadas conforme a direção. Voltar usa seta inversa e nome acessível. Omitir a seta decorativa da leitura e, se faltar espaço, do desenho. Ações secundárias são links sublinhados. Alternativas ocupam no mínimo 73 de altura com nome, duração em negrito, rotina e contagem em peso regular. Ler “Sem registro” quando faltar histórico.

| Estado | Resposta visual e acessível |
| --- | --- |
| Repouso e foco | Linha ou controle inteiro acionável, mínimo de 48 × 48 dp. Usar anel de 2 dp em tinta separado por 2 dp de papel. Ordem de teclado e de leitura acompanha a página. Tornar o foco visível após a rolagem. |
| Pressionado | Realçar o contorno e sublinhar o nome de imediato. No botão, usar fundo de tinta e manter o texto de papel. Restaurar ao soltar ou arrastar para fora. |
| Selecionado | Fase, tempo, dia e apoio usam escolhas nomeadas com marca de seleção, peso forte e estado selecionado anunciado. Rotinas simultâneas usam caixas de seleção. Permitir quebra entre opções. |
| Indisponível | Expor motivo junto à ação desativada, em tinta legível e com estado desativado na semântica. Manter a leitura da opção incompatível. Se faltarem cuidados ou instruções, substituir a orientação incompleta por explicação, troca e adiamento. |
| Espera e falha | Anunciar a espera uma vez em região dinâmica, sem deslocar a página. Preservar a escolha e oferecer “Tentar de novo” na falha. Sem rede, manter acesso às fichas locais válidas. Nenhuma permissão opcional condiciona a leitura. |
| Conclusão | Substituir o envio pelo resultado persistido, com foco no título do resumo e uma única leitura do resultado. Somente após gravar uma vivência confirmada, permitir a [celebração breve](#5-gamificação-e-linguagem). Manter o texto visível, sem avanço automático. |

Mudanças de estado e de página têm resposta imediata. Com redução de movimento, mostrar diretamente o estado final estático. Ao abrir uma página, focar o título. Ao fechar, recuperar o acionador e a posição. Ao trocar apoio, manter foco no controle e preservar os cuidados. Excluir a gravura da árvore semântica. Usar um único nome por linha e incluir o título no nome de “Ver atividade”.

### Continuidade da leitura

1. **Entrada e Hoje.** Identificar o ensaio entre adultos, a criança fictícia e o risco de perda dos dados ao apagar, desinstalar ou perder o aparelho. Após a fase manual, mostrar a sugestão, tempo disponível ajustável, nome, duração, rotina, materiais, cuidados e ação. Seguir com alternativas e saídas conforme A. Manter resumo e registro acessíveis sem abrir ficha.
2. **Troca e exploração.** Recalcular o motivo a cada mudança, inclusive na volta à escolha anterior. Sem opção compatível, retirar a gravura e o botão da sugestão. Explicar a condição ausente e permitir ajustar, explorar ou adiar. Com catálogo vazio, explicar a falta de fichas locais, permitir recarregar e preservar o acesso ao resumo. Em outra fase, identificar a visita e restaurar a origem ao voltar.
3. **Ficha e interrupção.** Exibir resumo, frase, tradução, supervisão, sinais de parada e alternativa em leitura linear. Os [três apoios](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/mesa.md#apoio-compartilhado) mudam a apresentação. Falha de áudio mantém transcrição e nova tentativa junto ao controle. Ao reabrir, oferecer retomar pelo nome, trocar ou cancelar. Adiar ou cancelar explica a preservação do progresso e permite nova escolha.
4. **Registro.** Mostrar nome, dia, pergunta explícita, confirmação e volta. Em “Registrando”, bloquear envio duplicado. Se o resultado for incerto, verificar o mesmo registro antes de tentar de novo. Mostrar práticas, repetições e capítulos em texto após sucesso. Uma nova experiência exige nova confirmação. Consultar ou reabrir preserva o total.

### Critérios de revisão móvel

- Exercitar fase manual, alteração do tempo, os três apoios com falha de áudio, retomada, confirmação duplicada e repetição legítima. Comparar a seleção cheia com o caso N sem sugestão. Distinguir catálogo vazio de falta de opção compatível.
- Durante carregamento, anunciar a espera uma vez. Em falha, preservar escolha e oferecer nova tentativa. Sem cuidado ou orientação completa, explicar a indisponibilidade e oferecer troca ou adiamento. Sem conexão, manter apenas o conteúdo local válido. Permissão opcional negada não bloqueia a leitura.
- Ao confirmar, anunciar “Registrando”, impedir reenvio simultâneo e devolver foco ao resumo no sucesso. Em falha incerta, verificar o resultado antes de tentar o mesmo registro. Não incrementar o resumo até confirmação. Fechar um detalhe devolve o foco ao acionador.
- Registrar dispositivo, revisão, tema e evidências antes e depois de correções. Conferir 320 e 390 de largura lógica, fonte padrão e 200%, nomes extensos, teclado, leitor de tela, contraste, foco, redução de movimento e áreas seguras. Manter cuidados completos em leitura linear, sem depender de cor, som ou gesto. Interromper se houver barreira aos cuidados ou progresso por consulta.

Direção A aprovada em 15/12/2026. A [prancha original](caderno.png) tem 390 × 844 unidades a 2×. A tipografia do estudo é provisória. Os [estudos e fontes](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/art.md) registram a procedência e os limites de uso. Não redistribuir fontes ou imagens de terceiros sem licença. A identidade candidata do PM-02.5 aguarda avaliação do responsável.

### Candidata PM-02.5

Manter as margens e o papel da direção A. Hoje usa título de 44 sp, chamada curta com o motivo da escolha e tempo ajustável à direita. A gravura de Brisa mantém o sol e as aves. Em Trama a lua e as estrelas remetem às histórias. Um filete terracota identifica o texto integral dos cuidados. Na ficha, exibir a expressão em itálico e orientar o adulto a guardar o celular.

A candidata permite resposta de seleção em 140 ms, entrada de 5 dp em 170 ms e abertura do ramo em 360 ms só após gravação confirmada. O resumo usa a versão estática. Com movimento reduzido, exibir os resultados diretamente. O ramo acompanha os registros e o texto informa o total exato.
