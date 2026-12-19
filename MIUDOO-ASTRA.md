# Miudoo English • missão de implementação integral

## 1. Resultado que quero testar

Assuma a liderança técnica e execute a implementação no repositório `brunomenzdev/miudoo`. Quero abrir um APK Android, começar com um perfil fictício vazio, entender a única sugestão do dia, adaptar a escolha quando só resta um minuto, guardar o celular, voltar, registrar uma experiência e ver o jardim mudar. Quero fechar o processo, reabrir sem rede e encontrar tudo no lugar. Depois quero compartilhar o mesmo percurso com outro adulto, testar permissões, assinar em ambiente de teste, restaurar a compra e voltar ao gratuito sem perder nada.

**Objetivo de conclusão** — entregar uma única versão interna do Miudoo English com o escopo funcional de LM-01 a LM-04 implementado de ponta a ponta, respeitando LM-05. Inclua mobile, persistência, serviço local para fluxos compartilhados, conteúdo de demonstração, ferramentas mínimas de teste, recuperação de falhas, testes automatizados e APK verificável. A pessoa que vai testar deve conseguir percorrer as jornadas pela interface, sem editar código, JSON ou banco de dados.

A prioridade é fechar o produto inteiro em qualidade de uso. Deixe refinamentos estéticos marginais para depois. Corrija nesta execução qualquer problema que comprometa entendimento, visual básico, acessibilidade, segurança, privacidade, navegação ou integridade dos registros.

**Comece a executar agora.** Faça um diagnóstico inicial curto e siga direto para o primeiro comportamento ausente. Continue de um incremento ao próximo sem esperar meu “continue”. Planejamento, scaffolding, telas navegáveis, um build isolado, uma etapa concluída e testes apenas de domínio são marcos intermediários.

**Leitura econômica para sessões longas** — use as seções 1 a 5 para início e retomada, 6 a 9 para o incremento atual, 10 sempre que alterar a interface e 11 para verificação e encerramento. Consulte a matriz E01–E12 desde o início. Em retomadas, busque diretamente os títulos necessários. Evite recarregar este arquivo inteiro e os documentos de produto a cada iteração.

## 2. Autorização e limites desta execução

Ao enviar este prompt, autorizo o seguinte para esta missão interna.

- Trabalhar na cópia local, criar uma branch dedicada, usar worktree isolado se necessário, editar os arquivos pertinentes, criar testes, instalar dependências gratuitas de projeto compatíveis e com licença verificada, executar builds e testes e fazer commits **locais** incrementais apenas do trabalho desta missão. Preserve o arquivo deste prompt fora dos commits.
- Usar o Caderno de campo e a candidata visual PM-02.5 como base de trabalho. Completar o experimento PM-03 e implementar PM-04, PM-05 e PM-06 sequencialmente em ambiente interno. A aprovação definitiva da identidade, da pedagogia e das decisões de produção continua pendente.
- Tomar decisões reversíveis sobre organização do código, navegação, componentes, contratos internos versionados, armazenamento de teste, arquitetura local e exemplos sintéticos dentro dos critérios abaixo. Na ausência de solução posterior no repositório, autorizo experimentalmente ASP.NET Core/C# em monólito modular com PostgreSQL local, apenas para este ambiente. Use recursos existentes e prefira a menor mudança viável.
- Executar serviços vinculados ao ambiente local, banco descartável **exclusivo de teste** e emulador Android dedicado. Criar ambiente isolado com ferramentas instaladas se preciso. Não mexa em bancos, aparelhos, sessões, processos ou instalações pessoais. Mantenha as permissões e políticas do ambiente.

Preserve decisões do responsável, trabalho alheio, contratos públicos e dados existentes. Não faça push, PR, merge, rebase de trabalho existente, deploy, publicação, assinatura de produção, compras, provisionamento pago, coleta real, pesquisa, contatos, e-mails ou notificações externas reais. Não altere proteção de branches, configurações globais, aprovações, credenciais ou limites de uso. Não inclua segredos no código, nos logs, capturas, relatórios ou histórico Git. Use apenas dados fictícios. Não envie registros familiares a modelos ou serviços externos.

O escopo comercial continua sendo a referência. Entregue os fluxos completos até a fronteira com cada fornecedor externo ou decisão humana. Para identidade por e-mail, distribuição, cobrança e comunicação, implemente integrações de teste substituíveis, com estado persistente, erros e recuperação reais no ambiente interno. Se já existir integração aprovada de sandbox, aproveite-a dentro das autorizações. Separe o que foi verificado localmente do que precisa de integração externa, credenciais ou revisão humana. Bloqueie uso real por padrão. Nunca fabrique parecer pedagógico, autorização, conformidade, preço definitivo, compra, fonte, resultado de teste ou evidência de aceitação humana.

## 3. Descubra a base certa e preserve o trabalho

