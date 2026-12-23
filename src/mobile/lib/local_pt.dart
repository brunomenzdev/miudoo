import 'catalog.dart';
import 'practice.dart';
import 'weekly.dart';
import 'assessment.dart';
import 'suggestion.dart';

abstract final class LocalPt {
  static const personal = 'Minhas preferências';
  static String currentSupport(String style) => 'Apoio atual: $style';
  static const onlyMe =
      'Só você vê estas escolhas. A conta guarda o tipo de apoio nas fichas, sem registrar seu nível de inglês.';
  static const resetHint =
      'Redefinir limpa suas escolhas e deixa de usar as avaliações anteriores nas sugestões. O histórico e o jardim continuam.';
  static const signals = 'Rotinas com notas altas em dias diferentes';
  static const saveOptions = 'Guardar preferências';
  static const reminderProfiles =
      'Escolha os perfis para o aviso da conta. Desmarque um perfil e salve para pausar só os lembretes dele.';
  static const selectReminder =
      'Selecione pelo menos um perfil autorizado que já tenha uma prática na família.';
  static const grouped = 'Lembretes da conta';
  static String recipient(String family, String name) => '$family · $name';
  static const help = 'Ajuda e proteção';
  static const report = 'Sinalizar atividade';
  static const helpHint =
      'Canal interno de teste. Escolha o assunto para abrir um pedido sem nome ou dados da criança. Os pedidos ficam neste aparelho até o serviço confirmar o recebimento. Não há atendimento de emergência.';
  static const helpReceipt = 'Caixa de teste';
  static const syncHelp = 'Enviar pendências e consultar respostas';
  static const helpOffline =
      'Serviço indisponível. Tente de novo para conferir o recebimento.';
  static const helpCategory = {
    'content': 'Problema no conteúdo',
    'access': 'Acesso ou compartilhamento indevido',
    'protection': 'Preocupação com a proteção infantil',
    'account': 'Ajuda com a conta',
    'recovery': 'Recuperar a administração da família',
    'billing': 'Ajuda com a assinatura ou cobrança de teste',
    'privacy': 'Pedido de privacidade',
  };
  static const helpStatus = {
    'queued': 'Aguardando envio',
    'received': 'Recebido no serviço de teste',
    'safety': 'Na fila de proteção',
    'editorial': 'Na fila de revisão editorial',
    'support': 'Na fila de suporte',
    'payments': 'Na fila de suporte da assinatura',
  };
  static String reportVersion(int id, int version) =>
      'Ficha $id · versão $version';
  static const reminders = 'Lembretes de prática';
  static const reminderOffer =
      'Quer escolher um horário para lembrar das práticas? É opcional. Você também pode configurar depois em Hoje.';
  static const reminderHint =
      'Opcional. Um lembrete de teste por dia, só nesta caixa, se ainda não houver prática. Horário local, com silêncio das 21h às 7h. Ao ativar, autorize as notificações no Android.';
  static const reminderOn = 'Lembrete ativo';
  static const reminderOff = 'Lembrete desligado';
  static const activateReminder = 'Ativar lembrete';
  static const saveReminder = 'Guardar horário e dias';
  static const pauseReminder = 'Pausar lembrete';
  static const permissionDenied =
      'O Android não autorizou o lembrete. Você pode continuar sem ele ou ajustar a permissão nas configurações do aparelho.';
  static const reminderError =
      'Não foi possível conferir o lembrete. Tente de novo.';
  static const reminderInvalid =
      'Selecione pelo menos um dia e um horário entre 7h e 20h59.';
  static const week = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  static const noticeToday =
      'Se for um bom momento, há uma sugestão para hoje.';
  static String reminderTime(String time) => 'Horário · $time';
  static const brand = 'Miudoo';
  static const profile = 'Perfil';
  static const featured = 'Atividade do dia';
  static const actions = 'Opções da atividade';
  static const recent = 'Últimos 7 dias';
  static const savedToday = 'Vocês já brincaram hoje';
  static String preview(String phrase) => '“$phrase”';
  static const discoveries = 'Suas descobertas';
  static const openGarden = 'Ver jardim';
  static const firstSeed = 'Conheça o jardim';
  static const optionsTitle = 'O que combina com agora?';
  static const resumeNow = 'Ver sugestão';
  static const dayRecorded = 'Atividade realizada';
  static String dayLabel(DateTime day, bool done) =>
      '${week[day.weekday - 1]}, ${date(day)}${done ? ", $dayRecorded" : ""}';
  static String greeting(String name, bool done, int hour) => done
      ? 'Mais um momento com $name?'
      : hour < 12
      ? 'Vamos brincar com $name?'
      : hour < 18
      ? 'Que tal brincar com $name?'
      : 'Uma pausa com $name?';
  static String durationShort(int minutes) => '$minutes min';
  static String description(Entry item) => switch (item.goal) {
    'Ligar a saudação à presença do adulto.' =>
      'Um sorriso e um cumprimento em inglês para começar o dia.',
    'Anunciar a pausa.' => 'Uma frase tranquila para a hora de descansar.',
    'Nomear sons de fora.' => 'Descubram juntos os sons que vêm lá de fora.',
    'Associar som e gesto.' => 'Um gesto e um som viram brincadeira em inglês.',
    'Acolher quem chega.' =>
      'Uma forma carinhosa de dar boas-vindas em inglês.',
    'Marcar a despedida.' => 'Um jeito de dizer até logo em inglês.',
    'Localizar partes do corpo.' =>
      'Na hora de vestir, descubram palavras para as partes do corpo.',
    'Localizar objetos familiares.' =>
      'Uma nova palavra para algo que está bem perto.',
    'Oferecer uma escolha de ritmo.' =>
      'Brinquem com o ritmo e com as escolhas em inglês.',
    'Oferecer uma escolha tranquila.' =>
      'Duas possibilidades para um momento de descanso.',
    'Explorar direções.' =>
      'Um movimento simples para descobrir direções em inglês.',
    'Descrever trajetórias.' =>
      'As palavras acompanham o movimento da brincadeira.',
    'Narrar uma sequência.' =>
      'Uma frase em inglês para cada passo ao se vestir.',
    'Anunciar planos.' => 'A saída de casa começa com uma frase em inglês.',
    'Imaginar personagens.' => 'Que tal brincar de faz de conta em inglês?',
    'Imaginar um cenário.' => 'Um pouco de imaginação para encerrar o dia.',
    _ => item.goal,
  };
  static const whyNow = 'Por que agora?';
  static String match(Entry item, Moment moment) => [
    'Uma ideia para a rotina de vocês: ${item.routine.toLowerCase()}.',
    if (moment.minutes != null && moment.minutes! > 0)
      'Cabe nos ${moment.minutes} min que você informou.',
    if (moment.noMaterials) 'Não precisa de materiais.',
  ].join(' ');
  static const swap = 'Outra atividade';
  static const adjust = 'Ajustar para agora';
  static const justMinute = 'Só tenho 1 minuto';
  static const noMaterial = 'Estou sem materiais';
  static const simpler = 'Algo mais simples';
  static const variety = 'Variar a proposta';
  static const pause = 'Suspender esta sugestão';
  static const reactivate = 'Reativar sugestões';
  static const notReady = 'Este não é um bom momento';
  static const previous = 'Voltar à escolha anterior';
  static const resetNow = 'Usar condições habituais';
  static const directRecord = 'Já realizamos';
  static const allRoutines = 'Qualquer rotina';
  static const deferred = 'Deixar para depois';
  static const planning = 'Como quer retomar?';
  static const proceed = 'Continuar de onde paramos';
  static const review = 'Rever a atividade';
  static const replan = 'Refazer o planejamento';
  static const didIt = 'Sim, realizamos';
  static const didNot = 'Não realizamos';
  static const skip = 'Pular';
  static String yesterdayQuestion(String title) =>
      'Vocês realizaram “$title” ontem?';
  static String reasonNow(Reason reason) => switch (reason) {
    Reason.first => 'Uma primeira experiência curta na faixa escolhida.',
    Reason.equivalent => 'Outra forma de explorar o mesmo objetivo.',
    Reason.next => 'Uma opção para continuar a jornada na faixa escolhida.',
    Reason.variety => 'Você pediu uma proposta diferente.',
    Reason.liked => 'Uma experiência que recebeu uma nota positiva.',
    Reason.simpler => 'Uma das opções mais curtas para este momento.',
    Reason.repeat =>
      'Vocês já registraram essa experiência. Podem repeti-la se quiserem.',
    Reason.onlyOption =>
      'É a única opção compatível agora, mesmo depois da proposta de ontem.',
  };
  static String missing(GapReason? reason) => switch (reason) {
    GapReason.time => 'Não há outra opção que caiba neste tempo.',
    GapReason.materials => 'Não há outra opção sem materiais.',
    GapReason.routine => 'Não há uma atividade disponível para essa rotina.',
    GapReason.deferred =>
      'A escolha pode ficar para depois. Retome quando quiser.',
    GapReason.readiness =>
      'Vamos fazer uma pausa. Retome apenas se houver interesse e conforto.',
    GapReason.dismissed => 'Você já viu as opções disponíveis para agora.',
    GapReason.paused =>
      'As sugestões disponíveis estão suspensas nas preferências.',
    GapReason.unavailable =>
      'Não encontramos uma opção compatível com as preferências atuais.',
    _ => gap,
  };
  static const evaluate = 'Avaliar esta experiência';
  static const editAssessment = 'Editar avaliação';
  static const saveAssessment = 'Guardar avaliação';
  static const removeAssessment = 'Remover avaliação';
  static const visibility =
      'Responder é opcional. Se você compartilhar o percurso, a nota e a percepção de participação ficarão visíveis aos adultos autorizados. A dificuldade de condução e os detalhes ficam só com você.';
  static const score = 'Que nota você dá à atividade?';
  static const leading = 'Como foi conduzir a proposta?';
  static const participationQuestion =
      'Como pareceu a participação da criança nesta ocasião?';
  static const difficulties = [
    'Muito fácil',
    'Fácil',
    'Moderada',
    'Difícil',
    'Muito difícil',
  ];
  static const unknown = 'Não consegui perceber';
  static const useful = 'Foi útil para a rotina?';
  static const fun = 'Foi divertido?';
  static const yesNo = ['Sim', 'Não'];
  static const unselect = 'Toque novamente em uma resposta para desmarcá-la.';
  static String answer(Assessment a) => [
    if (a.score != null) 'Nota ${a.score}',
    if (a.leading != null)
      'Condução (privada) · ${difficulties[a.leading! - 1]}',
    if (a.participation != null)
      'Participação · ${[...difficulties, unknown][a.participation! - 1]}',
    if (a.useful != null) '$useful ${yesNo[a.useful! ? 0 : 1]}',
    if (a.fun != null) '$fun ${yesNo[a.fun! ? 0 : 1]}',
  ].join('\n');
  static const history = 'Histórico';
  static const emptyHistory =
      'Quando você confirmar uma vivência, ela aparecerá aqui.';
  static const previousDate = 'Escolher outra data';
  static const changeDate = 'Corrigir data';
  static const remove = 'Excluir registro';
  static const confirmRemoval = 'Confirmar exclusão';
  static const confirmChange = 'Confirmar nova data';
  static const cancel = 'Cancelar';
  static const accept = 'Confirmar prática';
  static const unavailable = 'Ficha indisponível. O registro foi preservado.';
  static const editGoal = 'Ajustar meta';
  static const goalTitle = 'Quantos dias por semana?';
  static const goalHint =
      'Conte cada dia uma vez, de segunda a domingo. Escolha um ritmo para a família. Você pode mudar ou pausar quando quiser.';
  static const skipGoal = 'Pular e usar 2 dias';
  static const pauseGoal = 'Pausar meta';
  static const paused = 'Meta pausada';
  static const awards = 'Conquistas';
  static const dismiss = 'Fechar confirmação';
  static const newAwards = 'Nesta prática';
  static const awardNames = [
    'Vivemos juntos',
    'Vamos de novo',
    'Primeiros passos',
    'Novas descobertas',
    'No nosso ritmo',
    'Criando raízes',
    'Um capítulo especial',
    'Floresceu',
  ];
  static String award(Milestone value) => awardNames[value.index];
  static String days(int count) => count == 1 ? '1 dia' : '$count dias';
  static String weekly(ProgressSummary p, DateTime now) =>
      'Nesta semana · ${days(p.days(now))}\n${p.plan.goal(now) == 0 ? paused : "Meta de ${days(p.plan.goal(now))}"}';
  static String totals(ProgressSummary p) =>
      'Atividades diferentes: ${p.garden.distinct} · Repetições: ${p.garden.repetitions}\nCapítulos: ${p.garden.chapters} · Jornadas: ${p.garden.journeys}\nDias de prática: ${p.garden.days} · Semanas com prática: ${p.weeks.length} · Semanas com meta alcançada: ${p.achievedWeeks}';
  static String date(DateTime day) =>
      '${day.day.toString().padLeft(2, "0")}/${day.month.toString().padLeft(2, "0")}/${day.year}';
  static String recordOn(String title, DateTime day) =>
      'Vocês realizaram “$title” em ${date(day)}?';
  static const diaryIntro = 'As descobertas que vocês viveram juntos.';
  static const diaryStart = 'A história de vocês começa aqui.';
  static const diaryUnavailable =
      'A atividade não está disponível no momento. Seu registro continua guardado.';
  static const reviewActivity = 'Rever atividade';
  static const fullSummary = 'Ver resumo completo';
  static const older = 'Ver experiências anteriores';
  static const clearFilters = 'Limpar filtros';
  static const firstTime = 'Primeira vez';
  static const repeated = 'Repetição';
  static String activity(Practice event, String? current) =>
      event.title ?? current ?? 'Atividade registrada';
  static String metric(int index, int n) => [
    n == 1 ? 'experiência' : 'experiências',
    n == 1 ? 'atividade' : 'atividades diferentes',
    n == 1 ? 'dia juntos' : 'dias juntos',
  ][index];
  static String memory(Practice event, bool first, bool rated) => [
    first ? firstTime : repeated,
    if (event.variation) 'Variação',
    if (rated) 'Com avaliação',
  ].join(' · ');
  static String recordedBy(String name) => 'Registro de $name';
  static String memoryDetail(Practice event) =>
      '${date(event.day)} · Capítulo ${event.chapter + 1}';
  static String diaryDay(DateTime day, DateTime now) {
    if (day == now) return today;
    if (day == now.subtract(const Duration(days: 1))) return yesterday;
    return '${day.day} de ${months[day.month - 1].toLowerCase()}${day.year == now.year ? "" : " de ${day.year}"}';
  }

