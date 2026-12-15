abstract final class Pt {
  static String consult(String title) => '$title · Apenas para consulta';
  static const conflict =
      'Os dados mudaram em outra janela. Recarregue e confira o que ficou salvo antes de continuar.';
  static const reload = 'Recarregar dados';
  static String reason(
    String goal,
    String routine,
    int minutes,
    bool fits,
    bool enabled,
  ) => [
    goal,
    if (!enabled) 'A rotina “$routine” não está disponível.',
    if (!fits) 'A duração passa do tempo disponível.',
    if (enabled && fits) 'Cabe na rotina “$routine”.',
    available(minutes),
  ].join(' ');
  static const welcome = 'Vamos começar?';
  static const draft =
      'Ensaio entre adultos com uma criança fictícia. Conteúdo sem revisão pedagógica. Não use com crianças.';
  static const local =
      'Sem conta. Se você apagar os dados, desinstalar o aplicativo ou perder o aparelho, perderá os registros locais.';
  static const choose = 'Escolha uma fase';
  static const phases = {
    'Brisa': 'Encontros do dia',
    'Trama': 'Histórias da casa',
  };
  static const loading = 'Abrindo seu caderno…';
  static const saving = 'Salvando…';
  static const failure =
      'Não foi possível verificar os dados locais. Tente de novo para continuar.';
  static const retry = 'Tentar de novo';
  static const suggested = 'Próxima atividade sugerida';
  static const open = 'Ver atividade';
  static const others = 'Outras atividades';
  static const back = 'Voltar';
  static const time = 'Tempo disponível';
  static const edit = 'Alterar tempo e rotina';
  static const routines = 'Rotinas disponíveis';
  static const apply = 'Aplicar';
  static const today = 'Hoje';
  static const noMatch =
      'Nenhuma atividade cabe neste tempo e nas rotinas escolhidas.';
  static const empty = 'Nenhuma ficha disponível neste aparelho.';
  static const unavailable = 'Faltam instruções ou cuidados nesta ficha.';
  static const materials = 'Sem materiais';
  static const history =
      'O ensaio começa com uma prática fictícia registrada há dois dias.';
  static const noPractice = 'Sem registro';
  static String duration(int m) => '$m min';
  static String available(int m) =>
      m == 1 ? '1 min disponível' : '$m min disponíveis';
  static String count(int n) => n == 0
      ? noPractice
      : n == 1
      ? '1 prática'
      : '$n práticas';

  static const explore = 'Explorar outra fase',
      home = 'Voltar à minha jornada',
      defer = 'Adiar',
      deferred = 'Tudo bem deixar para depois. Seu progresso continua aqui.',
      again = 'Escolher de novo',
      cancel = 'Cancelar escolha',
      change = 'Trocar',
      previous = 'Voltar à escolha anterior',
      other = 'Escolher outra',
      visit = 'Outra fase. Confira as condições antes de escolher.';
  static const record = 'Registrar experiência',
      repeat = 'Registrar outra experiência',
      question = 'Vocês fizeram esta atividade juntos?',
      yes = 'Sim, realizamos',
      yesterday = 'Ontem',
      pending = 'Registrando…',
      success = 'Experiência vivida',
      summary = 'Ver resumo',
      completed = 'Jornada concluída',
      missing = 'Falta completar',
      done = 'Concluído',
      explanation =
          'Vale também se adaptaram ou interromperam a atividade e houve participação. Não é preciso falar nem imitar.';
  static const resumeTitle = 'Continuar de onde parou?',
      unknown = 'A consulta não registra uma prática.',
      review = 'Apenas para consulta',
      noInterest = 'Esta história pede interesse pela narrativa.',
      noFarewell = 'Hoje não há despedida.',
      noWake = 'O despertar já passou.',
      rated = 'Você deu nota 5 à atividade.';
  static String resume(String title) => 'Retomar $title';
  static String progress(int count, int repeats, int chapters) =>
      '${Pt.count(count)} · $repeats ${repeats == 1 ? "repetição" : "repetições"} · $chapters de 2 capítulos';
  static String day(DateTime date) =>
      '${date.day.toString().padLeft(2, "0")}/${date.month.toString().padLeft(2, "0")}/${date.year}';
  static String unavailableRoutine(String name) =>
      'A rotina “$name” não está disponível.';
  static String tooLong(int m) => 'Agora há apenas $m min.';
  static String confirmTitle(String title, String when) => '$title · $when';
}