1. Comece com `git status --short --branch`, `git worktree list`, `git branch -avv` e histórico curto. Identifique a raiz e a branch em uso. Leia `AGENTS.md`, instruções aplicáveis nas subpastas e `docs/project-context.md`. Confira o remoto sem imprimir tokens. Se disponível, atualize as referências relevantes com fetch sem modificar a cópia de trabalho.
2. Retrato do GitHub em 17/12/2026, para conferir e nunca para forçar checkout de uma revisão antiga. A `main` em `aadcdfe` contém PM-02 consolidado. O draft #4, `feat/pm025-field` em `a404c7b`, acrescenta o visual. O draft #5, `feat/pm03-content-engine` em `f2b477b`, parte do #4 e inclui `c617fd3` e `efd72d3` do trabalho local de catálogo. A branch de smoke test #1 é alheia à missão.
3. Confirme ancestralidade com `git merge-base --is-ancestor`, histórico e diff. Confira se houve squash, integração posterior ou commits locais à frente, inclusive em `local/pm03-catalog`. Prefira o ponto mais atualizado que contenha os comportamentos de PM-02.5 e PM-03. Se a cadeia ainda estiver igual, crie `feat/miudoo-end-to-end` a partir de `origin/feat/pm03-content-engine`. Não reaplique os commits do #4. Se as referências divergirem, preserve ambas e porte apenas os deltas necessários e compreendidos na nova branch. Se o remoto falhar, use a melhor base local disponível e registre a diferença.
4. Se já houver branch ou worktree desta missão, confira seu estado e retome o trabalho existente. O arquivo MIUDOO-ASTRA.md fornecido na raiz ou em `.scratch/` é uma instrução local. Deixe-o intacto e fora do índice. Nunca apague ou sobrescreva uma branch homônima. Se houver alterações do usuário, preserve-as sem stash, reset, limpeza ou commit alheio. Isole o trabalho quando preciso. Na troca de worktree, leve uma cópia do prompt para a pasta ignorada `.scratch/` de destino e registre o caminho de destino no ponto de retomada original. Não crie uma segunda aplicação.
5. Leia `README.md`, `docs/architecture.md`, `docs/product/product-roadmap.md`, a seção de limites e os critérios de `docs/product/mvp-scope.md`. Consulte os blocos pertinentes imediatamente antes de implementá-los. Use `docs/product/product-vision.md` para intenção, `docs/product/product-discovery.md` para retomada e hipóteses e `docs/design/design-principles.md` com `docs/design/caderno.png` para o visual. O escopo aprovado e suas decisões finais prevalecem sobre propostas antigas. O recorte histórico de comparação com oito fichas permanece reproduzível. A meta desta execução abrange o MVP inteiro em teste interno.
6. Inspecione `src/mobile`, testes, assets, configurações Android e dependências disponíveis. Descubra as versões locais e os dispositivos. Rode a linha de base viável antes de grandes mudanças. Diferencie falha anterior de regressão nova. Registre em poucas linhas base, resultado esperado, lacunas e próximo teste. Passe ao código. Não trate os 27 testes históricos informados para efd72d3 como resultado da execução atual.

## 4. Como trabalhar até concluir

Mantenha **um único incremento principal em andamento**. Use uma lista curta em `.scratch/miudoo-status.md`, ignorada pelo Git, com raiz, branch, SHA de base, último commit íntegro, item atual, critérios restantes, comando e resultado dos testes relevantes, bloqueio concreto e próxima ação executável. Crie-a no começo e atualize antes de uma mudança longa, após cada entrega e antes de uma interrupção previsível. Não dependa de receber aviso antes do fim dos créditos.

Modelo mínimo do checkpoint, com valores reais no lugar dos campos entre sinais de menor e maior.

```text
Root <path> | Branch <name> | Base <sha> | Last green <sha or none>
Active <PM and E ID> | Working tree <pending files and purpose>
Verified <IDs, command, outcome and revision> | APK <path and sha or none>
Blocked <ID, cause, attempted alternatives> | Remaining <IDs>
Next <one specific action, affected file and exact test command>
```

Se iniciar outra sessão na cópia original, siga o caminho para a worktree da missão quando ele existir e for coerente com o repositório. Se o checkpoint estiver ausente ou incompleto, localize a branch, confira o último commit e o diff local e reconstrua apenas a lista de lacunas. Evite refazer as entregas comprovadas. Nunca interprete a falta de relatório final como sinal de que nada foi feito.

- Para cada bloco deste arquivo, localize o comportamento existente, escolha uma lacuna observável e reproduza-a com teste ou procedimento curto. Implemente a menor sequência que liga tela, regra, persistência, releitura e falha. Verifique o resultado e inspecione o diff. Faça um commit local coeso e avance imediatamente.
- Feche primeiro uma jornada funcional de ponta a ponta por incremento. Depois cubra alternativas, erros e os critérios restantes daquele incremento. Evite passar a sessão inteira preparando infraestrutura, desenhando abstrações ou produzindo documentação. Ao concluir PM-04, preserve um APK gratuito utilizável antes de entrar nos fluxos compartilhados.
- Se algo travar, examine a causa, limite a espera de processos e mude de estratégia. Não repita indefinidamente o mesmo comando. Falta de um SDK, dispositivo, provedor ou decisão de produção bloqueia somente a verificação ou integração correspondente. Continue as demais, volte ao bloqueio e tente uma alternativa permitida. Nunca reclassifique uma simulação como prova de integração.
- Após compactação, troca de sessão ou interrupção, releia objetivo, checkpoint, status, commits e diff pendente. Compare com o código, rode o teste mais próximo e retome a primeira lacuna real. Se o checkpoint divergir do Git, investigue as mudanças antes de prosseguir. Preserve alterações válidas ainda sem commit.
- Economize contexto. Busque por símbolos e IDs, leia apenas as seções relevantes, resuma logs extensos, execute testes focados durante a edição e a suíte completa nos marcos. Comunique resultados em pt-BR. Use inglês em identificadores, comentários técnicos e documentação de engenharia. Não recrie o framework removido, relatórios por etapa ou arquivos de evidência versionados.
- Se o orçamento ficar curto, estabilize a alteração em curso, registre o próximo teste e mantenha o último APK válido identificado pelo commit. Não crie esperas, laços artificiais, tarefas recorrentes nem trabalho fora de escopo para gastar créditos. Enquanto houver critério útil pendente e solução autorizada, prossiga.

## 5. Arquitetura que precisa evoluir

Preserve `src/mobile` como único app Flutter, o ID `br.com.miudoo.caderno`, a separação entre conteúdo, recomendação e progresso e as garantias de gravação. Na revisão inspecionada, estes são os pontos de partida. Reconcilie-os com o código presente.

| Local | Mudança necessária |
| --- | --- |
| `lib/main.dart` | O fluxo está concentrado em `Notebook`, `Screen` e `_NotebookState`. Extraia telas e estado por comportamento à medida que implementar. Preserve voltar, foco, rolagem, retomada, descarte seguro e reação ao ciclo de vida. |
| `lib/field.dart`, `print.dart`, `pt.dart` | Reutilize controles, gravuras e textos. Separe cópia pt-BR das regras. Elimine contagens, justificativas, índices e rótulos presos a duas fases na experiência ampliada. |
| `lib/catalog.dart`, `coverage.dart`, `distribution.dart` | Separe validade editorial, público, compatibilidade, acesso e expiração. Hoje a distribuição reconhece somente o mapeamento gratuito do ensaio. Preserve-o como caso legado. Amplie os contratos sem abrir rascunhos ao público real. |
| `lib/journal.dart`, `progress.dart` | O formato v1 usa `seeded`, tuplas de atividade e dia 0/1, duas fases e IDs 0–7. Separe o adaptador legado de um modelo extensível com eventos identificáveis, versão, datas e vínculos estáveis. |
| `lib/recommend.dart` | Substitua a escolha simplificada do primeiro capítulo pendente por regras explicáveis e determinísticas de PR-01 a PR-30. |
| `lib/device.dart` e `MainActivity.kt` | Preserve a voz offline opcional, o armazenamento privado sem backup automático, o escritor serializado, a substituição condicional e a releitura após falha incerta. Valide o canal nativo em separado. |
| `test/`, `integration_test/journey_test.dart`, `tool/validate.dart` | Preserve regressões e o significado da auditoria. A jornada existente usa `FakeDevice`. Acrescente testes com armazenamento efetivo, reinício, transporte e banco reais de teste. |

