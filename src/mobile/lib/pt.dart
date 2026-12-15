import 'journal.dart';

const phases = ['Brisa', 'Trama'];
const journeys = ['Encontros do dia', 'Histórias da casa'];
const moments = ['Ao acordar', 'Despedida', 'Leitura', 'Descanso'];
const supports = ['Direto', 'Passo a passo', 'Expressões'];
const days = ['Hoje', 'Ontem'];
const warning =
    'Ensaio entre adultos com uma criança fictícia. Rascunho sem revisão pedagógica. Não use com crianças.';
const loss =
    'Os registros ficam só neste aparelho. Você perde os dados se apagar o armazenamento do app, desinstalar ou perder o aparelho.';
const audioError =
    'Áudio indisponível. Você pode ler a frase ou tentar de novo.';
const retry = 'Tentar de novo',
    summary = 'Ver resumo',
    register = 'Registrar experiência',
    later = 'Adiar',
    back = 'Voltar',
    home = 'Voltar para Hoje',
    cancel = 'Cancelar escolha de hoje',
    explore = 'Explorar outra fase',
    origin = 'Voltar à minha jornada',
    adjust = 'Ajustar tempo e rotina',
    confirm = 'Sim, realizamos',
    again = 'Registrar outra experiência';
const notes = [
  (
    name: "Bom dia, sol",
    goal: "Associar a saudação ao começo do dia.",
    action: "Ao receber a criança, diga",
    en: "Good morning, sunshine!",
    translation: "Bom dia, meu sol!",
    end: "e faça uma pausa.",
    care: "Com a criança tranquila, fique por perto. Pare se ela se afastar ou demonstrar desconforto.",
    cue: "A new day! · Um novo dia!",
  ),
  (
    name: "Olá, manhã",
    goal: "Apresentar uma saudação ao despertar.",
    action: "Ao se aproximar, acene e diga",
    en: "Hello there!",
    translation: "Oi, tudo bem?",
    end: ".",
    care: "Espere a criança acordar tranquila, permaneça junto e pare se ela virar o rosto ou se incomodar.",
    cue: "You’re awake! · Você acordou!",
  ),
  (
    name: "Tchau, mão",
    goal: "Ligar uma despedida ao gesto.",
    action: "Quando alguém sair, acene com sua própria mão e diga",
    en: "Bye-bye!",
    translation: "Tchau!",
    end: ".",
    care: "Com a criança tranquila, fique junto dela. Pare se ela se afastar ou se incomodar.",
    cue: "Time to go! · Hora de ir!",
  ),
  (
    name: "Até logo",
    goal: "Apresentar uma despedida breve.",
    action: "Quando alguém sair, diga",
    en: "See you soon!",
    translation: "Até logo!",
    end: "e dê tempo para a reação espontânea.",
    care: "Com a criança tranquila, acompanhe de perto e pare se ela recuar ou demonstrar desconforto.",
    cue: "Bye! · Tchau!",
  ),
  (
    name: "Onde está a lua?",
    goal: "Nomear a lua numa história.",
    action: "Ao contar de memória uma cena de noite, pergunte",
    en: "Where’s the moon?",
    translation: "Onde está a lua?",
    end: "e desenhe um círculo no ar.",
    care: "Só se houver interesse pela narrativa. Fique junto e pare se a criança se desinteressar ou se incomodar.",
    cue: "Look up! · Olhe para cima!",
  ),
  (
    name: "Uma estrela",
    goal: "Nomear um elemento do céu.",
    action: "Na história de memória, diga",
    en: "Look, a star!",
    translation: "Olha, uma estrela!",
    end: "e aponte para o alto.",
    care: "Com interesse pela narrativa, acompanhe de perto. Pare se a criança se afastar ou se incomodar.",
    cue: "What’s that? · O que é aquilo?",
  ),
  (
    name: "Casa quieta",
    goal: "Associar o silêncio à cena narrada.",
    action: "Na pausa para descansar, conte que a casa adormeceu e diga",
    en: "It’s quiet.",
    translation: "Está tudo quieto",
    end: ".",
    care: "Só com interesse pela narrativa e a criança acordada. Fique junto e pare ao primeiro sinal de sono ou desconforto.",
    cue: "The house is asleep. · A casa dormiu.",
  ),
  (
    name: "Boa noite",
    goal: "Marcar o fim de uma história.",
    action: "Ao encerrar a cena de descanso, diga",
    en: "Good night, moon!",
    translation: "Boa noite, lua!",
    end: "em voz baixa.",
    care: "Com a criança acordada e interessada na narrativa, permaneça junto. Pare se ela se incomodar ou ficar sonolenta.",
    cue: "It’s late. · Está tarde.",
  ),
];

extension Reading on Entry {
  String get name => notes[id].name;
  String get routine => moments[chapter];
  String get care => notes[id].care;
  String get meta => '$minutes min  ·  $routine  ·  Sem materiais';
  String get phrase => '“${notes[id].en}”';
  String get steps {
    final n = notes[id];
    return '${n.action} $phrase (${n.translation})$ending';
  }

