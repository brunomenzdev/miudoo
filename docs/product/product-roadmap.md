# Miudoo English — plano do MVP

**Planejamento aprovado pelo responsável pelo produto em 14/12/2026.** As decisões PL-01 a PL-06 organizam a entrega do [escopo comercial](mvp-scope.md#limites-do-mvp-comercial).

| ID | Decisão aprovada |
| --- | --- |
| PL-01 | Seguir a ordem PM-01 a PM-06, da escolha da atividade à assinatura familiar. |
| PL-02 | Trabalhar em um incremento principal por vez. |
| PL-03 | Realizar o ensaio interno em papel antes da implementação mobile. |
| PL-04 | Permitir a preparação editorial antecipada sem bloquear as simulações. |
| PL-05 | Separar a verificação interna dos incrementos da autorização de lançamentos públicos. |
| PL-06 | Estimar prazos após conhecer a capacidade disponível e definir o design e a arquitetura pertinentes. |

O plano considera uma pessoa responsável pelo produto, design e engenharia, com revisão editorial independente a designar. Disponibilidade semanal, custos, dispositivos e capacidade de revisão ainda são desconhecidos.

## PM-01 e PM-02

**PM-01 — Adaptar a escolha quando a rotina muda.** Ensaio interno em papel concluído. O responsável aprovou troca, exploração, adiamento, retorno, aviso de incompatibilidade e confirmação. O [reteste](https://github.com/brunomenzdev/miudoo/blob/f9f005962366bfd4339fe34a63fda5f35fc949153363454553397aa0fbb15554/docs/design/pm-01/README.md) comparou escolha livre e guiada nas duas ordens com oito fichas fictícias. A [comparação com participantes](product-discovery.md#experimento-proposto-para-decisão) exige autorização separada. AV-01 permanece inconclusivo.

**PM-02 — Caderno de campo.** [Integrado no PR #2](https://github.com/brunomenzdev/miudoo/pull/2) para ensaio Android interno. Ver [limites e pendências](../project-context.md).

## Refinamento interno

**PM-02.5 — Visual Identity & Experience Polish**, autorizado para revisão interna antes do PM-03 experimental local. A aprovação da identidade permanece pendente. Melhorar qualidade visual, movimento, resposta emocional, ilustrações, transições, microinterações e efeitos de celebração sem mudar funcionalidades. Preservar acessibilidade, redução de movimento, privacidade infantil e aprendizagem sem tela. A criança não precisa ver a celebração. Manter as regras de confirmação e progresso.

## Critérios de entrega aprovados

| ID e resultado | Dependências e responsável | Evidência de conclusão |
| --- | --- | --- |
| PM-02 · Escolher e registrar no celular sem conta | PM-01 interno, fluxo e direção visual aprovados, dispositivo de teste e decisões técnicas sobre Flutter, estado local e conteúdo. O responsável técnico verifica LM-01, CA-07 e CA-08 com dados fictícios. | Entrar com fase manual, trocar a sugestão ao reduzir o tempo, consultar instruções nos três apoios mesmo se o áudio falhar e voltar após interrupção. Confirmar uma vez e repetir depois. Verificar ausência de duplicação, acessibilidade e renderizações reais. |
| PM-03 · Receber conteúdo revisado e recuperar uma retirada | PM-02 e definição de publicação, atualização e validade offline. O responsável pelo produto coordena autor, revisores independentes e publicação conforme CE-01 a CE-10. | Aferir custo e esforço de uma jornada antes de ampliar para as 16 atividades gratuitas. Em ambiente de teste, barrar versão sem parecer, atualizar sem trocar o aplicativo e retirar a última alternativa inclusive no retorno da conexão. Preservar conclusões. |
| PM-04 · Retomar o percurso gratuito ao longo das semanas | PM-02 para simulação. PM-03 para avaliar com catálogo revisado. O responsável pelo produto verifica LM-01, LM-02, PR, PG e a parte local de NC e PD. | Simular pausa, avaliação opcional, personalização reduzida, troca de fase, meta, jardim, histórico, lembrete desligado e correção retroativa. Conferir o recálculo de AV-02 e AV-03 com dados fictícios. |
| PM-05 · Compartilhar o percurso sem perder controle | PM-04 e decisões de identidade, autorização, sincronização e recuperação. O responsável técnico verifica LM-03, CA, PD e NC. | Migrar o percurso local, sincronizar dois adultos e duas crianças, resolver reenvio offline e recuperar acesso. Verificar AP-01 a AP-24, isolamento entre famílias, revogação, exclusão, exportação e avisos restritos aos destinatários autorizados. |
| PM-06 · Contratar, restaurar e retornar ao gratuito | PM-03 e PM-05. O responsável pelo produto valida o canal piloto, preço, condições e saída do pagante. O responsável técnico verifica LM-04, MO, CB e NC-03. | Simular compra, falha, restauração, renovação, cancelamento e reembolso. Conferir filtros e estatísticas pagos, cronologia gratuita e benefícios por família. Exigir as 32 atividades revisadas antes de vender. |

**Dependências antecipadas.** Durante o planejamento, estimar a disponibilidade de revisores e aparelhos e identificar restrições do canal piloto que afetem contas ou famílias. A espera por pareceres não impede simular PM-04. A simulação de compras independe da produção do lote pago. Nenhuma simulação comprova uso ou demanda.

## Depois e critérios de revisão

- **Uso real.** O responsável pelo produto verifica os [controles de risco](../project-context.md#checks-triggered-by-risk) e autoriza separadamente cada exposição. A avaliação gratuita pode preceder a cobrança. Aplicar as [regras de avaliação](mvp-scope.md#critérios-de-sucesso-e-interrupção) somente com protocolo e coleta autorizados.
- **Mudança de prioridade.** Se AV-01 desfavorecer a sugestão, rever seu destaque antes de aprofundar a personalização. Se AV-03 indicar baixa continuidade, investigar as barreiras antes de ampliar. Se AV-05 indicar ausência de compra ou renovação, rever a oferta. AV-06 interrompe o fluxo afetado em qualquer incremento.
- **Fora desta sequência.** Preservar LM-05 e seus critérios de reabertura. Reavaliar a ordem se capacidade, custo de revisão ou plataforma inviabilizarem um incremento. Alterações de escopo, compromissos e datas cabem ao responsável pelo produto.