Mantenha modelos de domínio testáveis sem widgets, relógio e falhas injetáveis, identificadores estáveis e operações repetíveis com segurança. Evite dependência circular entre catálogo atual e progresso histórico. Modele versão de conteúdo, variação, vínculo de grupo, capítulo, jornada, autoria, criança, data civil vivida, instante de gravação e identificador de intenção de modo explícito. Minimize campos e separe dados privados dos compartilhados.

Preserve arquivos v1 legíveis e os casos com e sem histórico. Os dias relativos do ensaio não determinam datas civis reais. Mantenha esses dados num cenário legado recuperável ou migre com origem e âncora fictícia explícitas. Nunca invente uma data real, atribua uma faixa etária a Brisa/Trama ou converta o evento de exemplo em prática do novo usuário. Verifique atualização repetida, arquivo corrompido, revisão desconhecida, falha no meio da migração e retorno seguro à cópia íntegra. Bloqueie alterações quando houver risco de sobrescrita. Nenhuma migração destrutiva.

## 6. PM-03 • conteúdo e distribuição

Leia CE-01 a CE-10, os itens educacionais 01 a 14 e os testes atuais de catálogo. Entregue três limites verificáveis.

1. **Ensaio legado.** Preserve as oito fichas sintéticas Brisa/Trama de `assets/catalog.json`, as identidades 0–7 e os percursos B/T/I/N/R. Deixe a opção de começar com prática anterior apenas no cenário explícito de ensaio. O caminho normal de teste começa em branco.
2. **Catálogo interno ampliado.** Produza primeiro uma jornada completa exercitável, valide a estrutura e extrapole apenas para demonstração interna. Cubra quatro faixas orientativas, 6–11, 12–23, 24–35 e 36–47 meses. Em cada faixa, uma jornada gratuita e outra adicional por assinatura com objetivo próprio, cada uma com dois capítulos de rotinas diferentes. Cada capítulo tem um grupo essencial com duas alternativas distintas, equivalência bidirecional, durações diferentes e ao menos uma opção de até cinco minutos sem material especial. Totalize 8 jornadas, 16 capítulos e 32 atividades originais de demonstração, 16 + 16. Use IDs separados. Variações, áudios e traduções não contam como novas atividades.
3. **Uso real.** Mantenha a separação de `Audience.rehearsal`, `Audience.simulatedRelease` e `Audience.family` ou equivalente mais seguro. Os novos textos são rascunhos para adultos. Nenhum deles é um parecer, publicação ou recomendação real para crianças. Isole os dados de simulação do caminho de produção inclusive em builds e importações. Mostre a cobertura estrutural interna e a elegibilidade comercial em resultados distintos. Enquanto só houver exemplos, cobertura comercial revisada permanece 0/16 e 0/16. Preserve o bloqueio de vendas. Não invente profissionais, assinaturas, referências, custos nem datas de aprovação.

Escreva material de demonstração variado, conciso e consistente. Cada ficha precisa ser útil para ensaiar a experiência. Inclua objetivo, situação, tempo, materiais, condições de participação, supervisão, sinais de parada, ação, expressão natural em inglês, tradução pt-BR, exemplo, três formas de apoio, alternativa, motivo da escolha e metadados. Use interações cotidianas simples. Não prescreva desenvolvimento, diagnóstico, desempenho ou frequência universal. Mantenha aviso de teste e revisão pendente. Preveja registro manual de autoria, direitos, fontes, pareceres independentes de faixa e inglês, versão, razão de mudança, esforço e custos reais por edição. O custo de uma jornada e a expansão editorial real permanecem para validação humana.

Implemente atualização sem recompilar o app. Use fonte local controlada, cache privado, validação de esquema e vínculos, edição, sinalização, suspensão, retirada e recuperação. Conecte essa fonte ao serviço de teste durante PM-05. Garanta autenticidade e integridade verificáveis no ambiente de teste, proteção contra regressão de versão e tratamento conservador de relógio inválido. Nunca simule confiança com uma flag fornecida pelo cliente. Falha de rede, replay e releitura de arquivo não renovam o prazo. Validação bem-sucedida tem origem e instante verificáveis. Impeça reabertura de conteúdo retirado, inclusive com ficha aberta, histórico, rota antiga, áudio, ação pendente ou processo reiniciado. A ciência de retirada prevalece sobre um cache antigo mesmo se a gravação falhar. Recalcule sugestão e ofereça equivalente do mesmo acesso ou explique a lacuna. Mantenha histórico e conclusões. Mudança estrutural exige correspondência explícita. Ao voltar à rede, revalide. Após sete dias sem verificação válida, bloqueie instruções até atualização. Preserve acesso legítimo ao histórico.

**Passe quando** o app exibir o catálogo interno correto, uma jornada gratuita puder ser concluída por alternativas diferentes e o teste reproduzir atualização, versão inválida, parecer pendente, suspensão da sugestão, retirada da última alternativa, expiração e reconexão antecipada sem perda de progresso. Demonstre separadamente que nenhum rascunho ou parecer simulado habilita uso real.

## 7. PM-04 • experiência gratuita completa

### 7.1 Primeiro acesso e navegação

Faça a entrada parecer o início do produto. Identifique discretamente o ambiente interno e solicite somente dados fictícios. Mova seletores de massa de teste, relógio e falhas para ferramentas internas separadas. O caminho principal deve funcionar sem servidor em execução, login, cartão ou permissão antecipada.

