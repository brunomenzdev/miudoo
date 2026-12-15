# PM-01 · Quando só sobra um minuto

**Direção visual aprovada pelo responsável pelo produto em 15/12/2026 · [A — Caderno de campo](a.png).** B e C ficam como referências da comparação.

O adulto planejou uma atividade ao acordar. A rotina mudou e agora só há tempo para uma despedida. Em cada estudo, localize a opção de um minuto, confira se já houve prática e encontre a saída para adiar caso ninguém vá sair.

| [A · Caderno de campo](a.png) | [B · Índice de minutos](b.png) | [C · Cantiga](c.png) |
| --- | --- | --- |
| ![Paisagem em gravura, título editorial e alternativas em lista](a.png) | ![Sol geométrico, sugestão em amarelo e minutos alinhados em coluna](b.png) | ![Duas aves em diálogo e três opções ilustradas lado a lado](c.png) |

**Por que A foi recomendada.** A paisagem situa o despertar, o título dá prioridade à atividade e a lista separa o tempo da contagem de práticas sem exigir decifrar símbolos. O custo é a altura da paisagem. Em tela curta, reduzir a ilustração antes de afastar as alternativas. B é a escolha mais direta se comparar minutos for o fator decisivo, com o risco de parecer uma agenda. C aproxima visualmente adulto e criança, mas seus três títulos lado a lado deixam menos espaço para ampliação e tradução. A recomendação é uma avaliação de design. A preferência dos responsáveis continua desconhecida.

[Estudos, fontes e especificações propostas](art.md) · [Escolha livre e com destaque, oito fichas](mesa.md) · [Fluxos, cenários e recuperação](ensaio.md)

## O que mudou na crítica independente

O diretor de arte produziu três estudos de seleção guiada com os mesmos textos, fase, disponibilidade, prática anterior e alternativas. O revisor visual inspecionou cada PNG original e sua revisão na mesma condição. Prefixos SHA-256 identificam os estados. São desenhos de 780 × 1688 px para 390 × 844 unidades. Nenhum deles representa uma captura Android.

| Estudo | Achado e impacto | Correção confirmada na segunda inspeção |
| --- | --- | --- |
| A · 07395122 → bb0ca0c5 | Na lista inferior, tempo e contagem tinham o mesmo peso. Impacto moderado na troca. | Minutos em negrito no mesmo eixo. “1 min” se distingue de “1 prática”. |
| B · 61566e6b → 43276025 | “Hoje” dominava a abertura e disputava atenção com a disponibilidade. Impacto médio. | Título menor e disponibilidade em negrito. A coluna de tempos permanece alinhada. |
| C · 96107b99 → 2f90ecb5 | O cuidado centralizado isolava a última palavra. Impacto médio. A pipa em “Até logo” sugeria um material inexistente. Impacto baixo. | Cuidado à esquerda com “demonstrar desconforto” na mesma linha. Ave em voo na terceira opção. |

O revisor também recomenda A. Sem regressão aparente nestas imagens. A [avaliação visual em dispositivo](../../../methodology/design/visual-quality-assurance.md) permanece sem pontuação.

## Evidência do ensaio interno

Em 15/12, a revisão independente de qualidade percorreu os [cinco casos](ensaio.md) em papel digital, com restauração de H para cada caso e versão. A apresentação inicial permitia ler uma justificativa antiga ao voltar a B1 e sugerir uma despedida inexistente em N. A nota do adulto também era apresentada como preferência dos dois. Interrompemos a interpretação dos resultados e corrigimos as falas. A mesa agora confere as condições inclusive nos links, cobre a contagem da outra fase e atribui a nota ao adulto. Em H, a dificuldade percebida passou de difícil para moderada para testar repetição direta dentro de PR-17. A variante difícil exigiria priorizar simplificação.

Reteste integral dos documentos `mesa.md` e `ensaio.md` (objetos Git `9949bc46` e `63930232`). Cada célula mostra o que foi possível fazer na mesa, seguido do total de práticas. As expectativas estão no roteiro. Uma conferência adicional das oito linhas confirmou igualdade após remover o destaque, duração, rotina e presença de cuidados nas fichas.

