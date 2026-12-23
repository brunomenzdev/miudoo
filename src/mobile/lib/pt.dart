import 'catalog.dart';
import 'recommend.dart';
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

extension Reading on Entry {
  String get meta => '$minutes min  ·  $routine  ·  $materials';
  String get phrase => '“$en”';
  String get steps => '$action $phrase ($translation)$ending';

  String get ending => end == '.' ? '.' : ' $end';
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
      if (minutes > j.minutes)
        j.minutes == 1
            ? 'Agora só há um minuto.'
            : 'A atividade leva $minutes min. Você tem ${j.minutes} min.',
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
  final n = j.total;
  final repeats = j.repeats;
  final done = phase.chapters.where(j.completed).length;
  return '${n == 0 ? "0 práticas" : practices(n)} · $repeats ${repeats == 1 ? "repetição" : "repetições"} · $done de 2 capítulos';
}

abstract final class Pt {
  static String missing(String moment) =>
      '$moment · Sem opções disponíveis. Você pode adiar.';
  static const catalogError =
      'Não foi possível verificar o catálogo. Seu histórico continua disponível.';
  static const expired =
      'Atualize o catálogo para abrir as instruções. Seus registros continuam disponíveis.';
  static const unavailable =
      'Ficha indisponível. Escolha outra atividade ou deixe para depois.';
  static const gapInGroup =
      'Não há outra opção disponível para este capítulo. Você pode adiar.';
  static const invalidCatalog =
      'Não foi possível aplicar a atualização. Mantivemos o catálogo anterior.';
  static const refresh = 'Verificar catálogo local';
  static const pending = 'Em aberto';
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
  static const numberedPause = '3. $pause';
  static const participation = 'A criança pode participar sem falar ou imitar.';
  static const pause = 'Faça uma pausa. $participation';
  // Only omit the generic pause for the complete, known catalog instruction.
  static String finalStep(String end) =>
      end == 'e faça uma pausa, sem pedir resposta.' ? participation : pause;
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