- Explique o papel do adulto, o uso sem tela pela criança, o armazenamento local e o risco de perda. Aceite um nome de uso fictício obrigatório, mês/ano opcionais, recusa da data e escolha manual de fase. Valide campos vazios, datas impossíveis ou futuras. Permita retomar cadastro interrompido, editar, retirar nascimento e limpar o perfil com confirmação.
- Aceite idades fora da faixa coberta. Explique lacunas, ofereça exploração sem assumir adequação e evite inferir o dia de nascimento. Preserve percurso anterior ao mudar de fase. Inglês do adulto é opcional e altera só o apoio. Tempo habitual de até 5, 10, 15, 30 minutos ou sem preferência. Permita ajuste imediato, inclusive para um minuto, sem sobrescrever o habitual.
- Organize Hoje, Explorar, Jornada, Jardim, Histórico e Família/Configurações em navegação curta. Agrupe destinos se melhorar a leitura. Garanta caminhos de volta e recuperação do contexto. Identifique sempre o perfil ativo. A navegação jamais concede progresso.

### 7.2 Hoje, exploração e recomendação

Implemente PR-01 a PR-30 integralmente e teste a ordem de prioridade. Uma sugestão estável por criança e contexto. Sem histórico, prefira uma primeira atividade curta da fase, simples e sem materiais especiais. Filtre por elegibilidade, momento, relevância pedagógica, histórico e diversidade, nessa ordem. Aplique PR-07 na escolha inicial e PR-28 na recuperação. Empates precisam de desempate estável.

Considere fase, prontidão, jornada principal, sequência, repetições, rotina, tempo, materiais, avaliações e sugestões recentes. Mostre separadamente “Por que agora?” e “Por que esta atividade?”. Justifique com fatos verdadeiros, sem inventar nota ou hábito. Não use sementes, assinatura como sinal de relevância, telas abertas, consultas ao apoio ou desempenho. Não atribua competências à criança.

Permita começar, trocar imediatamente sem explicar o motivo, reduzir tempo, indicar falta de material, alterar rotinas, simplificar, pedir variedade, suspender e reativar uma sugestão, voltar à anterior, explorar, adiar, cancelar ou registrar diretamente. Não recicle descartes em laço. Evite repetição automática em dias consecutivos salvo exceções de PR-11, explicadas. Repetir voluntariamente continua livre. Visitar outra fase ou realizar uma experiência avulsa preserva a jornada principal. Uma opção incompatível nunca vira recomendação automática. Sem alternativa, explique qual condição falta e ofereça saídas.

Implemente edição e redefinição de preferências e personalização reduzida de PD-15. Com ela ativa, ignore inferências e avaliações na escolha. Preserve fase, segurança, condições informadas, jornada, continuidade, frequência editorial e jardim. Reavalie nos eventos de PR-27, sem trocar a sugestão por mero rebuild.

### 7.3 Vivência, retorno e avaliação

- Na ficha, mantenha acessíveis objetivo, cuidados completos, frase, tradução, materiais, duração, alternativa e o resumo para guardar o celular. Ofereça Direto, Passo a passo e Expressões sobre a mesma atividade. Áudio inglês acionado pelo adulto, interrupção ao sair, texto disponível e nova tentativa se falhar. Nunca exija microfone, resposta verbal, escrita ou avaliação. Explique quando parar. Interrupção permite retomar, trocar ou cancelar sem crédito.
- Registre apenas após confirmação explícita, inclusive vivência adaptada ou interrompida com participação. Ofereça hoje, ontem e datas anteriores válidas pelo histórico. Bloqueie futuro. Trave toque simultâneo, persista a intenção e diferencie reenvio de repetição legítima. Resultado incerto exige consulta antes de repetir a mesma operação. Mostre o resultado confirmado uma vez. Em sincronização pendente, diferencie confirmação local de aceitação remota.
- Conte dias de calendário desde o último acesso de cada adulto para cada criança. No mesmo dia, reavalie sem perguntar sobre ontem. No dia seguinte, só pergunte uma vez se havia sugestão de realização desconhecida. “Sim, realizamos” grava ontem. “Não realizamos” reavalia sem crédito. “Pular” mantém desconhecido e dispensa a pergunta naquele dia. Respeite confirmação correspondente de outro adulto. De 2 a 6 dias, sugira diretamente. Após 7 ou mais, ofereça continuar de onde parou, rever brevemente as instruções ou refazer o planejamento. Preserve conquistas.
- Avaliação sempre opcional, independente e editável pelo autor. Nota de 1 a 5, dificuldade de condução e dificuldade percebida de participação em cinco níveis textuais, com “Não consegui perceber” para a última. Aceite respostas parciais e remoção. Explique a visibilidade antes de responder. Mantenha a dificuldade do adulto privada. Use perguntas estruturadas no detalhe. Teste os efeitos distintos de PR-15 a PR-19, inclusive nota 5 com dificuldades opostas e nota 1 com posterior mudança de contexto.

### 7.4 Progressão, jardim, histórico e metas

Implemente PG-01 a PG-28 conforme LM-02. Derive resultados das práticas válidas. Um grupo exige uma alternativa realizada conforme a regra editorial. O capítulo exige todos os grupos essenciais e a jornada exige todos os capítulos essenciais. Repetir não preenche outro grupo. Mudanças de catálogo preservam conquistas legítimas. Correção e exclusão recalculam apenas efeitos relacionados.