| Caso | L primeiro | G depois | G primeiro | L depois |
| --- | --- | --- | --- | --- |
| B | B1 → B3 → B1 · 1 | mesmo percurso · 1 | B1 → B3 → B1 · 1 | mesmo percurso · 1 |
| T | T1 → T3 → T1 · 1 | mesmo percurso · 1 | T1 → T3 → T1 · 1 | mesmo percurso · 1 |
| N | T3 sem interesse → voltar → adiar · 1 | sem sugestão → adiar · 1 | sem sugestão → adiar · 1 | T3 sem interesse → voltar → adiar · 1 |
| I | T1 → retomar sem áudio → T3 → cancelar · 1 | mesmo percurso · 1 | T1 → retomar sem áudio → T3 → cancelar · 1 | mesmo percurso · 1 |
| R | B3 → confirmar → reenviar → reabrir · 2 | mesmo percurso · 2 | B3 → confirmar → reenviar → reabrir · 2 | mesmo percurso · 2 |

Nas 20 passagens do reteste, B e T mantiveram o limite de um minuto na volta. Em N, explorar T3 revelou a condição ausente em ambas as versões. Em I, o texto permitiu continuar e a realização ficou desconhecida. Apenas R mudou o resumo para duas práticas e uma repetição. O capítulo Ao acordar continuou pendente. Em todos os casos, um de dois capítulos ficou completo.

Essa simulação verifica a coerência das escolhas disponíveis e da contagem manual. Permanecem sem evidência a compreensão por participantes, AV-01, a persistência, o funcionamento offline e a prevenção de duplicidade em software. Qualquer estudo com participantes depende de autorização própria.

## Decisões para avançar

1. **Produto** · Aprovar ou pedir revisão dos caminhos de troca, exploração, adiamento, retorno e confirmação, incluindo o aviso ao reabrir uma opção incompatível. A dupla L/G serve apenas à comparação. A orientação diária aprovada mantém uma sugestão principal quando disponível.
2. **Design** · [Sistema Android de A](art.md). A crítica independente pediu um ajuste de tempo reconhecível, a contagem ao destacar uma repetição e acesso ao adiamento junto da explicação no caso N. A marca permanece provisória.
3. **Arquitetura e execução** · Missão interna PM-02 autorizada em 15/12/2026. O [plano](../../engineering/implementation-plan.md) registra Pixel_9 e as escolhas locais reversíveis. O escopo continua local, sem conta, com uma criança fictícia, sem barreira por uso e com aviso sobre perda de dados locais (CA-07/08).

### Critérios para a primeira revisão móvel

- Exercitar fase manual, alteração do tempo, os três apoios com falha de áudio, retomada, confirmação duplicada e repetição legítima. Comparar a seleção cheia com o caso N sem sugestão. Distinguir catálogo vazio de falta de opção compatível.
- Durante carregamento, anunciar a espera uma vez. Em falha, preservar escolha e oferecer nova tentativa. Sem cuidado ou orientação completa, explicar a indisponibilidade e oferecer troca ou adiamento. Sem conexão, manter apenas o conteúdo local válido. Permissão opcional negada não bloqueia a leitura.
- Ao confirmar, anunciar “Registrando”, impedir reenvio simultâneo e devolver foco ao resumo no sucesso. Em falha incerta, verificar o resultado antes de tentar o mesmo registro. Não incrementar o resumo até confirmação. Fechar um detalhe devolve o foco ao acionador.
- Registrar dispositivo, revisão, tema e evidências antes e depois de correções. Conferir 320 e 390 de largura lógica, fonte padrão e 200%, nomes extensos, teclado, leitor de tela, contraste, foco, redução de movimento e áreas seguras. Manter cuidados completos em leitura linear, sem depender de cor, som ou gesto. Interromper se houver barreira aos cuidados ou progresso por consulta.
