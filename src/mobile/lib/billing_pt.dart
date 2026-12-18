abstract final class BillingPt {
  static const summary = 'Resumo do período';
  static const filter = 'Filtrar registros';
  static const periods = ['Todo o histórico', 'Semana atual', 'Mês atual'];
  static const kinds = ['Todas as práticas', 'Primeira vez', 'Repetição'];
  static const journeys = 'Todas as jornadas';
  static const empty = 'Nenhuma prática nesta seleção.';
  static String info(String journey, int chapter, bool first) =>
      '$journey · Capítulo ${chapter + 1} · ${kinds[first ? 1 : 2]}';
  static String detail(
    int practices,
    int distinct,
    int repeats,
    int days,
    int weeks,
    int chapters,
    int journeys,
    int seeds,
  ) =>
      'Práticas: $practices · Atividades diferentes: $distinct · Repetições: $repeats\nDias com prática: $days · Semanas com prática: $weeks\nCapítulos concluídos: $chapters · Jornadas concluídas: $journeys\nSementes novas: $seeds';
  static String awards(String titles) => 'Conquistas no período · $titles';
  static const title = 'Assinatura familiar';
  static const manage = 'Minhas compras de teste';
  static const channel = 'Simulação local · sem débito';
  static const coverage =
      'Miudoo English para todos os perfis e adultos autorizados desta família. Inclui outra jornada por fase, filtros e estatísticas. O acesso aos perfis continua sujeito às permissões.';
  static const period =
      'Renovação automática mensal. Quem confirmar será titular. Somente o titular pode cancelar a renovação. O acesso continua até o fim do período. Neste ensaio, sair da família desliga a renovação.';
  static const restoreHint =
      'Para recuperar o acesso em outro aparelho, entre na sua conta e restaure nesta família. A restauração não inicia uma compra.';
  static const blocked =
      'O lote de teste está incompleto. A jornada gratuita continua disponível.';
  static const verify = 'Consultar situação';
  static const restore = 'Restaurar nesta família';
  static const buy = 'Simular assinatura mensal';
  static const confirm = 'Confirmar simulação sem débito';
  static const unknown =
      'Sem confirmação. Consulte ou restaure antes de tentar outra compra.';
  static const denied = 'Confira sua sessão e o acesso à família.';
  static const exercise = 'Cenário do provedor de teste';
  static const holder = 'Você gerencia esta simulação.';
  static const another = 'Somente o titular pode gerenciar a renovação.';
  static const noOrders = 'Nenhuma compra simulada nesta conta.';
  static const paid = 'Jornada adicional · assinatura';
  static const locked =
      'Esta ficha exige assinatura vigente. A prática continua no histórico.';
  static const availableFree = 'Ver uma opção gratuita';
  static const outside =
      'O benefício permanece na família original até o fim do período. Este painel não dá acesso aos perfis.';
  static const commands = {
    'approve': 'Confirmar pagamento simulado',
    'fail': 'Simular falha',
    'renew': 'Simular renovação',
    'decline': 'Simular falha de renovação',
    'cancel': 'Cancelar renovação',
    'refund': 'Simular reembolso',
    'expire': 'Simular vencimento',
  };
  static const scenarios = {
    'approve': 'Confirmação automática',
    'lost': 'Perder resposta após confirmação',
    'pending': 'Aguardar retorno manual',
    'unknown': 'Resultado desconhecido',
    'fail': 'Falha de pagamento',
  };
  static const states = {
    'free': 'Plano gratuito',
    'pending': 'Aguardando confirmação',
    'unknown': 'Resultado desconhecido',
    'failed': 'Pagamento não confirmado. Confira a situação antes de tentar novamente.',
    'active': 'Assinatura vigente',
    'cancelled': 'Renovação cancelada',
    'expired': 'Período encerrado',
    'refunded': 'Reembolso simulado · benefício encerrado',
    'renewalFailed':
        'Renovação recusada. Consulte a situação ou restaure o acesso.',
  };
  static String price(int cents) =>
      'Preço fictício · R\$ ${cents ~/ 100},${(cents % 100).toString().padLeft(2, "0")} por mês';
  static String until(String date) => 'Fim do período · $date';
  static String payer(String name) => 'Titular · $name';
  static String item(String name) => '$name · assinatura';
  static String order(String date) => 'Simulação de $date';
}
