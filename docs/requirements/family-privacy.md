# Conta familiar, privacidade e notificações — requisitos

> Origem: dividido de `docs/product/mvp-scope.md` (escopo fechado em 14/12/2026) na limpeza de documentação de 23/12/2026, preservando IDs e texto dos requisitos. O que entra na v1.0 é definido em [scope-v1.md](../scope-v1.md); requisitos fora da v1.0 permanecem registrados aqui como desenho futuro, sem autorizar implementação, coleta ou venda.

## Conta familiar e controle de acesso

**CA-01 a CA-40 aprovadas integralmente pelo responsável pelo produto em 12/12/2026**, com os cenários de aceitação e as exclusões deste bloco. O adulto pode começar sozinho e depois compartilhar o percurso da criança com outros adultos autorizados. Aplicar os [limites do MVP](commercial.md#limites-do-mvp-comercial).

### Estrutura familiar

| ID | Decisão |
| --- | --- |
| CA-01 | Cada adulto tem conta individual e credenciais próprias. |
| CA-02 | A família é um espaço privado de adultos autorizados e perfis infantis. |
| CA-03 | A criança tem perfil educacional, sem credenciais, login ou acesso independente. |
| CA-04 | Permitir múltiplas crianças e múltiplos adultos por família sem cota comercial por pessoa no MVP, conforme MO-05. |
| CA-05 | Um adulto pode participar de várias famílias. Exigir seleção explícita da família ativa e isolar completamente os espaços. |
| CA-06 | Cada perfil infantil pertence a uma única família. Para compartilhar o percurso entre residências, autorizar os adultos nessa mesma família. |

### Uso local e criação de conta

| ID | Decisão |
| --- | --- |
| CA-07 | Sem conta, permitir onboarding, recomendações personalizadas, exploração do conteúdo disponível, práticas, repetições, avaliações, progresso, jardim e conquistas locais para uma criança. Explicar o risco de perda ao apagar os dados, desinstalar o aplicativo ou perder o aparelho. |
| CA-08 | Manter o uso local sem obrigar o cadastro após determinado número de dias ou atividades. |
| CA-09 | Exigir conta para sincronizar dispositivos, recuperar dados remotamente, incluir outras crianças ou compartilhar com adultos. Aplicar [MO-05](commercial.md#monetização-assinatura-e-acesso-comercial) aos recursos familiares. |
| CA-10 | Oferecer cadastro após a primeira experiência confirmada, sem competir com a oferta de meta semanal, e ao solicitar recursos que exigem conta. Permitir dispensar. |
| CA-11 | Ao criar a família, oferecer transferência confirmada do perfil, histórico, avaliações, progresso, jardim, conquistas e preferências locais. Preservar o percurso sem repetir o onboarding. |
| CA-12 | Ao entrar em família existente, permitir manter os dados separados, criar perfil com os dados locais conforme as permissões ou solicitar incorporação a um perfil existente. Incorporar somente após revisão de possíveis duplicidades e confirmação do administrador. Nunca combinar automaticamente. |

### Identidade e recuperação

| ID | Decisão |
| --- | --- |
| CA-13 | Restringir contas a adultos. Solicitar declaração de maioridade e autorização para administrar ou acessar os perfis correspondentes. A suficiência da declaração exige revisão qualificada. |
| CA-14 | Solicitar apenas um meio verificável de identificação e contato. Permitir nome de exibição ou apelido para autoria. Dispensar CPF, endereço, foto, gênero e parentesco obrigatório. |
| CA-15 | Priorizar entrada por código temporário enviado por e-mail, sem exigir senha. Avaliar Google e Apple posteriormente. |
| CA-16 | Permitir sessões em vários dispositivos. Mostrar os conectados e permitir encerrar uma sessão ou todas. |
| CA-17 | Recuperar acesso pelo canal verificado e permitir troca segura do e-mail. Exigir nova autenticação em operações sensíveis, inclusive transferência administrativa e exclusão familiar. |

### Papéis e permissões

| ID | Decisão |
| --- | --- |
| CA-18 | Quem cria a família assume a primeira administração. O papel funcional independe do parentesco e não comprova guarda ou representação legal. |
| CA-19 | Permitir vários administradores com poderes iguais. Manter ao menos um enquanto existir a família. |
| CA-20 | Administradores acessam todas as crianças da família. Cuidadores acessam apenas as selecionadas para eles. |
| CA-21 | Dentro do acesso concedido, ambos podem receber e trocar sugestões, explorar e conduzir atividades, consultar histórico, jardim e conquistas, registrar práticas e repetições, avaliar experiências próprias e corrigir ou excluir registros próprios conforme PG-27. |
| CA-22 | Reservar aos administradores a gestão de perfis infantis, participantes, permissões, metas compartilhadas, jornada principal, exportação familiar e exclusão de dados compartilhados. Podem corrigir ou excluir registros de outros adultos conforme PG-27. Ninguém altera a avaliação pessoal de outra pessoa. Cada adulto gerencia sua conta e seu apoio. |
| CA-23 | Adiar permissões personalizadas por funcionalidade, papel exclusivo de leitura, acesso profissional institucional e grupos externos. |

### Convites e revogação

| ID | Decisão |
| --- | --- |
| CA-24 | Convidar individualmente pelo e-mail do destinatário, vinculando família, papel e crianças autorizadas. Explicar quem convida e o alcance do acesso. Omitir nomes, nascimento, histórico e demais dados infantis de convites e notificações externas. |
| CA-25 | Exigir autenticação do endereço convidado e aceite explícito para ativar a participação. Permitir recusa. |
| CA-26 | Convite pendente tem validade inicial de sete dias e uso único. Permitir cancelar ou reenviar, invalidando o anterior. Convites aceitos, recusados, expirados ou cancelados não podem ser usados novamente. |
| CA-27 | Administradores consultam participantes, convites pendentes, papéis e crianças autorizadas. Podem alterar ou revogar permissões a qualquer momento, observando CA-37. |
| CA-28 | Revogar imediatamente novas consultas e alterações remotas, inclusive em sessões antigas. Invalidar autorizações anteriores, interromper notificações pertinentes e remover dados locais compartilhados assim que o aparelho puder processar a revogação. O retorno exige nova autorização. |

### Colaboração e personalização

| ID | Decisão |
| --- | --- |
| CA-29 | Permitir alternar entre crianças autorizadas. Manter uma ativa por vez, identificar claramente o destino da orientação e do registro e destacar uma sugestão principal. |
| CA-30 | Separar por criança jornadas, histórico, avaliações, metas, sementes, jardim, conquistas e recomendações. |
| CA-31 | Em atividade conjunta, selecionar explicitamente cada criança autorizada que participou. Registrar uma realização independente por participante, com avaliação individual opcional. |
| CA-32 | Compartilhar o histórico entre adultos autorizados, com data, atividade, avaliação compartilhável e identificação de quem registrou, conforme [PD-21 a PD-24](#visibilidade-e-acesso-interno). Uma confirmação atualiza o percurso comum e orienta a reavaliação conforme PR-27. |
| CA-33 | Separar preferências pessoais, informações da criança e configurações familiares conforme a distribuição abaixo. Permitir sugestões diferentes para a mesma criança conforme as condições do momento. |
| CA-34 | Sinalizar possíveis duplicidades entre adultos e perguntar se houve uma ou várias experiências. Preservar repetições legítimas e aplicar PG-09, PG-14 e PG-27. |

| Âmbito | Informações e efeitos |
| --- | --- |
| Adulto | Familiaridade com inglês, apoio, tempo habitual e momentâneo e notificações. O inglês adapta só as instruções. A dificuldade de condução pertence ao adulto naquela experiência e não se transfere automaticamente a outro. |
| Criança | Nome, nascimento, fase, rotinas habituais, meta semanal e percurso de CA-30. A jornada principal é por criança e disciplina. A dificuldade percebida na participação se refere àquela experiência. |
| Família | Participantes, permissões e materiais disponíveis em casa, com ajustes momentâneos. A assinatura familiar permanece hipótese. |

**Retorno de cada adulto (CA-32 e CA-33).** Aplicar os [intervalos de retorno](experience.md#reavaliação-e-retorno) pelo último acesso e pelas sugestões de cada adulto para cada criança. Se outro responsável já confirmou a experiência correspondente, dispensar a pergunta sobre ontem. Uma negativa não impede a confirmação legítima por outro adulto. Pular dispensa a pergunta naquele dia para aquele adulto e criança.

### Sincronização e conflitos

| ID | Decisão |
| --- | --- |
| CA-35 | Sincronizar automaticamente dados autorizados entre dispositivos conectados. Sem conexão, permitir consultar orientações já disponíveis e registrar práticas. Identificar pendências e permitir nova tentativa sem indicar salvamento remoto antes da confirmação. Limitar a validade do acesso offline compartilhado e exigir renovação periódica. |
| CA-36 | Preservar registros independentes, impedir duplicação por reenvio e pedir resolução de alterações incompatíveis. Revalidar permissões antes de aceitar pendências. Ao reconectar após revogação, rejeitar alterações sem autorização e retirar o acesso local. Propagar correções e recalcular efeitos conforme PG-27. |

### Saída, exclusão e privacidade

| ID | Decisão |
| --- | --- |
| CA-37 | Qualquer adulto pode sair da família. O último administrador deve antes transferir a administração ou iniciar o encerramento. Exigir procedimento protegido para remover ou rebaixar outro administrador. |
| CA-38 | Ao remover um participante ou excluir sua conta, preservar experiências da criança quando houver fundamento para isso. Retirar identificação pessoal desnecessária e usar autoria genérica quando aplicável, sujeito à revisão jurídica e de privacidade. |
| CA-39 | Distinguir encerrar sessão no dispositivo, sair de uma família, excluir a conta individual, excluir o perfil e histórico de uma criança e encerrar o espaço familiar e seus acessos. Preservar contas individuais usadas em outros núcleos. Exigir explicação dos efeitos, confirmação explícita e nova autenticação nas operações destrutivas. Para excluir criança ou família, exigir concordância dos administradores quando houver vários, com procedimento de exceção para conflitos e proteção. |
| CA-40 | Disponibilizar controles de privacidade, correção, consulta de autorizações, exportação dentro do acesso permitido e solicitações de exclusão independentemente da assinatura. Eventual cancelamento comercial não implica excluir conta ou dados. |

### Exclusões e dependências do bloco

Além das restrições de CA-03, CA-14, CA-23 e CA-24, ficam fora do escopo inicial perfis públicos, descoberta de famílias, rede social, seguidores, mensagens, divulgação pública de jardins, comparação de desempenho de cuidadores, compartilhamento de mídia infantil, comprovação documental automática de guarda ou parentesco, convites públicos ou reutilizáveis, fusão automática de perfis ou famílias e transferência direta de perfil infantil entre famílias independentes.

- **Privacidade.** Antes de usar dados reais, o responsável pelo produto deve revisar com apoio qualificado os campos mínimos, base legal, consentimento aplicável, autoridade, retenção, anonimização, exclusão, backups e tratamento de disputas e situações de proteção. Consultar os arts. 6º, 14, 16 e 18 da [LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm).
- **Segurança e arquitetura.** Verificar no servidor a autorização por família e recurso a cada solicitação, inclusive nas negativas de acesso. Consultar a [orientação da OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html). Um aparelho desconectado não recebe revogação imediata. O [prazo offline de PD-38](#dispositivos-sincronização-e-recuperação) define o limite inicial. Mecanismos de proteção, provedor de identidade, autenticação adicional, infraestrutura, armazenamento e mecanismos de sincronização permanecem abertos.
- **Produto.** Consultar [monetização, assinatura e acesso comercial](commercial.md#monetização-assinatura-e-acesso-comercial). Navegação, convites e confirmações aguardam design. A comparação exploratória continua sem contas reais ou compartilhamento.

### Cenários de aceitação da conta familiar

Usar dados fictícios. Estes critérios descrevem verificações futuras.

| ID | Situação e resultado esperado |
| --- | --- |
| AC-01 | Sem conta, o adulto confirma a primeira prática e vê o progresso local. |
| AC-02 | Após transferir dez práticas locais ao criar a família, permanecem as dez realizações e seus efeitos. |
| AC-03 | Adicionar uma segunda criança cria percurso independente e preserva o primeiro. |
| AC-04 | Um adulto confirma a prática e outro autorizado consulta a realização e continua o percurso. |
| AC-05 | O cuidador autorizado apenas para A não localiza, consulta nem altera B. |
| AC-06 | Convite cancelado, expirado ou já usado não concede acesso. |
| AC-07 | Uma conta com endereço diferente do convidado não consegue aceitar o convite. |
| AC-08 | Após revogação, uma sessão antiga não consulta nem modifica dados remotos. |
| AC-09 | Uma prática conjunta gera uma realização para cada uma das duas crianças selecionadas. |
| AC-10 | Duas experiências reais da mesma atividade no mesmo dia contam duas vezes, com sementes pela atividade apenas uma vez. |
| AC-11 | Trocar o apoio em inglês de um adulto preserva a preferência do outro. |
| AC-12 | Após trocar de aparelho e autenticar-se, o adulto recupera os dados sincronizados. |
| AC-13 | Participar de duas famílias não permite consultar nem atribuir registros de uma no espaço da outra. |
| AC-14 | Reenviar a confirmação após falha de sincronização não duplica progresso. |
| AC-15 | O último administrador não consegue sair deixando uma família ativa sem administração. |
| AC-16 | O cuidador não consegue excluir criança, família ou registro de outro adulto. |
| AC-17 | A saída de um cuidador preserva experiências legítimas e progresso conforme a política aprovada para retenção. |
| AC-18 | Com texto ampliado e leitor de tela, o adulto identifica a criança ativa, compreende permissões e realiza operações de gestão. |

## Privacidade e ciclo de vida dos dados

**PD-01 a PD-50 aprovadas integralmente pelo responsável pelo produto em 12/12/2026**, incluindo prazos operacionais, exclusões e cenários AP-01 a AP-24. Os prazos são decisões de produto sujeitas à revisão jurídica e técnica. A aprovação não atesta conformidade nem autoriza coleta real, pesquisa, implementação ou lançamento.

### Princípios e governança

| ID | Decisão |
| --- | --- |
| PD-01 | Adotar privacidade desde a concepção. Por padrão, limitar a exposição ao mínimo necessário para a funcionalidade solicitada. |
| PD-02 | Fazer prevalecer o melhor interesse da criança na coleta, no uso, no compartilhamento, na personalização e na retenção. |
| PD-03 | Documentar finalidade específica, necessidade, acesso, fundamento jurídico, prazo e forma de exclusão por categoria de dados. |
| PD-04 | Antes de qualquer nova finalidade, avaliar compatibilidade, necessidade, riscos e fundamento jurídico. Obter nova autorização quando aplicável. |
| PD-05 | Documentar uma avaliação de impacto à privacidade antes do primeiro tratamento de dados infantis reais e diante de mudança material do risco. |

### Dados mínimos

| ID | Decisão |
| --- | --- |
| PD-06 | Exigir nome de uso para identificar e personalizar o perfil, sujeito à validação de necessidade. Aceitar apelido, nome fictício ou identificação escolhida pela família. Dispensar nome civil completo. |
| PD-07 | Solicitar opcionalmente mês e ano de nascimento para orientar a fase. Adiar a coleta do dia até demonstrar necessidade educacional ou funcional e obter aprovação na revisão de privacidade. |
| PD-08 | Permitir escolher e atualizar a fase manualmente sem nascimento. Em transições ambíguas, considerar prontidão sem presumir idade exata. |
| PD-09 | Limitar o cadastro do adulto ao e-mail verificado quando houver conta, declarações necessárias e nome de exibição opcional para autoria. |
| PD-10 | Excluir inicialmente CPF, documentos, endereço residencial, gênero, parentesco obrigatório, escola, localização precisa, biometria, informações clínicas, fotos, vídeos e gravações infantis. Eventual obrigação de verificação exige decisão específica. |

### Histórico e controle da personalização

| ID | Decisão |
| --- | --- |
| PD-11 | Em cada prática confirmada guardar apenas criança, atividade e versão relevante, data vivida, autoria, capítulo, jornada e dados necessários à consistência do registro. |
| PD-12 | Manter nota, dificuldade de condução e dificuldade percebida na participação opcionais e independentes. Permitir ao autor alterá-las ou removê-las sem excluir a prática. |
| PD-13 | Usar respostas estruturadas na avaliação detalhada inicial. Adiar anotações e comentários livres vinculados à criança. |
| PD-14 | Limitar inferências a preferências educacionais, formatos, repetição, rotina e adequação prática. Proibir inferências clínicas, psicológicas, cognitivas ou de desempenho infantil. |
| PD-15 | Permitir consultar, corrigir e redefinir preferências inferidas e desativar o uso de avaliações e padrões comportamentais nas recomendações. Preservar histórico e progresso. |

Com personalização reduzida, manter uma sugestão principal, fase, jornada escolhida, tempo e materiais informados, cuidados, continuidade e regras editoriais de repetição. Desconsiderar preferências inferidas de avaliações e padrões de interesse. Preservar o jardim. Familiaridade com inglês, tempo, rotinas e materiais permanecem opcionais.

### Transparência e autorizações

| ID | Decisão |
| --- | --- |
| PD-16 | Explicar brevemente cada finalidade junto ao campo e dar acesso à política completa em linguagem simples e acessível. |
| PD-17 | Separar aceite dos termos, ciência da política, declaração de autoridade e consentimentos específicos quando necessários. |
| PD-18 | Validar o fundamento jurídico por finalidade à luz da LGPD e do melhor interesse da criança. Quando o consentimento fundamentar o tratamento de dados de criança, exigir consentimento específico e destacado de ao menos um dos pais ou responsável legal, com verificação adequada. |
| PD-19 | Guardar evidência mínima das declarações e autorizações relevantes, com finalidade, versão apresentada, momento, responsável e eventual revogação. |
| PD-20 | Tornar a revogação de consentimentos opcionais tão simples quanto a concessão. Explicar consequências e preservar funcionalidades independentes. |

Avaliar separadamente autenticação e recuperação, perfil infantil, histórico e progressão, compartilhamento explícito, personalização inferida, segurança e obrigações legais. Ativar notificações educacionais apenas por escolha do adulto. Pesquisa com famílias exige protocolo e autorização próprios.

### Visibilidade e acesso interno

| ID | Decisão |
| --- | --- |
| PD-21 | Compartilhar entre adultos autorizados o percurso da criança, incluindo práticas, autoria por nome de exibição, progresso, jornada, conquistas, metas e informações necessárias à continuidade. |
| PD-22 | Manter privados apoio em inglês, disponibilidade pessoal, comunicações, credenciais, dispositivos e dificuldade de condução, inclusive perante outros administradores. Essa dificuldade pode orientar apenas as sugestões do próprio adulto. Restringir a exposição do e-mail ao necessário para convite e gestão da participação. |
| PD-23 | Antes da resposta, informar ao autor que a nota e a percepção sobre a participação infantil integrarão o histórico compartilhado com os adultos autorizados. |
| PD-24 | Exibir ao cuidador somente a identificação e a fase necessárias à condução, além do percurso autorizado. Reservar nascimento, gestão cadastral e informações administrativas aos administradores autorizados. |
| PD-25 | Limitar o acesso de funcionários, suporte e fornecedores ao mínimo necessário para finalidade autorizada. Exigir acesso excepcional, justificado, limitado e auditável. |

### Retenção e inatividade

| ID | Decisão |
| --- | --- |
| PD-26 | Preservar histórico, jardim, conquistas, metas e avaliações enquanto o perfil estiver ativo e persistirem finalidade e fundamento. Permitir exclusão anterior por solicitação autorizada. |
| PD-27 | Sem conta, manter dados locais sem vencimento artificial, oferecer limpeza completa e explicar riscos de perda e limites de recuperação. |
| PD-28 | Após 24 meses consecutivos sem uso relevante da família sincronizada por qualquer participante autorizado, iniciar o procedimento de encerramento abaixo. |
| PD-29 | Aplicar os prazos por categoria abaixo. Eliminar ou anonimizar adequadamente dados que perderam a finalidade. |
| PD-30 | Isolar dados conservados por obrigação legal ou preservação justificada. Restringir o acesso, impedir reutilização nas funções normais e descartar ao cessar a justificativa. |

**Encerramento por inatividade.** Considerar acesso autenticado ao espaço familiar ou ação explícita de continuidade. Sincronização automática não reinicia o prazo. A ausência de práticas por si só não caracteriza abandono. Avisar administradores aos 24 meses, oferecendo retorno ou exportação. Enviar último aviso 30 dias depois, quando houver canal válido. Aos 60 dias do primeiro aviso, iniciar encerramento e exclusão. Cancelar o procedimento se houver retorno válido durante o período. Antes de encerrar, tratar especificamente assinatura ativa, disputa ou obrigação de conservação.

| Categoria | Prazo operacional de PD-29 |
| --- | --- |
| Perfil, histórico, jardim, sementes e conquistas | Ciclo do perfil conforme PD-26 a PD-28 |
| Preferências pessoais vigentes | Até alteração, redefinição ou encerramento |
| Preferências inferidas | Até redefinição ou perda de finalidade |
| Sugestões apresentadas e descartadas | Até 90 dias, só o necessário para retomada e variedade |
| Convites | 7 dias pendentes conforme CA-26. Dados operacionais até 30 dias após encerramento, salvo justificativa de segurança |
| Exportação temporária para download | Até 24 horas |
| Suporte | Até 90 dias após encerramento da solicitação, salvo necessidade justificada |
| Diagnósticos técnicos identificáveis | Até 30 dias, se indispensáveis e autorizados |
| Auditoria de alterações de acesso familiar | Até 12 meses, sujeita à revisão |
| Registros de acesso exigidos pelo Marco Civil | 6 meses quando aplicável |
| Evidências de autorização e obrigações legais | Prazo específico a validar juridicamente |
| Backups após exclusão | Expiração em até 90 dias, ressalvadas obrigações específicas |
| Dados efetivamente anonimizados | Enquanto úteis e com anonimização válida |

### Correção, exportação e exclusão

| ID | Decisão |
| --- | --- |
| PD-31 | Reunir na área de privacidade dados, finalidades, participantes, autorizações, correção, exportação, exclusão e canal para exercício de direitos. |
| PD-32 | Permitir correção de dados pessoais e educacionais dentro do acesso autorizado. Recalcular efeitos no percurso e nas sugestões conforme PG-27 e PR-27. |
| PD-33 | Exportar gratuitamente os dados próprios e, quando autorizado, o histórico familiar em relatório legível e arquivo estruturado. Proteger informações privadas de terceiros. |
| PD-34 | Após confirmação válida da exclusão, interromper imediatamente o uso normal e retirar o acesso. Concluir a eliminação nos sistemas ativos em até 30 dias como meta operacional, respeitando prazos legais menores e exceções justificadas. |
| PD-35 | Oferecer canal com acompanhamento e resposta nos prazos legais para confirmação de tratamento, acesso, correção, oposição, revogação, informações sobre compartilhamento e demais direitos aplicáveis fora do autoatendimento. |

**Exportação.** Incluir, dentro do acesso permitido, perfil selecionado, jornadas atuais e anteriores, histórico cronológico, conclusões, repetições, constância, avaliações compartilháveis, metas, conquistas, evolução do jardim, preferências do solicitante, autorizações e compartilhamentos pertinentes. Definir formatos em design e arquitetura.

**Efeitos da exclusão.** Remover avaliação reavalia sugestões e preserva prática e sementes. Excluir uma prática incorreta aplica PG-27. Remover nascimento permite seleção manual sem perder o percurso. Aplicar CA-38 a CA-40 à saída de cuidador, exclusão de conta, perfil ou família e cancelamento comercial. Excluir o perfil abrange histórico, preferências, recomendações derivadas e progresso. Retirar dados pessoais dispensáveis do adulto e preservar experiências legítimas somente quando houver fundamento.

### Dispositivos, sincronização e recuperação

| ID | Decisão |
| --- | --- |
| PD-36 | Proteger dados pessoais em trânsito e em repouso. Isolar famílias e verificar no servidor autorizações por recurso e criança. |
| PD-37 | Oferecer bloqueio opcional do aplicativo com recursos seguros do dispositivo quando disponíveis, sem coletar nem armazenar biometria no Miudoo. |
| PD-38 | Limitar o acesso offline aos dados familiares compartilhados a 24 horas desde a última validação bem-sucedida. Interromper ao receber revogação ou expirar o prazo, o que ocorrer primeiro. Exigir reconexão para renovar a autorização. |
| PD-39 | Ao encerrar sessão, trocar de conta ou receber revogação, retirar dados compartilhados e temporários pertinentes. Preservar separadamente dados locais legítimos sem vínculo com a conta encerrada. |
| PD-40 | Proteger backups, verificar restaurações, respeitar a expiração de PD-29 e impedir que dados excluídos ou acessos revogados sejam reativados. |

Durante a autorização offline, permitir consultar dados disponíveis e registrar práticas pendentes. Proteger pendências legítimas até revalidar o acesso conforme CA-36. A renovação não se aplica ao uso exclusivamente local sem conta. Permitir consulta de conteúdo genérico disponível quando independente de dados privados e restrições comerciais.

### Telemetria, IA e uso comercial

| ID | Decisão |
| --- | --- |
| PD-41 | Excluir da telemetria dados pessoais infantis, inclusive nomes, nascimento, identificadores persistentes de criança, textos livres e histórico individualizado. |
| PD-42 | Separar registros técnicos indispensáveis das métricas opcionais. Priorizar indicadores agregados. Exigir aprovação própria para instrumentação, pesquisa ou análise com dados reais. |
| PD-43 | Proibir comercialização de dados pessoais infantis, publicidade comportamental, rastreamento publicitário entre aplicativos e audiências comerciais baseadas nas experiências da criança. |
| PD-44 | Excluir inicialmente o envio de dados identificáveis de famílias a modelos externos de IA e o treinamento com históricos reais. Qualquer mudança exige decisão específica e avaliação de impacto. |
| PD-45 | Separar comunicações comerciais de notificações educacionais e exigir autorização própria. Adiar campanhas por aniversário, idade ou histórico infantil. |

Uma avaliação futura de práticas semanais, frequência, substituições, repetições, conclusões, falhas, conversão ou retenção requer definição da unidade de análise, necessidade e risco de reidentificação em grupos pequenos. Não medir capacidades, atrasos, marcos, proficiência, qualidade da parentalidade, desempenho comparativo, estudo ou consultas ao apoio do adulto. Excluir monitoramento de deslocamentos, rotinas por sensores, conversas e comportamento por câmera.

### Incidentes, conflitos e proteção especial

| ID | Decisão |
| --- | --- |
| PD-46 | Disponibilizar canal acessível para relatar acesso indevido, compartilhamento não autorizado, suspeita de conta comprometida e preocupações sobre proteção infantil. |
| PD-47 | Em disputa com risco justificado, suspender cautelarmente as operações administrativas ou destrutivas contestadas, preservar dados necessários e encaminhar à análise humana qualificada. Excluir decisões automáticas sobre guarda ou autoridade, inclusive por ordem de ingresso, pagamento ou frequência de uso. |
| PD-48 | Prever recuperação protegida da administração familiar em caso de falecimento, incapacidade, comprometimento da conta ou indisponibilidade permanente do último administrador. |
| PD-49 | Iniciar avaliação imediata de incidentes. Estabelecer identificação, contenção, avaliação de riscos específicos para crianças, registro e comunicação nos prazos legais aplicáveis. |
| PD-50 | Antes de usar fornecedores que possam tratar dados pessoais, avaliar necessidade, segurança, contratos, subprocessadores, localização, transferências internacionais, retenção e exclusão. |

### Validações antes do uso real

O responsável pelo produto deve obter revisão qualificada e documentar as conclusões antes do tratamento real correspondente. As exclusões deste bloco complementam as de CA-23 e as [exclusões da conta familiar](#exclusões-e-dependências-do-bloco), inclusive diretórios públicos e mídia infantil. Excluir também o armazenamento indefinido de famílias sincronizadas abandonadas.

- **Jurídico e privacidade.** Validar por finalidade o melhor interesse, base legal, exigência do nome, consentimento, autoridade, retenção, anonimização, direitos e prazos, termos e política definitiva. Consultar a [LGPD](https://planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709compilado.htm), o [Enunciado CD/ANPD nº 1](https://bibliotecadigital.mj.gov.br/bitstream/1/10215/2/Enunciado_ANPD_2023_1.html) e o [Marco Civil, art. 15](https://planalto.gov.br/ccivil_03/_ato2011-2014/2014/lei/l12965.htm).
- **Jurídico, privacidade e segurança.** Avaliar enquadramento no [ECA Digital](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2025/lei/l15211.htm), inclusive acesso provável, e suficiência das declarações de CA-13 considerando as [orientações da ANPD sobre aferição de idade](https://www.gov.br/anpd/pt-br/assuntos/noticias/anpd-publica-guia-sobre-mecanismos-de-afericao-de-idade-e-estende-prazo-para-plataformas-se-adaptarem-a-implantacao-dessas-solucoes). O uso pelo adulto não resolve o enquadramento.
- **Operação, arquitetura e segurança.** Validar proteção offline, backups e eliminação. Com apoio jurídico, revisar fornecedores, contratos, transferências internacionais, disputas, recuperação excepcional e [comunicação de incidentes à ANPD e aos titulares](https://www.gov.br/anpd/pt-br/anpd/canais_atendimento/agente-de-tratamento/comunicado-de-incidente-de-seguranca-cis).

### Cenários de aceitação de privacidade

Verificações futuras com dados fictícios.

| ID | Situação e resultado esperado |
| --- | --- |
| AP-01 | Criar perfil com apelido sem exigir nome civil completo. |
| AP-02 | Omitir nascimento e receber orientações pela fase manual. |
| AP-03 | Recusar permissão opcional e manter a função independente. |
| AP-04 | Sem conta, dados educacionais locais não são sincronizados nem enviados para análise de produto. |
| AP-05 | Transferir histórico local apenas após confirmação e preservar registros autorizados. |
| AP-06 | Remover avaliação sem perder prática, sementes ou progresso. |
| AP-07 | Redefinir preferências e deixar de usar inferências anteriores sem apagar o histórico. |
| AP-08 | Reduzir personalização e preservar fase, segurança, jornada e condições informadas. |
| AP-09 | Cuidador consulta fase e percurso autorizado sem ver nascimento. |
| AP-10 | Outro adulto não consulta a dificuldade pessoal de condução do autor. |
| AP-11 | Exportação familiar contém apenas dados autorizados e omite informações privadas de terceiros. |
| AP-12 | Arquivo temporário fica inacessível após o prazo de exportação. |
| AP-13 | Revogação interrompe consultas remotas imediatamente. |
| AP-14 | Offline, bloquear ao receber revogação ou expirar a autorização, o que vier primeiro. |
| AP-15 | Após trocar de conta, a nova sessão não encontra dados privados da anterior. |
| AP-16 | Na saída do cuidador, tratar autoria conforme CA-38 e preservar experiências legítimas quando permitido. |
| AP-17 | Perfil excluído deixa de integrar recomendações, consultas, exportações e sincronizações normais. |
| AP-18 | Restaurar backup sem reverter exclusões ou revogações. |
| AP-19 | Antes do encerramento por inatividade, oferecer retorno ou exportação aos administradores. |
| AP-20 | Retorno válido durante os avisos cancela o encerramento. |
| AP-21 | Após cancelamento comercial, preservar controles de privacidade e exercício de direitos. |
| AP-22 | Logs e diagnósticos não contêm nomes, nascimento, avaliações ou histórico infantil identificável. |
| AP-23 | Encaminhar exclusão contestada com risco justificado para análise protegida. |
| AP-24 | Com leitor de tela e texto ampliado, compreender finalidades, revogar autorizações, solicitar exportação e iniciar exclusão. |

## Notificações e comunicação com a família

**Bloco definido em 12/12/2026.** O responsável pelo produto aprovou NC-05 (opção A). NC-01 a NC-04 foram registradas por delegação. Aplicar as [preferências individuais](#visibilidade-e-acesso-interno), CA-24, CA-28 e PD-45. A comparação exploratória continua sem envios.

| ID | Regra operacional |
| --- | --- |
| NC-01 | Após a primeira experiência de valor, oferecer lembretes desligados por padrão. Cada adulto escolhe crianças autorizadas, dias e horário local. Pedir permissão ao ativar. Permitir editar, pausar e desativar por criança ou globalmente. Recusar preserva o uso do guia. |
| NC-02 | Agrupar lembretes em no máximo um aviso de prática por adulto por dia, no horário escolhido. Omitir crianças com prática já conhecida naquele dia, inclusive por outro responsável. Se nenhuma restar, dispensar o aviso. Respeitar pausas e horários de silêncio, sem cobranças, acúmulo após ausência ou pressão por metas. |
| NC-03 | Separar lembretes de convites, acesso, segurança, privacidade e cobrança. Direcionar avisos de serviço apenas aos adultos pertinentes, sem promoção. Omitir dados infantis nas mensagens externas. Revalidar o acesso ao abrir e interromper envios após revogação. Marketing exige autorização própria. |
| NC-04 | Disponibilizar ajuda, suporte e sinalização de conteúdo inadequado a partir da atividade, sem exigir dados infantis. Encaminhar questões de segurança e proteção ao canal de PD-46. |
| NC-05 | Apresentar novidades educacionais, conquistas e convites à retomada somente dentro do aplicativo. Limitar avisos educacionais externos aos lembretes programados pelo adulto. |

**Verificação fictícia.** Programar um lembrete para duas crianças. Se outra pessoa confirmar uma prática para uma delas, considerar apenas a outra. Se ambas já praticaram, dispensar o aviso. Abrir uma mensagem antiga após revogação deve preservar o bloqueio. Negar permissão mantém o guia e o suporte acessíveis.