  static String diaryDate(DateTime day, DateTime now) =>
      '${diaryDay(day, now)}, ${date(day)}';
  static String correctionTitle(DateTime? day) =>
      day == null ? 'Excluir este registro?' : 'Alterar para ${date(day)}?';
  static const recalculation = 'O jardim e as conquistas serão recalculados.';
  static String beforeCorrection(ProgressSummary p) =>
      'Antes · ${total(p.garden)}';
  static String afterCorrection(ProgressSummary p) =>
      'Depois · ${total(p.garden)}';
  static String changedAwards(ProgressSummary before, ProgressSummary after) =>
      'Conquistas: ${before.awards.length} → ${after.awards.length}';
  static const notice = 'Miudoo English · Teste interno';
  static const welcome = 'Bem-vindo ao Miudoo!';
  static const welcomeHint =
      'Pequenos momentos em família podem se transformar em grandes descobertas em inglês.';
  static const begin = 'Começar';
  static const nickname = 'Como podemos chamar seu pequeno?';
  static const name = 'Apelido';
  static const next = 'Continuar';
  static String born(String name) => 'Quando nasceu $name?';
  static const bornHint =
      'Assim podemos sugerir atividades para cada fase da infância.';
  static const month = 'Mês';
  static const year = 'Ano';
  static const months = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];
  static const availability = 'Quanto tempo cabe na sua rotina?';
  static const timeHint = 'Escolha um tempo por dia que funcione para vocês.';
  static const yourEnglish = 'Como está o seu inglês?';
  static const englishHint = 'Você também pode aprender enquanto ensina.';
  static const otherTime = 'Ver outras opções';
  static const custom = 'Personalizar';
  static const minutes = 'Minutos por dia';
  static String duration(int n) => '$n minutos';
  static const invalidMinutes = 'Digite minutos inteiros acima de zero.';
  static const pick = 'Escolha uma opção para continuar.';
  static const english = 'Qual é o seu nível de inglês?';
  static const levels = [
    'Não sei inglês',
    'Básico',
    'Intermediário',
    'Avançado',
    'Fluente',
  ];
  static const complete = 'Tudo pronto!';
  static String celebration(String name) =>
      'Que tal descobrir algo novo com $name hoje?';
  static const finish = 'Vamos começar!';
  static const translation = 'Tradução';
  static String progress(int n) => 'Etapa $n de 6';
  static const privacy = 'Sobre seus dados';
  static const intro =
      'Use apenas dados inventados. Conteúdo em revisão, exclusivo para adultos.';
  static const loss =
      'O perfil fica neste aparelho até você decidir compartilhá-lo. Desinstalar o app pode apagar os registros locais.';
  static const noAge =
      'Informe mês e ano no perfil para receber sugestões por idade.';
  static const skipBirth = 'Prefiro não informar';
  static const phase = 'Escolha uma faixa orientativa';
  static String band(String value) =>
      value == 'outside' ? outside : '${value.replaceAll('-', '–')} meses';
  static const outside = 'Fora das faixas do catálogo';
  static const uncovered =
      'Ainda não temos sugestões para essa idade. Ao explorar, confira a idade e os cuidados de cada atividade.';
  static const visit =
      'Exploração livre · Confira a faixa e as condições antes de escolher. A jornada principal não muda.';
  static const editProfile = 'Editar perfil';
  static const experience = 'Nossa experiência';
  static const dailyTime = 'Tempo disponível';
  static const myEnglish = 'Meu inglês';
  static const customization = 'Personalização';
  static const standardMode = 'Padrão';
  static const reducedMode = 'Reduzida';
  static const familyApp = 'Família e aplicativo';
  static const manageProfile = 'Gerenciar perfil';
  static const pausedActivities = 'Atividades pausadas';
  static const unsetAge = 'Faixa ainda não definida';
  static const unsetLevel = 'Não informado';
  static const autoAge = 'A faixa acompanha o mês e o ano de nascimento.';
  static const reviewRoutines =
      'Revise as rotinas que não estão disponíveis nesta faixa.';
  static const newBand =
      'Ao mudar de faixa, as rotinas anteriores serão removidas. Você pode escolher outras agora.';
  static const noRoutines =
      'Não há rotinas disponíveis para esta faixa no momento.';
  static const oldRoutines = 'Indisponíveis agora. Desmarque para remover.';
  static const calendarChanged =
      'A faixa mudou. Confira as rotinas antes de guardar.';
  static const resumeHint =
      'Marque as atividades que podem voltar às sugestões.';
  static const unavailablePaused =
      'Há atividades pausadas indisponíveis no catálogo atual.';
  static const resetReview =
      'Tempo, inglês, apoio, rotinas e personalização voltam ao padrão. As pausas serão removidas e as avaliações anteriores deixarão de orientar as sugestões.';
  static const resetKept =
      'Os dados da criança, o histórico e o progresso no Jardim serão mantidos.';
  static const discardQuestion = 'Descartar as alterações feitas nesta edição?';
  static const discard = 'Descartar alterações';
  static const savingProfile = 'Guardando alterações…';
  static const profileSaved = 'Alterações guardadas.';
  static const uncertainProfile =
      'Ainda não foi possível confirmar a gravação. Verifique o armazenamento e tente de novo para conferir o resultado.';
  static const reloadProfile =
      'Não foi possível reler o perfil. Verifique o armazenamento e tente de novo.';
  static const profileConflict =
      'O perfil mudou em outra edição. Confira os dados atuais e revise sua escolha antes de guardar novamente.';
  static const profileChanged = 'O perfil anterior não está mais disponível.';
  static const reviewCurrent = 'Dados atuais';
  static String aboutChild(String name) => 'Sobre $name';
  static String timePerDay(int n) => n == 0
      ? any
      : n == 1
      ? '1 minuto por dia'
      : '$n minutos por dia';
  static String routinesSummary(List<String> items) => switch (items.length) {
    0 => any,
    1 => items.first,
    2 => items.join(' e '),
    _ => '${items.take(2).join(', ')} e mais ${items.length - 2}',
  };
  static String editValue(String title, String value) =>
      '$title, $value, editar';
  static String pausedCount(int n) => '$pausedActivities · $n';
  static const settings = 'Perfil e preferências';
  static const clear = 'Limpar perfil local';
  static const clearTitle = 'Apagar perfil deste aparelho?';
  static const irreversible = 'Esta ação não pode ser desfeita.';
  static const clearWarning =
      'Serão apagados os dados da criança, as preferências, o histórico de práticas e avaliações e o progresso no Jardim. O plano semanal voltará ao padrão.';
  static const birth = 'Informar mês e ano';
  static const removeBirth = 'Continuar sem a data';
  static const invalidBirth = 'Informe mês e ano válidos, até o mês atual.';
  static const draftError =
      'Não foi possível salvar o cadastro. Verifique o armazenamento e tente de novo.';
  static const time = 'Tempo habitual';
  static const any = 'Sem preferência';
  static const routine = 'Rotinas preferidas';
  static const reduced = 'Usar menos personalização';
  static const reducedHint =
      'Ignorar notas e padrões de prática nas sugestões, mantendo a continuidade e as condições que você informou.';
  static const reset = 'Redefinir preferências';
  static String limit(int n) => n == 0 ? any : 'Até $n min';
  static const save = 'Guardar alterações';
  static const invalid = 'Digite um apelido.';
  static const legacy = 'Ensaio separado · Brisa e Trama';
  static const today = 'Hoje';
  static const explore = 'Explorar';
  static const exploreIntro = 'Pequenas descobertas para fazerem juntos.';
  static const emptyExplore = 'Não há atividades disponíveis agora.';
  static const emptyBand =
      'Ainda não há atividades nesta faixa. Você pode explorar outra idade.';
  static String momentTitle(String routine) => switch (routine.toLowerCase()) {
    arrival => 'Na chegada',
    farewell => 'Na despedida',
    'janela' => 'Na janela',
    'brincadeira' => 'Na hora de brincar',
    'descanso' => 'Na hora de descansar',
    'saída' => 'Na saída',
    _ => routine,
  };
  static String exploreFacts(Entry item) =>
      '${durationShort(item.minutes)} · ${item.materials}';
  static String exploreLabel(Entry item) => '${item.name}. ${facts(item)}';
  static const garden = 'Jardim';
  static const waitingSeed =
      'Quando vocês viverem a primeira atividade, ela vira uma semente aqui.';
  static const newFlower = 'Mais uma flor no jardim.';
  static const newLeaf = 'O jardim ganhou uma folha.';
  static const gardenGrew = 'O jardim cresceu mais um pouco.';
  static const gardenDetails = 'Ver detalhes';
  static const thisWeek = 'Nesta semana';
  static const weekNames = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];
  static String practiceDay(int index, bool active) =>
      '${weekNames[index]}, ${active ? "com prática" : "sem registro"}';
  static String weekCount(int count, int goal) =>
      goal == 0 ? '${days(count)} · $paused' : '$count de ${days(goal)}';
  static const achieved = 'Meta alcançada';
  static const seedsLabel = 'sementes',
      experiencesLabel = 'vivências',
      chaptersLabel = 'capítulos';
  static String gardenDescription(Garden g) =>
      '${g.seeds} ${g.seeds == 1 ? "semente" : seedsLabel}, ${g.practices} ${g.practices == 1 ? "vivência" : experiencesLabel}, ${g.chapters} ${g.chapters == 1 ? "capítulo" : chaptersLabel}';
  static String repetitions(int count) => 'Repetições: $count';
  static const back = 'Voltar';
  static const retry = 'Tentar novamente';
  static const error =
      'Não foi possível confirmar os dados. Tente novamente antes de continuar.';
  static const gap = 'Esta atividade não está disponível agora.';
  static String equivalent(Entry item) => 'Abrir alternativa · ${item.name}';
  static const read = 'Começar atividade';
  static const resume = 'Retomar a vivência';
  static const change = 'Trocar atividade';
  static const participation =
      'Se vocês adaptaram a proposta ou pararam mais cedo, vale registrar quando houve participação.';
  static const yesterday = 'Ontem';
  static const arrival = 'chegada';
  static const farewell = 'despedida';
  static const bedtime = {'dormir', 'ao dormir', 'noite'};
  static const meals = {'na refeição', 'ao comer'};
  static const baths = {'no banho', 'ao tomar banho'};
  static const example = 'Outra expressão para o mesmo momento';
  static const pronunciation = 'Ouvir pronúncia';
  static const replay = 'Ouvir de novo';
  static const vary = 'Outra expressão';
  static const original = 'Voltar à original';
  static const journey = 'Jornada';
  static const noJourneys =
      'Ainda não há jornadas disponíveis para este perfil.';
  static const chapterGap = 'Sem atividades disponíveis no momento.';
  static const historical = 'No histórico';
  static const anotherOption = 'Outra opção';
  static const availableChapter = 'Disponível';
  static const chooseActivity = 'Escolha uma atividade.';
  static String finished(String name) => 'Vocês concluíram $name!';
  static String chapter(int index, bool done) =>
      'Capítulo ${index + 1}${done ? " · Concluído" : ""}';
  static String advance(int completed) =>
      '$completed de ${Garden.chapterIndices.length} capítulos concluídos';
  static String frequency(int count) =>
      count == 1 ? 'Já fizemos' : '$count vezes';
  static String journeyActivity(
    String title,
    Entry item,
    String? status,
    bool repeat,
  ) => [title, facts(item), ?status, if (repeat) 'Pode repetir'].join('. ');
  static String actionStep(Entry item) => '${item.action} a expressão.';
  static String nextStep(Entry item) {
    final rest = item.end.replaceFirst(RegExp(r'^e '), '');
    return '${rest[0].toUpperCase()}${rest.substring(1)}';
  }

  static String experienceTotal(int count) => count == 1
      ? 'A primeira descoberta de vocês!'
      : 'Mais uma descoberta juntos!';
  static String experienced(String activity) =>
      'Vocês fizeram “$activity” juntos?';
  static String registrationDate(DateTime day) =>
      'Registrar a experiência de ${date(day)}';
  static const confirm = 'Sim, fizemos juntos';
  static const checkingRecord = 'Vamos conferir o registro?';
  static const notYet = 'Ainda não';
  static const enjoy = 'Aproveitem esse momento!';
  static const returnToRecord = 'Já terminamos';
  static const beginMoment = 'Começar o momento';
  static const alreadyDone = 'Já fizemos esta atividade';
  static const when = 'Quando vocês fizeram?';
  static const options = 'Outras opções';
  static const localCopy =
      'Não foi possível atualizar. Você pode usar a ficha salva neste aparelho.';
  static const careTitle = 'Cuidados';
  static const revisit = 'Rever atividade';
  static const done = 'Que bom que vocês brincaram juntos!';
  static const reason = 'Uma opção curta da faixa escolhida, sem materiais.';
  static String putAway(String? name) => name == null
      ? 'Guarde o celular e brinque em família.'
      : 'Guarde o celular e brinque com $name.';
  static String facts(Entry e) =>
      '${e.minutes} min · ${e.routine} · ${e.materials}';
  static String total(Garden g) =>
      'Sementes: ${g.seeds} · Práticas: ${g.practices}';
  static String growth(String name, Garden g) =>
      '$name · ${g.growth(name) == 1 ? "1 registro" : "${g.growth(name)} registros"} · ${g.flowered(name) ? "Em flor" : "Em crescimento"}';
}