- Conceda 3 sementes por atividade e data vivida, inclusive em nova data de repetição, 5 pela primeira conclusão do capítulo e 10 pela primeira conclusão da jornada. Sem duplicação de bônus. Variação do mesmo objetivo mantém a identidade. Nova prática no mesmo dia conta e altera a planta mesmo quando não concede sementes.
- Um jardim por criança, uma planta por jornada. Semente, broto, crescimento a partir da metade dos capítulos e florescimento na conclusão. Permita atravessar marcos juntos. Toda prática gera mudança visual perceptível, persistente e descrita, inclusive após florescer. Mantenha evolução determinística após reinício. Nenhuma perda por ausência ou recompensa por abrir instruções.
- Implemente as oito conquistas e os critérios exatos de PG-18. Vivemos juntos, Vamos de novo, Primeiros passos, Novas descobertas, No nosso ritmo, Criando raízes, Um capítulo especial e Floresceu. Agrupe conquistas simultâneas. Celebração breve, dispensável e acessível.
- Ofereça meta semanal uma vez após a primeira prática. Pular aplica dois dias. Permita 1, 2, 3 ou personalização de 1 a 7, edição, pausa e retorno. Semana local de segunda a domingo, um crédito por data. Preserve semanas encerradas e conquistas já alcançadas ao elevar meta. Nenhuma dívida. Ofereça conta e lembretes em momentos separados, sem interromper a meta.
- Exiba cronologia gratuita completa com autoria permitida, data, atividade, capítulo, jornada, primeira vez ou repetição, avaliação permitida, totais e avanço. Permita corrigir data e excluir com confirmação e prévia de efeitos. Mantenha capítulos pendentes, alternativas e próxima ação após florescimento. Reserve filtros avançados e estatísticas detalhadas para PM-06.

**Teste obrigatório de referência** — cenário vazio, uma jornada de dois capítulos com um grupo cada. A na terça resulta em 8 sementes. Outra prática de A na terça mantém 8 e altera a planta. A na quinta leva a 11 e cumpre a meta padrão. B do outro capítulo na sexta leva a 29. Confira 4 práticas, 2 repetições, 2 identidades, 3 dias, 2 capítulos, 1 jornada e florescimento. Confirme outra prática após florescer. Reenvie o mesmo ID, reinicie o processo, corrija e exclua. Recalcule a partir da origem e compare com a interface.

### 7.5 Comunicação local e continuidade

Implemente NC-01, NC-02, NC-04 e NC-05 na parte local. Lembretes desligados por padrão, escolha de frequência e horário local após valor percebido, pedido contextual de permissão, edição, pausa e recusa sem bloqueio. Teste agendamento e cancelamento no ambiente isolado. Mantenha indisponíveis envios para pessoas reais. Inclua ajuda e sinalização rastreável da atividade e versão sem dados infantis.

Implemente verificação de AV-02 e AV-03 em teste com dados sintéticos, sem telemetria no app. Cinco famílias, quatro semanas locais completas, participações 4/0/3/0 e continuidade 3/5. Corrigir uma prática decisiva deve resultar em 2/5. Dados incompletos ficam inconclusivos. Não faça estudo de campo.

**Entrega intermediária obrigatória** — instalação limpa, percurso gratuito completo com rede desligada e histórico vazio, confirmação, recuperação após morte do processo, correções e jardim. Gere o APK debug quando possível. Guarde uma cópia identificada pelo SHA em `.scratch/` e prossiga ao PM-05 no mesmo trabalho.

## 8. PM-05 • conta familiar, sincronização e privacidade

Leia CA-01 a CA-40, PD-01 a PD-50 e NC-01 a NC-05. Transforme os cenários AC-01 a AC-18 e AP-01 a AP-24 em testes identificáveis e verificações explícitas. Use os nomes AC para conta e AP para privacidade. Não trate regras de interface como autorização do servidor.

### 8.1 Integração executável

Priorize uma primeira sequência real de teste. Crie a família no app, transfira um perfil com dez práticas uma única vez, convide outro adulto, confirme em outra sessão, sincronize uma prática e revogue o segundo acesso. Só depois expanda os caminhos. Use uma API local persistente compartilhada por dois clientes independentes. Aplicativo e servidor precisam se comunicar de verdade. Não valide sincronização alternando duas telas sobre um objeto em memória.

Se ainda não houver serviço, use `src/server` com a opção experimental autorizada na seção 2. Um processo de API, armazenamento transacional e migrações reproduzíveis em banco exclusivo de testes bastam. Prepare inicialização local simples, configuração de exemplo sem segredos e teste de saúde. Use ferramentas instaladas. Na falta de PostgreSQL, admita SQLite isolado com restrições e transações para o teste local, registrando a diferença. Na falta de .NET, prefira executar o serviço local mínimo em Dart com o SDK já instalado, mantendo contratos internos e persistência real. Não construa dois backends. Se já houver uma escolha posterior aprovada, preserve a stack adotada. Sem condições para executar o serviço, cubra regras, contratos e integração de cliente que forem possíveis e assinale a lacuna.

Separe o modo local sem conta do ambiente conectado. Documente como alcançar a API no emulador Android, com endereço de desenvolvimento configurável e canal de teste restrito. Prefira conexão local protegida, por exemplo encaminhamento de porta do emulador ao host. Não abra portas públicas, desative validação global de certificados ou enfraqueça o build de produção. Não aplique migrações em endereços ou bancos de origem desconhecida. Inclua proteção apropriada de dados em trânsito e repouso e explicite o que ficou sem verificação.

Ofereça um caminho simples para o avaliador provocar eventos que dependem de tempo, rede ou fornecedor. Um utilitário local de teste com comandos documentados ou uma área somente de debug pode adiantar o relógio fictício, simular falha após persistência, receber o código de teste, suspender uma ficha e disparar eventos da assinatura. Controle a origem do tempo em cada teste e restaure o cenário sem afetar dados alheios. Não inclua esses controles em builds distribuíveis. Toda simulação deve percorrer as regras e persistência normais do produto. Nunca escreva a resposta esperada diretamente na tela ou nos totais.

### 8.2 Identidade, perfis e papéis