  String get ending => notes[id].end == '.' ? '.' : ' ${notes[id].end}';
  String reason(Journal j) {
    if (phase != j.phase) {
      return phase == Phase.story
          ? 'Esta história pede interesse pela narrativa.'
          : 'Esta fase pede um momento tranquilo ao acordar ou na despedida.';
    }
    final issues = [
      if (!j.routines.contains(chapter))
        const [
          'O despertar já passou.',
          'Hoje não há despedida.',
          'Hoje não há leitura.',
          'Hoje não há descanso.',
        ][chapter],
      if (minutes > j.minutes) 'Agora só há um minuto.',
    ];
    if (issues.isNotEmpty) return issues.join(' ');
    return 'Cabe no tempo disponível para este momento. ${j.rated == id
        ? "Você deu nota 5 à atividade."
        : j.count(id) == 0
        ? "Vocês ainda não registraram esta atividade."
        : "Vocês já fizeram esta atividade."}';
  }
}

String available(int minutes) =>
    minutes == 1 ? '1 min disponível' : '$minutes min disponíveis';
String practices(int n) => n == 0
    ? 'Sem registro'
    : n == 1
    ? '1 prática'
    : '$n práticas';
String totals(Journal j, Phase phase) {
  final items = catalog.where((e) => e.phase == phase);
  final n = items.fold(0, (v, e) => v + j.count(e.id));
  final repeats = n - items.where((e) => j.count(e.id) > 0).length;
  final done = phase.chapters.where(j.completed).length;
  return '${n == 0 ? "0 práticas" : practices(n)} · $repeats ${repeats == 1 ? "repetição" : "repetições"} · $done de 2 capítulos';
}

abstract final class Pt {
  static const brand = 'Miudoo English';
  static const registering = 'Registrando…';
  static const saving = 'Salvando…';
  static const opening = 'Abrindo o caderno…';
  static const checkRecords = 'Vamos conferir os registros';
  static const stale =
      'O caderno mudou em outra sessão. Reabra para conferir o que ficou salvo.';
  static const unreadable =
      'Não foi possível conferir os dados locais. As alterações estão pausadas até a verificação.';
  static const reopen = 'Reabrir caderno';
  static const rehearsal = 'Ensaio interno';
  static const selectPhase = 'Escolha uma fase';
  static const breezeInfo =
      'Com companhia e tranquilidade, ao acordar ou na despedida.';
  static const storyInfo =
      'Com companhia e interesse por histórias, na leitura ou no descanso.';
  static const priorHistory = 'Com prática anterior';
  static const noHistory = 'Sem histórico';
  static const phaseHint = 'Selecione Brisa ou Trama para continuar.';
  static const begin = 'Começar';
  static const visitTitle = 'Explorando outra fase';
  static const storyLimit =
      'Estas histórias pedem interesse pela narrativa. Explore só para consulta.';
  static const breezeLimit =
      'Estas atividades pedem tranquilidade ao acordar ou na despedida. Explore só para consulta.';
  static const fiveMinutes = '5 min';
  static const oneMinute = '1 min';
  static const momentTitle = 'Momentos disponíveis';
  static const showOptions = 'Ver opções';
  static const resumeTitle = 'De onde pararam';
  static const resumeNote = 'A consulta não registra uma prática.';
  static const chooseOther = 'Escolher outra';
  static const deferredTitle = 'Tudo bem deixar para depois.';
  static const kept = 'Seu progresso continua aqui.';
  static const restart = 'Escolher de novo';
  static const activityQuestion = 'Qual atividade vocês fizeram juntos?';
  static const participationQuestion = 'Vocês fizeram esta atividade juntos?';
  static const adapted =
      'Vale também se adaptaram ou pararam antes do fim e a criança participou.';
  static const recorded = 'Experiência vivida';
  static const summaryTitle = 'Resumo da jornada';
  static const finished = 'Jornada concluída';
  static const doneChapter = 'Capítulo concluído';
  static const pendingChapter = 'Em aberto · escolha uma das duas';
  static const suggested = 'Cabe na rotina';
  static const repeat = 'Para repetir';
  static const putAway =
      'Quando estiver pronto, guarde o celular. A criança não precisa olhar para a tela.';
  static const timeTitle = 'Tempo disponível';
  static const dayTitle = 'Quando foi?';
  static const rehearsalHistory = 'Ponto de partida';
  static const guide = 'Como fazer';
  static const choicesHint = 'Escolha só os momentos que cabem hoje.';
  static const noCards = 'Não há fichas locais';
  static const reload = 'Recarregar';
  static const noMatch = 'Nenhuma atividade cabe agora';
  static const adjustHint =
      'Confira os momentos disponíveis e o tempo de cada opção.';
  static const viewActivity = 'Ver atividade';
  static const alternatives = 'Outras atividades';
  static const previousChoice = 'Voltar à escolha anterior';
  static const pause =
      '3. Faça uma pausa. A criança pode participar sem falar ou imitar.';
  static const playingAudio = 'Reproduzindo…';
  static const listen = 'Ouvir';
  static const why = 'Por que esta atividade?';
  static const draft = 'Rascunho · revisão pendente';
  static const swap = 'Trocar';
  static const alternative = 'Outra possibilidade';
  static String resume(String title) => 'Retomar $title';
  static String consult(String reason) => 'Só para consulta · $reason';
  static String phaseLabel(bool visiting, Phase phase) =>
      '${visiting ? "Visita" : "Fase"} ${phases[phase.index]}';
}
