abstract final class Pt {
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
}