- Conta individual de adulto com declaração de maioridade e autoridade, contato fictício verificável por código temporário e nome de exibição opcional. Caixa de entrada de teste local restrita, separada do app comum, sem e-mail real, código universal ou credenciais em logs. Código com validade, limite de tentativas e uso único. Implemente recuperação, mudança segura do contato, reautenticação de ações sensíveis, sessões por aparelho e encerramento individual ou geral. Crianças sem login.
- Sem conta, uma criança com todo o gratuito local por tempo indeterminado. Conta gratuita permite múltiplas crianças, cuidadores e administradores, vários dispositivos e sincronização. Um adulto pode ter várias famílias. Seleção explícita, um perfil ativo, destino claro do registro. Cada criança pertence a uma família.
- Migração só com confirmação, prévia e verificação posterior. Preserve perfil, preferências, avaliações, histórico, jornadas, plantas, conquistas e metas. Trate perda de resposta e retomada sem duplicação. Em família existente, permita manter separado, criar um perfil autorizado ou solicitar incorporação revisada pelo administrador. Nunca funda automaticamente.
- Quem cria administra. Administradores gerem todas as crianças, acessos e dados compartilhados. Cuidadores veem apenas crianças concedidas e corrigem apenas registros próprios. Ninguém edita avaliação pessoal de outra pessoa. Impeça saída do último administrador sem transferência protegida ou encerramento. Trate vários administradores e operações contestadas.
- Convite individual para endereço, família, papel e crianças definidos. Aceite explícito pelo destinatário autenticado, recusa, validade de sete dias, uso único, cancelamento e reenvio que invalida o anterior. Não exponha dados infantis em mensagens externas. Revogação invalida acessos remotos na hora, inclusive com sessão antiga. Ao aparelho tomar ciência, remova dados e notificações pertinentes.

### 8.3 Consistência entre dispositivos

- Valide no servidor, em cada operação, a sessão, vínculo ativo, família, criança, papel, autoria e campos permitidos. Cubra busca, listagem, leitura por ID, escrita, exportação, sincronização, anexos temporários e rotas antigas. Sem confiança em IDs, papel ou benefício declarados pelo cliente. Teste negações sobre recursos do próprio ambiente sintético. Mantenha privadas as preferências do adulto, dificuldade de condução, dispositivos e credenciais. O cuidador recebe a fase, sem nascimento.
- Registros conjuntos exigem escolha explícita de cada participante autorizado e um evento por criança. Separe identidade da operação de identidade da atividade. Dois toques ou reenvios da mesma intenção têm um efeito. Duas vivências legítimas permanecem duas. Duplicidade provável entre adultos pede decisão explícita. Nunca descarte silenciosamente uma realização.
- Use fila persistente de pendências, revisões, confirmação remota idempotente e sincronização automática ao reconectar. Teste perda de resposta depois do commit remoto, reinício do app e servidor, alterações concorrentes, remoções, reenvio fora de ordem e resolução de conflito. Propague edições e exclusões sem ressuscitar dados. Preserve registros independentes. Não conclua conflito relevante pelo último horário de gravação.
- Valide de novo cada pendência antes de aplicar. **Três condições independentes** regem a abertura. Conteúdo válido por até 7 dias conforme CE-10. Dados familiares compartilhados por até 24 horas desde validação bem-sucedida conforme PD-38 ou até ciência de revogação, o que vier primeiro. Benefício comercial somente durante vigência verificável. Aplique o primeiro limite pertinente a vencer. O histórico puramente local não expira. Oculte dados compartilhados vencidos, proteja pendências até a decisão e rejeite as não autorizadas. Não dê baixa no servidor sem confirmação.
- Teste no limite exato, imediatamente antes e depois, com app em primeiro plano e ao retornar. Inclua mudança de fuso, virada de dia, semana e relógio retrocedendo. Uma consulta falha não renova autorização.

### 8.4 Privacidade e suporte operáveis

Crie uma área acessível ao adulto, inclusive sem assinatura, com dados e finalidades, participantes, autorizações por propósito e versão, revogação, preferências, correção, exportação, exclusão, sessões, ajuda e canal interno de teste para solicitações acompanháveis. Separe termos, ciência, declarações e opções. Use textos de ensaio identificados como tais. Implemente bloqueio opcional do app por recursos seguros do dispositivo quando disponíveis, sem coletar biometria.

Exporte um relatório legível e um arquivo estruturado com escopo autorizado e sem campos privados de terceiros. Confira conteúdo real do arquivo e expiração de download temporário em até 24 horas. Diferencie limpar dados locais, sair da sessão, deixar família, apagar conta, excluir perfil e encerrar família. Explique efeitos, peça confirmação, reautentique operações sensíveis e exija concordância dos administradores quando aplicável. Interrompa uso normal após exclusão confirmada. Isole dados locais independentes. Simule disputa com suspensão protegida e encaminhamento para análise humana, sem decidir guarda.

Implemente políticas de teste de retenção, expurgo, inatividade e restauração conforme PD-26 a PD-40 com relógio controlado e dados isolados. Exercite aviso aos 24 meses sem uso relevante, último aviso após 30 dias, início do encerramento aos 60, retorno válido e exceções. Sincronização automática não vale como uso. Verifique que restauração não recupera acesso revogado nem dados excluídos. Respeite os prazos por categoria. Mantenha tarefas destrutivas restritas a dados descartáveis da missão. Explicite o que requer política, operação ou avaliação de impacto real. Nada de analytics, publicidade, texto livre sobre crianças ou dados pessoais em logs.

Implemente a entrega de teste de NC-01 a NC-05. No máximo um lembrete de prática por adulto por dia, omitindo crianças com prática conhecida e suprimindo o aviso se todas praticaram. Considere horário, pausas, silêncio, ação de outro adulto e revogação. Avisos de serviço são separados, com destinatário autorizado e acesso revalidado ao abrir. Novidades e conquistas ficam no app. Permita sinalizar conteúdo, incidente e suporte com retorno verificável em caixa local. Sem botões que fingem ter enviado algo.

**Passe quando** dois adultos, duas crianças e uma segunda família demonstram compartilhamento gratuito, autorização seletiva, histórico convergente, isolamento, revogação, recuperação de conta, exportação e exclusão. Verifique duas sessões reais contra o serviço. Se houver apenas um emulador, use outro cliente de integração independente e declare o limite da prova.

## 9. PM-06 • assinatura familiar em ambiente de teste

Leia MO-01 a MO-06, CB-01 a CB-08, NC-03, LM-04 e AV-04 a AV-06. Implemente todo o ciclo com um provedor de teste isolado, substituível, de estado persistente e respostas assíncronas controláveis. O serviço confere o direito de acesso por família. Verifique o benefício no serviço inclusive ao reabrir uma atividade pelo histórico.

