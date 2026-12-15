# Três leituras da mesma manhã

**PM-01 · [A — Caderno de campo](a.png) aprovada em 15/12/2026.** A [especificação Android](#caderno-de-campo-no-android) traduz A em escolhas locais reversíveis. [Decisão e pendências](README.md).

Compare a partir de duas perguntas. Qual atividade o guia sugere? Se a manhã mudou e resta apenas um minuto na despedida, onde você procuraria outra opção? Todas as pranchas mostram o instante **antes** da mudança, com a mesma [fase Brisa e os mesmos cuidados](mesa.md#b1). A avaliação de destaque usa exclusivamente a [mesa](mesa.md#hoje).

| [A · Caderno de campo](a.png) | [B · Índice de minutos](b.png) | [C · Cantiga](c.png) |
| --- | --- | --- |
| ![Paisagem de colinas, nome grande e alternativas em lista com minutos em negrito](a.png) | ![Faixas azul e amarela, minutos alinhados à esquerda e atividades à direita](b.png) | ![Duas aves, título centralizado e três escolhas lado a lado](c.png) |

Estudos estáticos originais para o adulto, desenhados por código com Pillow no Windows. Área de conteúdo de 390 × 844 unidades, PNG a 2×. Sem moldura, áreas de sistema ou comportamento real. Use os links dos títulos para examinar cada composição. A criança pode participar longe da tela.

## Como cada proposta orienta a escolha

**A · Caderno de campo.** A paisagem recortada abre uma página tranquila. A textura fica no desenho. O olho desce pelo mesmo eixo do nome aos cuidados, ao botão largo e às alternativas. O filete separa as linhas sem fechar a página em caixas. A duração em negrito no começo da segunda linha facilita comparar rotinas. Ao voltar da ficha, recuperar a linha de origem. Se o cenário empurrar a alternativa breve para longe, reduzir primeiro a altura da paisagem.

**B · Índice de minutos.** Um cartaz prático para uma decisão rápida. O sol e as ondas usam poucos traços. O tempo disponível fica no cabeçalho. Na faixa seguinte, o tempo estimado ocupa a mesma coluna das demais durações. Nome e ação compartilham o segundo eixo. Ler cuidados em toda a largura. Ao trocar, manter as colunas estáveis. Se o destaque amarelo parecer um alerta ou os minutos sugerirem prazo obrigatório, rever a faixa e o peso dos números. Sem relógio em movimento.

**C · Cantiga.** Uma abertura de livro com duas aves em diálogo, título em itálico e botão central. Os cuidados formam um parágrafo à esquerda. A curva separa o convite das três alternativas, que se leem da esquerda para a direita. Cada conjunto inteiro abre a ficha e recebe o foco na volta. A gravura não deve sugerir materiais nem virar mascote. Se as imagens atraírem mais atenção que as palavras, retirar as miniaturas.

## Parâmetros propostos

Valores na escala do estudo. As alturas são mínimas. O texto cresce e quebra livremente.

| Papel | A | B | C |
| --- | --- | --- | --- |
| Nome e seção | Georgia 46 e 23 | Trebuchet MS negrito 31 e 18 | Constantia itálica 48 e regular 24 |
| Cuidados e entrelinha | Segoe UI 16/22 | Trebuchet MS 17/21 | Calibri 18/22 |
| Alternativa e duração | Georgia 20 e Segoe UI negrito 15 | Trebuchet MS negrito 21 e numeral 30 | Calibri negrito 18 e regular 17 |
| Ritmo | Margem 24, linhas de 73 | Margem 24, coluna de 82, linhas de 74 | Margem de leitura 32, eixos a cada 125 |
| Botão principal | 342 × 54, raio 8 | 260 × 54, raio 2 | 216 × 56, raio 16 |
| Papel e tinta | `#FAF5E8` e `#26392D` | `#F7F9FF` e `#162E4E` | `#FFF9F4` e `#4E1738` |
| Destaque | Texto `#8B4026` | Fundo `#FFDD72` | Texto `#732148` sobre `#FFE7DD` |
| Ação principal e texto | `#214635` e papel | Tinta e papel | `#992948` e papel |
| Contraste de texto calculado | Corpo 11,31∶1, destaque 6,75∶1, botão 9,68∶1 | Corpo 13∶1, faixa 10,32∶1, botão 13∶1, minutos `#204AA5` 7,72∶1 | Corpo sobre rosa 11,79∶1, destaque 8,69∶1, botão 7,27∶1 |

Razões pela luminância relativa sRGB dos pares sólidos. Filetes e ilustrações dispensáveis para interpretação. O cálculo exclui suavização das bordas e não comprova acessibilidade em aparelho.

## Adaptação e recuperação

- **Base proposta.** Usar controles nativos do Flutter com semântica e tema, mantendo desenhos decorativos fora da ordem de leitura. Anunciar contexto, sugestão, nome, duração, rotina, materiais, cuidados, ação, alternativas com contagem, exploração e adiamento. Cada alternativa é uma única parada de foco. O nome acessível de “Ver atividade” inclui o título.
- **Foco e toque.** Contorno de 2 unidades na cor da tinta com espaço de 2 na cor do papel. Ao pressionar, sublinhar o rótulo e realçar o contorno. Reservar ao menos 48 dp no Android e 44 pt no iOS inclusive para os links. Respeitar áreas seguras, navegação de volta e ampliação da plataforma. Trocar conteúdo sem movimento, inclusive com redução ativa.
- **Denso.** Aos 320 de largura, com ampliação ou quando o texto não couber, empilhar destaque e disponibilidade em A, levar minutos para cima do nome em B e converter o trio de C em lista vertical. Recuo lateral de 16, botão em largura disponível, rodapé empilhado e rolagem vertical. Nunca cortar os cuidados nem colocá-los atrás de uma ação fixa.
- **Vazio.** Se nenhuma opção servir, remover a recomendação, sua arte e o botão correspondente. Mostrar o motivo, manter exploração, volta e adiamento. Na volta, restaurar a escolha anterior sem contabilizar consulta. Ao confirmar, anunciar o novo resumo uma vez. [Ensaio de mesa](ensaio.md) cobre os caminhos em papel.
- **Revisão pendente.** Renderizar os estados cheio e vazio na direção escolhida, a 100% e 200%, repetir com leitor de tela e verificar foco após interrupção, contraste efetivo, alvos e ausência de sobreposição. Os PNGs mostram somente a seleção cheia.

## Caderno de campo no Android

Referência inspecionada em tamanho original, [A](a.png), SHA-256 iniciado por `bb0ca0c5`. As medidas abaixo orientam a implementação e a crítica. A aprovação visual cobre a direção. O responsável também aprovou os caminhos do [ensaio](ensaio.md) e da [mesa](mesa.md) ao retomar PM-02. Para PM-02 aplicar apenas o [recorte móvel](../../product/product-roadmap.md) com fichas sintéticas. Manter a comparação L/G, a avaliação, as metas e o retorno após vários dias fora desta entrega.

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
| Repouso e foco | Linha ou controle inteiro acionável, mínimo de 48 × 48 dp. Aplicar o anel e o intervalo definidos acima. Ordem de teclado e de leitura acompanha a página. Tornar o foco visível após a rolagem. |
| Pressionado | Realçar o contorno e sublinhar o nome de imediato. No botão, usar fundo de tinta e manter o texto de papel. Restaurar ao soltar ou arrastar para fora. |
| Selecionado | Fase, tempo, dia e apoio usam escolhas nomeadas com marca de seleção, peso forte e estado selecionado anunciado. Rotinas simultâneas usam caixas de seleção. Permitir quebra entre opções. |
| Indisponível | Expor motivo junto à ação desativada, em tinta legível e com estado desativado na semântica. Manter a leitura da opção incompatível. Se faltarem cuidados ou instruções, substituir a orientação incompleta por explicação, troca e adiamento. |
| Espera e falha | Anunciar a espera uma vez em região dinâmica, sem deslocar a página. Preservar a escolha e oferecer “Tentar de novo” na falha. Sem rede, manter acesso às fichas locais válidas. Nenhuma permissão opcional condiciona a leitura. |
| Conclusão | Substituir o envio pelo resultado persistido, com foco no título do resumo e uma única leitura do resultado. Evitar avisos temporários, efeitos de recompensa e avanço automático. |

Mudanças de estado e de página são imediatas, sem movimento espacial, inclusive com redução de movimento. Ao abrir uma página, focar o título. Ao fechar, recuperar o acionador e a posição. Ao trocar apoio, manter foco no controle e preservar os cuidados. Excluir a gravura da árvore semântica. Usar um único nome por linha e incluir o título no nome de “Ver atividade”.

### Continuidade da leitura

1. **Entrada e Hoje.** Identificar o ensaio entre adultos, a criança fictícia e o risco de perda dos dados ao apagar, desinstalar ou perder o aparelho. Após a fase manual, mostrar a sugestão, tempo disponível ajustável, nome, duração, rotina, materiais, cuidados e ação. Seguir com alternativas e saídas conforme A. Manter resumo e registro acessíveis sem abrir ficha.
2. **Troca e exploração.** Recalcular o motivo a cada mudança, inclusive na volta à escolha anterior. Sem opção compatível, retirar a gravura e o botão da sugestão. Explicar a condição ausente e permitir ajustar, explorar ou adiar. Com catálogo vazio, explicar a falta de fichas locais, permitir recarregar e preservar o acesso ao resumo. Em outra fase, identificar a visita e restaurar a origem ao voltar.
3. **Ficha e interrupção.** Exibir resumo, frase, tradução, supervisão, sinais de parada e alternativa em leitura linear. Os [três apoios](mesa.md#apoio-compartilhado) mudam a apresentação. Falha de áudio mantém transcrição e nova tentativa junto ao controle. Ao reabrir, oferecer retomar pelo nome, trocar ou cancelar. Adiar ou cancelar explica a preservação do progresso e permite nova escolha.
4. **Registro.** Mostrar nome, dia, pergunta explícita, confirmação e volta. Em “Registrando”, bloquear envio duplicado. Se o resultado for incerto, verificar o mesmo registro antes de tentar de novo. Mostrar práticas, repetições e capítulos em texto após sucesso. Uma nova experiência exige nova confirmação. Consultar ou reabrir preserva o total.

Na galeria interna exercitar botão, linha, seleção e mensagens nos estados acima. Na [revisão Android](../../../methodology/design/visual-quality-assurance.md) comparar primeiro telas e estados, depois o percurso inteiro, incluindo B, T, N, I e R. Conferir 320 e 390 dp a 100% e 200%, nomes longos, teclado, leitor de tela, movimento reduzido, foco e contraste. Vincular capturas e retestes à revisão executada.

## Referências e limites

Consulta pública em 15/12/2026. As páginas e descrições públicas de imagens sustentam as observações abaixo. O acesso direto a várias imagens e páginas rasterizadas falhou. Não inferimos fontes exatas, contraste ou comportamento ao toque dos aplicativos. Os estudos originais acima são a referência visual inspecionável. Nenhuma licença de redistribuição de terceiros foi presumida. Manter somente os links.

| Fonte e responsável | Observação, limite e aplicação original |
| --- | --- |
| [Duolingo · redesenho da tela inicial](https://blog.duolingo.com/new-duolingo-home-screen-design/) | Um caminho organiza o próximo passo. A sequência linear poderia sugerir obrigação. Em A, uma ação vem antes de uma lista aberta, sem trilha bloqueada. |
| [Flo Health · apresentação do produto](https://flo.health/) e [fluxo ilustrado, p. 6](https://flo.health/media/10463/download/Flo%20Anonymous%20Mode%20overview.pdf?inline=1&v=1#page=6) | A página separa tarefas por situação e o fluxo distingue ação principal e opção de pular. É outro contexto de uso. B coloca disponibilidade junto à decisão e deixa Adiar explícito, sem linguagem clínica. |
| [Headspace · capa de guia corporativo](https://get.headspace.com/hubfs/Hidden%20Costs%20Guide_2023.pdf#page=1) | Uma pequena figura introduz humor em uma composição abstrata. Uma capa não demonstra usabilidade. C faz o diálogo aparecer no gesto de duas aves, sem personagem de marca ou informação essencial no desenho. |
| [Lovevery · apresentação dos kits](https://lovevery.com/) | A organização por fase associa objetos físicos a um guia de uso. A vitrine comercial não determina prontidão. A aproxima o momento do dia e os materiais do nome, deixando explícito que nada é necessário. |

Textos rasterizados com fontes locais do Windows conforme a [orientação da Microsoft sobre arquivos gráficos](https://learn.microsoft.com/en-us/typography/fonts/font-faq). Nenhuma fonte incorporada ou distribuída. Para o aplicativo, confirmar licenças próprias ou selecionar equivalentes autorizadas e repetir medições com acentos, textos longos e tamanhos ampliados. Marca e escolhas tipográficas continuam provisórias.
