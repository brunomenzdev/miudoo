# Comercial e avaliação — requisitos

> Origem: dividido de `docs/product/mvp-scope.md` (escopo fechado em 14/12/2026) na limpeza de documentação de 23/12/2026, preservando IDs e texto dos requisitos. O que entra na v1.0 é definido em [scope-v1.md](../scope-v1.md); requisitos fora da v1.0 permanecem registrados aqui como desenho futuro, sem autorizar implementação, coleta ou venda.

## Monetização, assinatura e acesso comercial

**Bloco definido em 12/12/2026.** O responsável pelo produto aprovou MO-04 e MO-05 (opção A) e MO-06 (opção B). MO-01 a MO-03 foram registradas por delegação. A [assinatura familiar](../product.md) é a oferta escolhida para avaliação. [Compra e renovação](../product.md#hipóteses-abertas) precisam de evidências próprias. A [cobrança no MVP](#cobrança-no-mvp) foi aprovada em 14/12/2026.

| ID | Regra operacional |
| --- | --- |
| MO-01 | Preservar a primeira experiência sem conta ou cobrança e o uso local de CA-07 a CA-09. Identificar conteúdo pago antes da escolha. Recomendar apenas atividades disponíveis conforme PR-06. Ao encontrar uma restrição, oferecer alternativa gratuita adequada quando houver. Nunca interromper instruções ou cuidados com uma oferta. |
| MO-02 | Vincular o benefício à família selecionada. Antes da contratação, mostrar família, cobertura, preço total, período, renovação e condições de cancelamento. Sinalizar assinatura já ativa. Identificar quem gerencia a cobrança e como restaurar a compra. Pagar ou restaurar não concede acesso a crianças nem altera papéis. |
| MO-03 | Distinguir cancelamento da renovação, falha de pagamento e fim do acesso. Informar a situação, vigência e como regularizar ou restaurar. Se o estado estiver incerto, permitir nova consulta sem induzir outra compra. Ao fim da vigência, manter o acesso gratuito, o progresso, o jardim e as conquistas. Preservar CA-40 e PD-26 a PD-35. |

| ID | Decisão aprovada |
| --- | --- |
| MO-04 | Oferecer uma jornada curta completa gratuita por fase coberta, com recomendação, registro e repetições ilimitadas. A assinatura libera o catálogo completo de inglês. |
| MO-05 | Incluir múltiplas crianças, múltiplos responsáveis e sincronização no gratuito, mediante conta. Compartilhar os benefícios da assinatura com todos os participantes autorizados daquela família, sem cobrança por pessoa. |
| MO-06 | Ao fim da vigência, manter o histórico cronológico completo, inclusive os registros de atividades pagas, e permitir praticar e registrar atividades gratuitas. Reabrir conteúdo pago exige assinatura vigente, mesmo após prática anterior. Filtros avançados e estatísticas detalhadas também exigem assinatura. Preservar MO-03. |

**Motivos da escolha.** Em MO-05, o responsável pelo produto considerou limitar o gratuito a um adulto e uma criança. Preferiu permitir que mais responsáveis instalem o aplicativo em seus celulares e que a família possa experimentá-lo mais vezes com diferentes crianças. Em MO-06, identificou o risco de que o acesso permanente às atividades pagas já praticadas permita acumular um catálogo amplo e reduza o incentivo à renovação. Os efeitos sobre uso e renovação ainda precisam de validação.

A oferta inicial segue CB-05 e CA-04. Antes de cobrar, validar preço, condições de contratação, recuperação de compra e distribuição no canal escolhido.

**Verificação fictícia.** Dois adultos sincronizam dois perfis infantis gratuitamente e repetem uma atividade da jornada gratuita. A família assina, restaura em outro aparelho sem duplicar a contratação e registra uma prática paga. Outra família da mesma conta não recebe o benefício. Cancelar a renovação e conferir o acesso até o fim da vigência. Depois, localizar a prática no histórico completo e confirmar que suas instruções pagas continuam bloqueadas inclusive pelo histórico. Verificar a restrição de filtros avançados e estatísticas detalhadas e a continuidade do registro gratuito, progresso, jardim, conquistas e exportação.

## Cobrança no MVP

**Bloco definido em 14/12/2026.** O responsável pelo produto aprovou CB-04 a CB-08 (opção A em todas). CB-01 a CB-03 derivam de decisões anteriores. O MVP comercial inclui contratação real da [assinatura familiar](#monetização-assinatura-e-acesso-comercial). A comparação exploratória permanece sem cobrança. A aprovação de escopo não autoriza transações, coleta ou distribuição.

| ID | Regra operacional derivada das decisões aprovadas |
| --- | --- |
| CB-01 | Aplicar MO-01 a MO-06. Conferir família e assinatura existente antes da compra. Em caso de resultado incerto, oferecer nova consulta e restauração sem incentivar nova contratação. Preservar o gratuito. |
| CB-02 | Conferir o mínimo editorial de CE-05 a CE-07 antes de abrir vendas. Se faltar uma jornada adicional revisada em qualquer fase, manter a avaliação gratuita disponível sem iniciar vendas. |
| CB-03 | Distinguir contratação confirmada, renovação confirmada e uso recorrente. Interesse declarado, simulações e restaurações não contam como novas vendas. A definição de métricas não autoriza coleta. |

| ID | Decisão aprovada |
| --- | --- |
| CB-04 | Incluir compra, renovação, consulta de vigência, gestão de cancelamento, restauração e tratamento de falhas e reembolsos no MVP comercial. Permitir avaliar a jornada gratuita antes da disponibilidade da cobrança. |
| CB-05 | Oferecer uma única assinatura familiar mensal de Miudoo English, com renovação automática e sem teste promocional. Adiar plano anual, descontos, cupons, ofertas sazonais e vendas avulsas. Validar preço separadamente antes de vender. |
| CB-06 | Permitir que qualquer administrador autenticado contrate para a família selecionada. Reservar a gestão do pagamento ao titular da compra. Os demais participantes autorizados recebem o benefício sem acesso aos dados de pagamento. |
| CB-07 | Se o titular sair ou perder acesso, preservar o benefício na família original até o fim da vigência paga, sem transferir a compra. Manter o acesso do titular à gestão do pagamento e ao suporte comercial sem expor dados da família. Orientar sobre como interromper a renovação. Encerrada a vigência, outro administrador pode contratar. Validar o tratamento de renovações após a saída no canal escolhido antes de vender. |
| CB-08 | Iniciar com um único canal de contratação na plataforma piloto. Reconhecer o benefício familiar nos dispositivos suportados conforme MO-05. Escolher plataforma e canal após validar custos, condições de distribuição e recuperação de compra. |

**Cenários de aceitação.** Além da verificação de MO-01 a MO-06, conferir que um cuidador pode usar o benefício sem contratar. Simular perda de conexão após a confirmação do pagamento e recuperar a compra sem duplicação. Simular saída do pagador e verificar separadamente acesso familiar, gestão da renovação e fim da vigência. Em caso de reembolso com revogação confirmada, aplicar MO-06 sem apagar o histórico.

## Limites do MVP comercial

| ID | Decisão por delegação | O que verificar |
| --- | --- | --- |
| LM-01 | Incluir Miudoo English em pt-BR para o adulto, com entrada local, orientação diária, personalização PR-01 a PR-30, exploração, apoio, áudio, alternativa, adiamento, registro e avaliação opcional. Aplicar CE-01 a CE-10. | O adulto consegue mudar de rotina, guardar o celular e conduzir a experiência. Se faltar opção adequada, consegue adiar sem perder progresso. |
| LM-02 | Incluir progressão, jardim, conquistas, metas e histórico conforme PG-01 a PG-28. No gratuito, manter cronologia completa, contagens e resumo de progresso. Reservar filtros por período, jornada e tipo e estatísticas detalhadas de PG-26 à assinatura, conforme MO-06. | A consulta ao apoio não altera o percurso. Uma repetição confirmada conta uma vez mesmo após reenvio. O fim da assinatura preserva registros e conquistas. |
| LM-03 | Incluir conta familiar opcional, compartilhamento, sincronização, controles de acesso, privacidade, suporte e comunicações conforme CA, PD e NC, respeitando os adiamentos expressos. | Sem conta, preservar a primeira experiência. Revogar um convite impede seu uso. A perda de acesso impede consultar dados e exige revalidar pendências conforme CA-36. |
| LM-04 | Incluir a assinatura familiar de MO e CB. Manter o gratuito utilizável sem compra. A avaliação da jornada gratuita independe da disponibilidade das vendas. | Uma família conclui a jornada gratuita e pode assinar para acessar outra na mesma fase. A compra libera o catálogo apenas na família escolhida. Uma falha de confirmação permite recuperação sem nova compra. |
| LM-05 | Manter as [exclusões da visão](../product.md) e os adiamentos de cada bloco. Excluir outras disciplinas, expansão além das quatro fases, painel editorial próprio, novos formatos de mídia do item 14, IA generativa em tempo real, campanhas comerciais, planos e canais adicionais. | Reavaliar expansão por demanda observada e capacidade de revisão, ferramentas por falhas ou gargalos e novas ofertas por evidência comercial. Uma nova decisão de escopo é necessária. |

**Responsabilidades e condições de uso.** O responsável pelo produto designa revisores e responsáveis pela publicação e suspensão, verifica os pareceres e resolve as [pendências de privacidade](family-privacy.md#validações-antes-do-uso-real) antes do uso real. Como arquiteto, responde pela verificação de isolamento, revogação, recuperação, acessibilidade e vencimentos offline distintos de PD-38 e CE-10. Antes de vender, valida catálogo, preço, plataforma piloto, canal, reembolso e renovação após a saída do pagante. Sem essas condições, manter suspensa a operação afetada.

## Limites da comparação exploratória

- Comparar o mesmo catálogo com e sem destaque para a sugestão. Sem escolha livre, não se observa autonomia. Sem histórico e avaliação simulados, não se testa a contribuição desses sinais. Sem uma mudança de planos, só se observa a primeira escolha.
- Manter instruções essenciais acessíveis em pt-BR, inclusive com texto ampliado e leitor de tela, sem depender de áudio ou cor. Aplicar os [princípios de design](../design.md).
- Para esta comparação, dispensar contas, dados reais, cobrança, notificações, jardim e histórico detalhado. Reavaliar esses recursos quando a pergunta envolver uso compartilhado, compra ou retorno ao longo do tempo. Mostrar o resumo de práticas e o avanço da jornada conforme PG-28.
- Usar apenas situações simuladas entre adultos. O responsável pelo produto precisa autorizar qualquer contato e coleta. Antes de uso em família, cabe a ele designar revisão humana qualificada do conteúdo e validar os dados mínimos e sua proteção conforme as [pendências de privacidade](family-privacy.md#validações-antes-do-uso-real).

## Como decidir se a orientação ajuda

Aplicar, se autorizado, o [protocolo exploratório da descoberta](../product.md#hipóteses-abertas), incluindo sua regra de decisão. A linha de base é desconhecida. Na mesma sessão, contar cada adulto uma vez por versão e comparar os resultados da mesma pessoa. Registrar separadamente sucesso em ambas, só com sugestão, só com catálogo ou em nenhuma. Comparações incompletas ficam identificadas à parte. Sem os cinco pares, manter a decisão em aberto.

Para observar o esforço, comparar quantas opções o adulto precisa consultar antes de iniciar e se precisa de ajuda. Aceitar a sugestão por si só não demonstra que ela era adequada. Usar uma situação com alternativa viável na mesma fase para medir adaptação. Em cenário separado sem opção adequada, verificar se a pessoa consegue adiar. Interromper a avaliação se a apresentação induzir a ignorar cuidados ou impedir acesso. Corrigir e repetir antes de interpretar o resultado.

## Critérios de sucesso e interrupção

**Decisões por delegação.** As linhas de base são desconhecidas. Os limiares abaixo orientam decisões exploratórias sobre o produto. Não representam evidência de aprendizagem, metas familiares ou estimativas de mercado. Aplicar PD-41 a PD-45. Antes de qualquer avaliação real, o responsável pelo produto deve autorizar o protocolo, a coleta mínima e a retenção. Usar resultados agregados, sem telemetria individual infantil.

| ID | Medida e regra de decisão |
| --- | --- |
| AV-01 | **Escolha.** Aplicar a [regra dos cinco pares](#como-decidir-se-a-orientação-ajuda). Se o catálogo igualar ou superar a orientação, rever o destaque da sugestão antes de ampliar a personalização. |
| AV-02 | **Continuidade.** Considerar as primeiras cinco famílias distintas do público prioritário que iniciarem uma avaliação autorizada do guia gratuito, mesmo sem confirmação inicial. Observar as quatro primeiras semanas locais completas após a entrada (PG-22). Em cada semana, dividir as famílias com ao menos uma prática confirmada pela coorte inicial. Contar a família uma vez, independentemente de crianças, adultos e repetições. Usar a data da experiência e aplicar correções e exclusões. |
| AV-03 | **Decisão.** Se ao menos três das cinco famílias registrarem práticas em duas ou mais semanas distintas, prosseguir com a avaliação de continuidade. O critério exige retorno além da primeira semana de participação sem exigir semanas consecutivas. Abaixo disso, interromper a expansão, investigar barreiras de escolha, registro e retorno e reavaliar. Ausência de registro não demonstra ausência de prática. Se faltarem famílias ou observações necessárias, declarar resultado inconclusivo, sem substituir desistências por famílias mais ativas. |
| AV-04 | **Compra e renovação.** Na avaliação comercial autorizada, agrupar famílias pelo mês da primeira oferta e calcular a proporção de famílias gratuitas elegíveis que contrataram nos 30 dias após a primeira oferta apresentada. Separadamente, dividir as primeiras renovações confirmadas pelas primeiras assinaturas da mesma coorte com vencimento já avaliado, incluindo cancelamentos no denominador. Contar cada família uma vez por indicador, excluir testes, duplicações e restaurações e distinguir reembolsos e estados pendentes. Sem denominador ou com resultado ainda indeterminado, não concluir. |
| AV-05 | **Decisão comercial.** Sem compra confirmada em uma coorte completa, rever a oferta antes de ampliar vendas. Havendo compras e nenhuma primeira renovação após a resolução das vigências, rever o valor recorrente. Compra e renovação observadas permitem investigar viabilidade. Antes de ampliar, o responsável pelo produto deve confrontar receita líquida com custos editoriais, de distribuição e operação. Sem preço e custos validados, a sustentabilidade permanece desconhecida. |
| AV-06 | **Interrupção por risco.** Diante de risco plausível na orientação, barreira de acesso aos cuidados, exposição indevida, perda de registros ou cobrança duplicada, interromper o fluxo afetado mesmo com resultados favoráveis. Aplicar CE-10, os controles de incidentes de PD e a recuperação comercial de CB conforme o caso. O responsável pelo produto só libera a retomada após correção e nova verificação do cenário de falha e do percurso normal. |

**Verificação com dados fictícios.** Se três famílias registram práticas nas semanas 1 e 3, uma só na semana 1 e outra não registra, os totais semanais são 4, 0, 3 e 0. O resultado de continuidade é 3 de 5. Reenviar um registro ou repetir no mesmo dia não muda o resultado. Se uma das três corrigir sua única prática da semana 3 para a semana 1, o resultado cai para 2 de 5 e exige revisão. Uma primeira compra seguida de cancelamento antes da renovação conta como compra e, vencido o período, como ausência de renovação.