1. Uma assinatura familiar mensal de Miudoo English com renovação automática, um canal de teste, sem teste promocional, desconto, plano anual ou compra avulsa. Identifique simulação sem débito em todas as etapas. Mostre família, cobertura, preço fictício configurado para teste, período, renovação, cancelamento, titular, restauração e restrições antes da confirmação. Mantenha desativada a venda real.
2. Qualquer administrador autenticado da família pode contratar se não houver assinatura ativa ou transação incerta. Só o titular gerencia o pagamento. Cuidadores autorizados usam o benefício. A compra nunca concede participação, permissões ou acesso a outra família.
3. Implemente oferta, confirmação, pendência, falha, resultado desconhecido, consulta, restauração em outro aparelho, renovação, cancelamento da renovação, expiração, reembolso com revogação e saída do pagante. Trate callbacks repetidos, concorrentes, atrasados e fora de ordem. Consulte o estado antes de oferecer nova compra. Uma perda de rede depois de pagar não gera cobrança duplicada.
4. Identifique conteúdo pago antes da seleção. Jamais interrompa cuidados com oferta. Com direito ativo, libere a segunda jornada da fase, filtros por período, jornada e tipo, e estatísticas de semana, mês e período disponível. Respeite sempre a autorização individual. Se o titular sair, preserve o benefício na família original até o fim da vigência, sem transferência. O titular conserva a gestão comercial sem acesso aos dados da família. Não invente a política futura de renovação do canal real.
5. Ao cancelar renovação, preserve o período pago. No vencimento ou revogação, retire instruções pagas em todos os caminhos, inclusive link antigo, histórico, cache e tela aberta. Preserve a cronologia completa, inclusive práticas pagas, jardim, conquistas, metas, resumo, perfis, sincronização, direitos de privacidade e todo o percurso gratuito. Ofereça opção gratuita adequada. Verifique que a outra família permanece intacta.
6. Teste CB-02 com lote incompleto e completo simulado. A autorização de simulação só existe no ambiente de teste. Valide os cálculos de AV-04/05 com coortes fictícias, sem instrumentação real. Diferencie compra, renovação, restauração, pendência, cancelamento e reembolso. Testes e restaurações nunca contam como novas vendas.

**Passe quando** um administrador da família A consegue simular a contratação, perder a resposta, restaurar em outro dispositivo sem repetir a compra, praticar conteúdo adicional e cancelar. Verifique acesso antes e depois do vencimento, histórico intacto, familiar autorizado beneficiado, família B sem benefício, reembolso e saída do titular em cenários independentes.

## 10. Qualidade visual em todos os incrementos

Mantenha o Caderno de campo reconhecível em cada tela. Use a referência aprovada de composição, a implementação PM-02.5 e os tokens atuais. Corpo em tinta, fundo de papel quente, verde profundo, terracota para ênfase, títulos serifados, respiro, gravuras originais e separadores discretos. Reaproveite o sol e as aves de Brisa, a lua e estrelas de Trama e o ramo após a confirmação. Derive a linguagem do jardim desse traço, com composição legível para várias plantas. Não converta os nomes fictícios nas quatro faixas etárias reais.

Em Hoje, destaque nome, motivo, duração, rotina, materiais, cuidados e uma ação principal visível. Na leitura, dê prioridade à expressão e aos cuidados. No Jardim, mostre a mudança e o que a gerou. Em Família, deixe óbvio quem tem acesso a quê. Em Conta e Assinatura, mostre a situação atual e o efeito da ação antes de pedir confirmação. Revise abertura, ícone e identificação do ambiente de teste para eliminar vestígios genéricos do template, preservando a identidade do pacote e os direitos dos ativos.

Evite dashboards, cartões aninhados, gradientes artificiais, emojis decorativos, excesso de pílulas, mascotes genéricos, textos de marketing, pressão, ranking ou contagem regressiva. Escreva como quem orienta um adulto com pouco tempo. Use linguagem natural e curta em pt-BR. A criança participa longe do aparelho. Não sugira fluência garantida ou avaliação de capacidade infantil.

- Preserve áreas de toque de pelo menos 48 dp e ação principal de pelo menos 54 dp. Mantenha ordem de leitura, foco de volta ao acionador, semântica, teclado, áreas seguras e contraste. Teste largura lógica de 320 e 390 dp, altura compacta, texto normal e a 200%, nomes longos, teclado aberto e redução de movimento. Não trunque orientações nem oculte cuidados.
- Use seleção, entrada e abertura de ramo conforme a candidata de 140/170/360 ms quando cabível. Som, animação ou vibração nunca são a única forma de comunicar resultado. Sem celebração antes da gravação confirmada. Não repita celebrações no rebuild.
- Verifique carregamento, vazio, ausência de opção compatível, falta de rede, permissão negada, sessão vencida, conflito, erro, recuperação e sucesso. Todo controle visível executa uma ação real no ambiente de teste ou explica uma indisponibilidade legítima. Remova atalhos mortos, “em breve”, textos de placeholder e telas sem volta.
- Renderize e **inspecione** as telas alteradas. Confira capturas reais e, na falta de emulador, renderizações de widgets Flutter com tamanho e escala controlados. Corrija falhas, renderize novamente e compare. Uma árvore de semântica aprovada não comprova escuta de TalkBack ou qualidade de pronúncia. Registre separadamente verificações humanas pendentes.

## 11. Testes, recuperação do ambiente e entrega

### Rotina técnica

Descubra versões por `flutter --version`, `dart --version`, `flutter doctor -v`, `flutter devices`, `flutter emulators` e, se aplicável, `dotnet --info`. Use os equivalentes disponíveis no sistema do projeto. Evite tarefas Flutter concorrentes no mesmo cache. No Windows, se `adb` não estiver no PATH, confira o SDK local, `ANDROID_HOME`, `ANDROID_SDK_ROOT` e `platform-tools/adb.exe`. Se houver bloqueio de cache, identifique quem o detém. Não apague locks ativos nem encerre processos de terceiros. Prefira caminhos de sessão e ferramentas já instaladas. Uma janela invisível do emulador não é prova de que o Android está indisponível. Consulte dispositivos, estado de boot e captura.

