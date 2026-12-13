# Miudoo English — definição de escopo

Rascunho de 12/12/2026 · Orientação diária, onboarding e conteúdo definidos com ressalvas de privacidade e revisão editorial · MVP como um todo e pesquisa sem aprovação

## Qual decisão o adulto precisa conseguir tomar?

Um responsável brasileiro com inglês intermediário ou certa fluência, com criança de 6 meses a 3 anos, quer escolher o que fazer hoje e saber como continuar se a rotina mudar. A [descoberta](product-discovery.md) registra as decisões sobre público, liberdade de escolha, preparação, prática e retomada. A [visão](product-vision.md#5-modelo-educacional) situa o valor na experiência em família.

**Resultado proposto para a primeira avaliação.** O adulto consegue adaptar o plano sem ajuda, explicar por que a nova escolha cabe na rotina e reconhecer quando deve adiar a prática. Essa avaliação termina na decisão do adulto. A realização em família e a continuidade ao longo dos dias exigem evidência própria.

## Onboarding e primeira recomendação

**Direção aprovada em 12/12/2026.** O responsável pelo produto aprovou o primeiro acesso com as condições abaixo. A validação de privacidade precede qualquer coleta real.

| Momento | Comportamento |
| --- | --- |
| Entrada | Explicar brevemente o papel do adulto. Permitir experimentar a primeira atividade sem conta, cobrança ou permissões antecipadas. Pedir permissões apenas ao usar o recurso correspondente. |
| Perfil da criança | Começar com uma criança. Exigir o nome para personalizar a experiência. Dispensar foto, gênero, nome do responsável e parentesco. Deixar outros perfis e convites para decisão sobre a conta familiar. |
| Nascimento | Preferir dia, mês e ano se a necessidade do dia for demonstrada e a revisão de privacidade permitir. Caso contrário, usar mês e ano. Rejeitar valores impossíveis ou futuros. Se o adulto pular a data, permitir escolher a fase manualmente e explorar o catálogo. |
| Inglês do adulto | Autodeclaração opcional com três modalidades de apoio — passo a passo, expressões para a rotina ou orientação direta. Permitir começar sem teste ou exercícios obrigatórios. |
| Disponibilidade diária | Considerar o tempo disponível ao selecionar a duração da atividade sugerida. Permitir ajustar a preferência. Manter uma sugestão principal por vez. |
| Primeira sugestão | Sem histórico, sugerir automaticamente uma jornada da fase e uma atividade inicial revisada, curta e de preferência sem materiais especiais. Adaptar a preparação ao adulto. Mostrar duração, cuidados e alternativa. Permitir consultar a justificativa, trocar ou explorar. |
| Após o primeiro treino | Convidar o adulto a definir a meta semanal. Se pular, aplicar uma meta padrão editável. A frequência semanal e o tempo disponível por dia são preferências distintas. |
| Personalização posterior | Usar histórico e avaliações para ajustar sugestões e identificar preferências. Dispensar perguntas iniciais sobre exposição anterior, interesses e objetivos. Permitir configurar rotinas depois. Oferecer notificações após a primeira experiência de valor e perguntar o horário ao configurar lembretes. |
| Continuidade | Retomar um cadastro interrompido e permitir editar as informações. Atualizar a fase pela idade, preservando o progresso e o acesso à jornada anterior. |
| Cobertura | Aceitar crianças desde o nascimento, inclusive abaixo de 6 meses e acima de 3 anos. A prioridade de 6 meses a 3 anos orienta o catálogo. Expandir a cobertura progressivamente para todas as idades. Se faltar conteúdo revisado para uma fase, explicar a lacuna e permitir exploração livre sem presumir adequação. |

**Privacidade.** Explicar a finalidade dos dados junto aos campos, com detalhes acessíveis. Priorizar armazenamento local antes da conta, permitir correção e remoção e excluir dados pessoais infantis da telemetria. Lembretes e promoções de aniversário são possibilidades futuras sujeitas a decisão própria. Antes de coletar dados reais, o responsável pelo produto deve revisar com apoio qualificado a necessidade de exigir o nome, a precisão da data, a base legal, o melhor interesse, o acesso, a retenção e a exclusão. Consultar os arts. 6º, 9º e 14 da [LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm) e o [Enunciado CD/ANPD nº 1](https://bibliotecadigital.mj.gov.br/bitstream/1/10215/2/Enunciado_ANPD_2023_1.html).

**Propostas operacionais ainda abertas.** Agrupar nome de uso (aceitar apelido) e nascimento em um passo, seguido do inglês do adulto. Oferecer ajuste opcional de tempo junto à primeira sugestão. Sem resposta, começar com uma atividade curta. Usar o primeiro registro de experiência em família como gatilho para oferecer a meta semanal, inclusive quando o adulto dispensar a preparação, e propor dois dias por semana por padrão, como no [protótipo](../../src/miudoo_english/lib/state/prototype_state.dart). Se só houver mês e ano, evitar presumir o dia em transições de fase.

**Exemplos de aceitação com dados fictícios.** Verificar nome ausente, data inválida, escolha manual da fase, saída e retomada do cadastro, acesso sem conta e alteração do tempo disponível. Comparar duas atividades adequadas de durações diferentes e conferir se a sugestão cabe no tempo informado. Após o primeiro treino, verificar tanto a escolha de uma meta quanto a aplicação do padrão ao pular. Testar idades fora da faixa prioritária com e sem conteúdo compatível e mudança de fase sem perda de progresso.

## Orientação diária confirmada

Em 12/12/2026, o responsável pelo produto definiu **uma recomendação principal por vez**. O guia deve fazer o trabalho de comparar as opções e destacar a atividade que considera mais adequada para aquele momento. Seguir a sugestão deve ser o caminho de menor esforço.

Qualquer uma das quatro ações pode ser a recomendação principal ou uma escolha livre do adulto. O guia pode sugerir aprender uma nova lição, realizar uma experiência já preparada, repetir uma experiência anterior ou revisar um conteúdo aprendido.

O guia apresenta **“Próxima atividade sugerida”** e o nome da atividade. Pode dispensar o rótulo da categoria. Ao começar, o adulto precisa entender o que fazer e distinguir preparação de prática em família.

Repetir uma atividade faz parte do avanço na jornada. Ao selecionar a próxima sugestão, o guia deve evitar repetir a mesma atividade em dias consecutivos ou indicar algo muito distante do perfil da família. O adulto continua livre para repetir por conta própria, explorar outras fases, trocar ou adiar sem perder progresso.

**Hipótese de diferenciação.** Combinar a análise da fase, do histórico e das avaliações opcionais do adulto com critérios pedagógicos revisados pode tornar a sugestão mais útil e reduzir o esforço de escolha. A qualidade dessa seleção ainda precisa ser avaliada. Os dados mínimos, as regras de prioridade e o tratamento da falta de histórico permanecem em aberto.

## Reavaliação e retorno

Em 12/12/2026, o responsável pelo produto decidiu que o guia reavalia a recomendação conforme o histórico, as interações e o tempo decorrido. Pode manter ou substituir a atividade.

O responsável aprovou a contagem por **dias de calendário desde o último acesso**. A ausência de registro de prática, por si só, não indica inatividade no aplicativo.

| Intervalo | Comportamento aprovado |
| --- | --- |
| Mesmo dia | Reavaliar a sugestão conforme as interações, sem perguntar sobre ontem. |
| Dia seguinte | Se houve uma atividade sugerida ontem e a realização ainda é desconhecida, perguntar sobre ela antes da próxima recomendação e considerar a resposta. Nos demais casos, apresentar a sugestão diretamente. |
| 2 a 6 dias | Gerar uma nova recomendação automaticamente, sem perguntar sobre atividades anteriores. |
| 7 dias ou mais | Oferecer as [três opções de retomada](product-discovery.md#como-o-adulto-avança) sem pedir confirmações anteriores. Preservar as conquistas. |

**Respostas aprovadas para o dia seguinte.** O exemplo considera uma experiência em família.

- **Sim, realizamos.** Registrar a realização no dia anterior e oferecer a avaliação opcional.
- **Não realizamos.** Considerar a resposta ao reavaliar a próxima sugestão, sem registrar uma realização.
- **Pular.** Manter a realização desconhecida e apresentar a próxima sugestão. Não repetir a pergunta naquele dia.

**Exemplos de verificação.** Se o último acesso foi na segunda à noite, voltar na terça de manhã já conta como dia seguinte. Sem acessos intermediários, voltar na quarta ou no domingo corresponde a 2 ou 6 dias e leva diretamente à sugestão. Na segunda seguinte, completam-se 7 dias e o guia oferece a retomada.

## Avaliação da atividade

Em 12/12/2026, o responsável pelo produto definiu dois critérios com três respostas independentes na avaliação breve de uma experiência em família. A avaliação detalhada é opcional. Confirmar a realização continua independente de avaliar.

- **Nota da atividade.** Uma nota geral de 1 a 5 que considera quanto a atividade foi útil, divertida e fácil de aplicar na rotina.
- **Dificuldade percebida.** O adulto responde separadamente sobre a dificuldade que sentiu ao conduzir a atividade e a que percebeu para a criança ao participar. Essa percepção se refere àquela ocasião e não mede habilidade, desenvolvimento ou proficiência infantil.

**Escala de dificuldade aprovada.** As duas perguntas usam os mesmos cinco níveis textuais, sem estrelas, nesta ordem — Muito fácil, Fácil, Moderada, Difícil e Muito difícil. A apresentação visual das três respostas fica para a etapa de Design.

**Proposta para validar.** Permitir indicar “Não consegui perceber” na pergunta sobre a participação da criança, sem atribuir um nível de dificuldade. Em estudo individual, perguntar apenas sobre a experiência do adulto. Na avaliação detalhada, permitir comentar separadamente utilidade, diversão e facilidade de aplicação. O formato do detalhamento e os dados a guardar permanecem em aberto.

## Jornada proposta e critérios de aceitação

Considere um histórico fictício com uma experiência avaliada e outra lição já preparada. O adulto abre o guia para decidir o que fazer no tempo disponível.

| Situação | O que o adulto precisa conseguir fazer | Como verificar |
| --- | --- | --- |
| O adulto volta no mesmo dia ou já confirmou a atividade de ontem | Acessar a recomendação diretamente. | O guia não pergunta de novo sobre uma realização conhecida nem duplica registros. |
| O adulto volta no dia seguinte e a realização é desconhecida | Responder uma vez, antes da próxima sugestão, sem precisar escrever. | Confirmar registra a ação correspondente ao dia anterior. Confirmar estudo ou revisão não registra uma experiência com a criança. Uma resposta negativa ou a opção de pular não cria uma realização. Pular mantém o resultado desconhecido. |
| O adulto escolhe “Pular” de manhã e reabre o guia à tarde | Acessar a sugestão diretamente. | A pergunta sobre ontem não reaparece e o guia não presume uma resposta negativa. |
| O adulto retorna após pausa prolongada | Escolher como retomar sem responder sobre atividades anteriores. | A escolha orienta a próxima sugestão e preserva as conquistas. |
| O guia apresenta a sugestão | Identificar uma única ação recomendada e começar por ela. | Consegue iniciar sem comparar opções, preencher uma avaliação ou escolher antes um tipo de tarefa. |
| O adulto prefere outra ação | Escolher livremente entre as quatro possibilidades quando houver conteúdo e histórico correspondentes. | Em cada caso, chega à ação desejada sem concluir a sugestão, justificar a troca ou perder progresso. |
| O histórico favorece ações diferentes | Reconhecer o próximo passo pelo nome e pelas instruções da atividade. | Em quatro cenários fictícios, um para cada ação, a sugestão leva ao passo correspondente sem exigir que o adulto escolha uma categoria. |
| A atividade de ontem foi bem avaliada | Receber outra sugestão quando houver alternativa igualmente adequada. | O guia varia a sugestão e o adulto ainda pode repetir a atividade de ontem por iniciativa própria. |
| Uma opção está muito distante do perfil | Receber a alternativa compatível com o perfil fictício, conforme critérios previamente revisados. | A opção distante permanece acessível para exploração com as orientações de prontidão e cuidados. |
| A sugestão cabe no dia | Consultar o que dizer e fazer, duração, materiais, alternativa e cuidados. | Explica por que a atividade cabe na rotina e o que precisa conferir antes de guardar o celular. A preparação por si só deixa o registro de prática inalterado. |
| O tempo disponível diminuiu | Encontrar uma opção mais breve na mesma fase quando houver uma disponível. | Inicia outra preparação sem perder a anterior e explica por que a alternativa cabe no tempo restante. |
| O adulto quer explorar outra fase | Abrir uma lição de fase anterior ou posterior e iniciar a preparação. | Localiza os critérios de prontidão, supervisão e interrupção, distingue acesso de adequação e consegue voltar à jornada de origem. |
| Nenhuma opção serve | Adiar ou cancelar a escolha de hoje. | Ao voltar, encontra o progresso anterior, sem prática inventada, perda de conquista ou obrigação de compensar o dia. |
| A preparação foi interrompida | Continuar de onde parou ou escolher outra lição. | Distingue a parte em andamento da concluída. Um intervalo sem registro não permite concluir se houve prática. |
| A experiência aconteceu em outro momento | Confirmar a realização sem escrever ou avaliar. | Só a confirmação explícita acrescenta a experiência ao histórico. Nova preparação da mesma lição não conta como repetição vivida. |
| O adulto avalia uma experiência | Escolher uma nota de 1 a 5 e responder às duas perguntas de dificuldade sem abrir o detalhamento. | É possível dar nota 5, indicar que foi fácil conduzir a atividade e que participar pareceu difícil para a criança. Alterar uma resposta preserva as demais. Uma resposta ausente não recebe nota nem dificuldade presumida. |
| O adulto abre a avaliação detalhada e desiste | Voltar sem perder a confirmação da prática. | A experiência continua registrada uma única vez. |

**Percurso de sucesso.** O guia sugere uma experiência que o adulto avaliou bem há alguns dias. Ele confere as condições e deixa a confirmação para depois. Ao confirmar uma nova prática na simulação, vê as duas realizações no histórico e reconhece a repetição como parte do percurso.

**Percurso de recuperação.** A rotina prevista foi cancelada. O adulto encontra uma alternativa de outra fase, mas uma condição necessária não está presente. Ele decide adiar e volta à lição original. Essa decisão preserva a autonomia e os cuidados. Avaliar separadamente se conseguiu encontrar uma alternativa viável quando ela existia.

## Cobertura inicial confirmada

Em 12/12/2026, o responsável pelo produto priorizou **jornadas curtas por fase** para comparar escolhas e permitir a exploração de outras fases desde o início. Essa cobertura oferece menos oportunidades de observar a continuidade ao longo de vários dias em cada fase. As divisões etárias, a frequência e o volume de conteúdo permanecem em aberto.

## Conteúdo e experiência educacional

**Bloco aprovado em 12/12/2026 com ajustes nos itens 07 e 08.** O objetivo educacional é a aprendizagem da criança na experiência em família. O adulto conduz a prática e pode consultar a orientação na própria atividade, conforme o [modelo educacional](product-vision.md#5-modelo-educacional).

| ID | Recomendação de escopo |
| --- | --- |
| 01 | Organizar cada jornada em capítulos por situação cotidiana. Associar cada lição a uma experiência principal com objetivo educacional e orientação prática para o adulto. Permitir que a mesma lição seja revisada ou praticada várias vezes. |
| 02 | Para avaliar a estrutura, usar duas fases fictícias com uma jornada por fase, dois capítulos por jornada e duas lições por capítulo. Incluir em cada fase uma alternativa mais curta em outra rotina. As oito lições simuladas não definem o volume de lançamento. |
| 03 | Sugerir uma sequência editorial e explicar quando uma preparação anterior ajuda. Permitir começar outra lição, retomar a anterior ou explorar outra fase sem perder progresso. |
| 04 | Ao abrir a atividade, mostrar objetivo, duração do preparo e da prática separadamente, materiais, condições de participação e alternativa. Manter supervisão, cuidados e sinais para interromper visíveis mesmo no caminho direto. |
| 05 | Usar uma base comum de conteúdo com três formas de apoio. Oferecer tradução e ensaio guiado, expressões com um diálogo curto ou acesso direto à orientação prática. Permitir mudar o apoio em cada lição. |
| 06 | Incluir uma frase central em inglês, tradução natural em pt-BR e exemplo de uso. Acrescentar variações quando úteis. Oferecer áudio de referência da frase, acionado pelo adulto, com texto disponível mesmo se o áudio falhar. |
| 07 | Toda lição ou exercício é opcional. A própria atividade reúne a preparação de que o adulto pode precisar. Exercícios separados para o adulto ficam fora das prioridades iniciais. |
| 08 | Permitir ir direto à prática em qualquer modalidade de apoio, sem abrir ou concluir uma lição, responder a exercícios ou confirmar preparo. Quem optar por se preparar pode interromper e retomar a consulta. |
| 09 | Permitir confirmar uma experiência já realizada mesmo sem concluir o treino no aplicativo. Registrar a prática separadamente, sem atribuir estudo, acertos ou avaliação. Uma nova repetição exige nova confirmação. |
| 10 | Antes de guardar o celular, resumir o que dizer, o que fazer e quando parar. Oferecer uma alternativa revisada ou a opção de adiar. A criança pode participar sem falar, repetir, olhar a tela ou cumprir uma tarefa. |
| 11 | Na retomada, distinguir revisão do adulto de repetição em família. Reabrir o resumo para quem já se preparou. Usar a frequência definida na revisão de cada atividade, respeitando a orientação de evitar sugestões iguais em dias consecutivos. |
| 12 | Apresentar uma justificativa curta e deixar aprofundamento, referências e revisão acessíveis em “Por que esta atividade?”. Preservar instruções essenciais fora dessa seção. |
| 13 | Seguir a [governança editorial](product-vision.md#11-conteúdo-e-governança-editorial). Exigir aprovação humana qualificada para a fase e o inglês antes de uso em família. Começar com revisão manual documentada. Permitir sinalizar, corrigir e retirar conteúdo sem apagar o histórico. Publicar versões independentemente de atualizações do aplicativo. |
| 14 | Adiar avaliação automática de pronúncia, gravação de voz, vídeos, impressos, conversação com IA, geração de atividades em tempo real, marketplace e exercícios avançados de frases e diálogos. Reavaliar se houver dificuldade observada que o texto, o áudio e o ensaio opcional não resolvam. |

**Verificação proposta com adultos e cenários fictícios.** Em cada modalidade, o adulto acessa a orientação prática e os cuidados sem passar por uma lição. Ao voltar, registra a experiência uma vez, sem confirmação de preparo nem crédito por estudo. Se apenas consultar o conteúdo, o histórico de práticas permanece inalterado. Em outro cenário, o áudio falha e a rotina muda. O adulto usa o texto e escolhe a alternativa mais curta ou adia sem perder o preparo. Conferir também que uma lição retirada deixa de ser sugerida e seu histórico permanece.

**Decisões reservadas à revisão editorial.** O responsável pelo produto deve designar revisores para fundamentar faixas, prontidão, materiais, método e frequência de cada atividade. O volume do catálogo para uso real depende da capacidade de autoria e revisão. A aprovação deste bloco não autoriza pesquisa, publicação ou uso em família.

## Limites propostos

- Comparar o mesmo catálogo com e sem destaque para a sugestão. Sem escolha livre, não se observa autonomia. Sem histórico e avaliação simulados, não se testa a contribuição desses sinais. Sem uma mudança de planos, só se observa a primeira escolha.
- Manter instruções essenciais acessíveis em pt-BR, inclusive com texto ampliado e leitor de tela, sem depender de áudio ou cor. Aplicar os [princípios de design](../design/design-principles.md).
- Para esta comparação, dispensar contas, dados reais, cobrança, notificações, jardim e histórico detalhado. Reavaliar esses recursos quando a pergunta envolver uso compartilhado, compra ou retorno ao longo do tempo. Manter visível o suficiente para distinguir preparação e prática.
- Usar apenas situações simuladas entre adultos. O responsável pelo produto precisa autorizar qualquer contato e coleta. Antes de uso em família, cabe a ele designar revisão humana qualificada do conteúdo e decidir os dados mínimos e sua proteção.

## Como decidir se a orientação ajuda

Aplicar, se autorizado, o [protocolo exploratório da descoberta](product-discovery.md#experimento-proposto-para-decisão), incluindo sua regra de decisão. A linha de base é desconhecida. Na mesma sessão, contar cada adulto uma vez por versão e comparar os resultados da mesma pessoa. Registrar separadamente sucesso em ambas, só com sugestão, só com catálogo ou em nenhuma. Comparações incompletas ficam identificadas à parte. Sem os cinco pares, manter a decisão em aberto.

Para observar o esforço, comparar quantas opções o adulto precisa consultar antes de iniciar e se precisa de ajuda. Aceitar a sugestão por si só não demonstra que ela era adequada. Usar uma situação com alternativa viável na mesma fase para medir adaptação. Em cenário separado sem opção adequada, verificar se a pessoa consegue adiar. Interromper a avaliação se a apresentação induzir a ignorar cuidados ou impedir acesso. Corrigir e repetir antes de interpretar o resultado.

O responsável pelo produto ainda precisa decidir inclusões, exclusões e critérios de sucesso do MVP. O teste de escolha não estabelece a meta de experiências semanais, demanda ou disposição a pagar.