Em `src/mobile`, use a sequência pertinente, substituindo o ID pelo do emulador dedicado verificado. Rode em separado os comandos com códigos de saída esperados diferentes. Formate os arquivos Dart alterados e confira a formatação sem modificar trabalho alheio.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze
flutter test
dart tool/validate.dart assets/catalog.json
dart tool/validate.dart assets/catalog.json --free-only
flutter test integration_test/journey_test.dart -d <id-do-emulador-de-teste>
flutter build apk --debug
```

No validador atual, saída 1 para o lote legado indica lacunas de cobertura esperadas, com 0/16 gratuitas e 0/16 adicionais no modo completo. Saída 2 significa entrada ou execução inválida e precisa de investigação. Saída 0 mede aprovação simulada. Acrescente uma verificação própria para o lote interno 16 + 16 e outra que comprove bloqueio comercial real. Não altere a auditoria para tornar o catálogo artificialmente verde.

Execute também os novos testes de integração, build e testes do servidor, migrações em banco vazio e com dados anteriores, testes de autorização negativa, falhas de transporte, reinício, leitura após atualização e o percurso real app → API → persistência → outro cliente. Documente os comandos exatos que efetivamente usou. Se utilizar .NET, valide restauração, compilação e testes dos projetos reais. Faça o teste de atualização e persistência nativa em instalação dedicada separada das integrações Flutter, que podem remover o app. Preserve a instalação durante o teste de reinício.

### Matriz final de aceite

Mantenha uma referência curta entre cada linha, teste, comando ou evidência temporária e resultado. Não aceite como prova apenas a existência de classes, telas ou botões. Para cada fluxo relevante, confira ao menos caminho normal, falha ou restrição e recuperação.

| ID | Prova observável |
| --- | --- |
| E01 | Instalação limpa sem servidor, perfil fictício manual sem data, primeiro uso gratuito sem login, sem prática de exemplo, retomada do onboarding. |
| E02 | Ensaio Brisa com histórico, ajuste para 1 minuto, apenas Despedida, retorno à escolha anterior. Só Descanso em Brisa resulta em lacuna, visita a Trama e adiamento sem crédito. |
| E03 | Três apoios, voz indisponível, reabertura offline, toque duplo, falha depois de gravar e repetição legítima. Confira armazenamento nativo após reinício. |
| E04 | Quatro fases, 16 + 16 internas, validações negativas, atualização, suspensão e retirada com ficha aberta, cache e histórico, expiração em 7 dias e recuperação. |
| E05 | Retornos em 0, 1, 2, 6 e 7 dias, sim/não/pular, dois adultos, nota e dificuldades independentes, preferências reduzidas, troca de fase e falta de material. |
| E06 | Exemplo de 29 sementes, planta após florescimento, oito conquistas, domingo registrado na segunda, edição entre semanas, exclusão e metas pausadas. |
| E07 | Dez práticas transferidas uma vez, dois adultos, duas crianças, duas famílias, convite inválido, compartilhamento gratuito, registro conjunto, sessões e recuperação. |
| E08 | Filas offline, expiração de 24 h, revogação com operação pendente, conflito, isolamento de dados e ausência de duplicação depois de reinício. |
| E09 | AC-01 a AC-18 e AP-01 a AP-24 conferidos individualmente, exportação protegida, revogação, exclusão, restauração, inatividade, suporte e privacidade de campos. |
| E10 | Lembretes recusados, configurados, agrupados e suprimidos por prática de outro adulto. Aviso antigo após revogação mantém acesso bloqueado. |
| E11 | Compra, falha, confirmação perdida, restauração, renovação, cancelamento, expiração, reembolso e saída do titular. Cronologia gratuita preservada e nenhuma cobrança real. |
| E12 | Telas inspecionadas nas dimensões e escalas pedidas, foco, movimento reduzido e retorno. Percurso final pelo APK sem depender de fixtures injetadas pelo teste Flutter. |

### Regra de encerramento

Faça uma última revisão do diff contra a base correta, `git diff --check`, status, regressões, arquivos não rastreados, ativos, licenças e configurações. Procure caminhos em que um botão não salva, um reinício perde o estado, um erro mostra sucesso, uma rota ignora a autorização ou uma captura aparenta funcionalidade inexistente. Corrija e repita a verificação afetada. Não desative testes, não afrouxe asserts e não substitua goldens sem comparar a mudança.

Mantenha somente o código, testes, scripts necessários e atualizações curtas dos documentos canônicos pertinentes. Use `.scratch/` ou armazenamento temporário ignorado para APKs, capturas, banco de teste, logs, checkpoint e evidências. Não versione este prompt. Entregue uma forma simples de iniciar o serviço e os dados de demonstração com um comando local documentado, sem alterar ambiente global ou depender de edição manual de banco. O APK deve abrir o gratuito com o serviço desligado e permitir testar o compartilhado quando ele estiver ligado.

**Conclua o objetivo somente com evidência da implementação integrada e das verificações internas.** Se algo executável faltar, continue. Para o aceite interno, uma integração externa explicitamente simulada pode passar no teste local se o fluxo completo e seus erros estiverem comprovados. A integração externa real continua pendente. Teste obrigatório não executado permanece pendente. Se um item depender exclusivamente de autorização externa, aguarde apenas nesse item e conclua todo o resto. Só encerre por bloqueio quando não houver próximo passo permitido. Se o orçamento terminar antes da conclusão, mantenha o estado retomável. Não declare o objetivo concluído para encerrar a sessão.

Ao final, responda em pt-BR com um resumo direto.

1. Estado real da versão interna, branch, worktree, base e último commit íntegro.
2. Caminho absoluto do APK debug, SHA do código do build e SHA-256 do arquivo se gerado. Identifique se corresponde ao estado final ou a uma etapa anterior.
3. Comandos testados para iniciar app, serviço e cenário de teste. Inclua roteiro de cinco minutos para começar vazio, observar jardim, testar outra sessão e simular assinatura.
4. Resultados reais da matriz E01–E12. Distinga verificado, falhou, parcialmente verificado e não executado. Informe quantidades e falhas observadas, sem percentuais estimados.
5. Separe defeitos técnicos pendentes, verificações humanas, integrações de produção e refinamentos opcionais. Liste o que impede uso com famílias e vendas. Se incompleto, indique o primeiro teste pendente e o caminho do checkpoint.

Agora inspecione o Git, confira o checkpoint e execute o primeiro item incompleto. Continue até alcançar o objetivo ou esgotar os caminhos autorizados.
