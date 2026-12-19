abstract final class PrivacyPt {
  static const lock = 'Bloqueio do caderno';
  static const enableLock = 'Ativar bloqueio do app';
  static const disableLock = 'Desativar bloqueio do app';
  static const credential = 'Confirmar identidade no aparelho';
  static const noCredential =
      'Configure um bloqueio de tela no Android para usar a proteção do app.';
  static const lockHint =
      'O Android pedirá a credencial deste aparelho ao abrir o caderno ou voltar ao app. Miudoo não recebe sua senha.';
  static const notConfirmed = 'Confirmação não concluída. Tente novamente.';
  static const manage = 'Acessos e exclusões';
  static const pending =
      'Aguardando concordância de todos os administradores. Cada pessoa deve confirmar com seu próprio código.';
  static const approved = 'Sua confirmação já foi registrada.';
  static const protected =
      'Ação protegida. O último administrador precisa transferir a administração ou encerrar a família. Durante uma contestação, aguarde a análise.';
  static const held =
      'Operações administrativas suspensas. Contestação encaminhada à caixa de proteção para análise humana.';
  static const routed = 'Pedido recebido pela fila de proteção.';
  static const retry =
      'Volte à família e confira o estado atual antes de tentar novamente.';
  static const confirm = 'Confirmar com novo código';
  static const cancel = 'Voltar sem alterar';
  static const targets = 'Confira as pessoas e os perfis antes de confirmar.';
  static const actions = {
    'account': 'Excluir minha conta',
    'family': 'Encerrar família',
    'child': 'Excluir perfil',
    'leave': 'Sair desta família',
    'dispute': 'Contestar operação',
    'promote': 'Transferir poderes de administração',
    'grants': 'Alterar perfis autorizados',
    'removeAdmin': 'Remover administrador',
  };
  static const effects = {
    'account': 'A conta e as sessões serão excluídas. Suas práticas nas famílias ficarão sem identificação pessoal. O caderno local permanece neste aparelho.',
    'family': 'Todos perderão o acesso. Perfis, práticas e convites desta família serão excluídos. Outras famílias e contas permanecem.',
    'child': 'O perfil, as práticas, o jardim e as metas serão excluídos para todos. Esta ação não pode ser desfeita.',
    'leave': 'Você perderá o acesso aos perfis desta família. As práticas ficam sem sua identificação.',
    'dispute': 'A gestão da família e as exclusões ficarão suspensas para análise humana de teste. O aplicativo não decide quem tem guarda.',
    'promote': 'A pessoa poderá administrar todos os perfis, dados e acessos. Você continuará na administração até sair.',
    'grants': 'Somente os perfis marcados ficarão disponíveis. O acesso anterior será invalidado.',
    'removeAdmin': 'Todos os administradores, inclusive a pessoa afetada, devem concordar com a remoção. As práticas permanecem.',
  };
  static String target(String action, String name) =>
      '${actions[action]} · $name';
  static const title = 'Privacidade e sessões';
  static const purpose =
      'Ensaio de privacidade · versão 1. O contato verifica o acesso. O apelido distingue os perfis e o mês de nascimento opcional orienta a fase. Práticas e metas mantêm o percurso. Não informe dados reais.';
  static const visibility =
      'Na família, os participantes autorizados veem as práticas, a nota e a participação. A dificuldade de condução fica com quem respondeu. Só administradores veem o nascimento e podem exportar a família.';
  static const retention =
      'O caderno local fica neste aparelho até a limpeza. Sem uma cópia, a perda do aparelho pode impedir a recuperação. O histórico compartilhado acompanha o perfil ativo. Após 24 meses sem uso relevante, começa o processo de encerramento. Para pedir ajuda, abra Ajuda e proteção no caderno local.';
  static const terms =
      'Termos de ensaio v1 · usar somente perfis fictícios, com supervisão adulta e sem cobrança.';
  static const accept = 'Aceitar termos de ensaio';
  static const read = 'Registrar ciência da política de ensaio';
  static const optional = 'Usar avaliações e padrões na sugestão familiar';
  static const withdraw = 'Desativar personalização sem apagar o histórico';
  static const saved = 'Alteração confirmada.';
  static const account = 'Minha conta';
  static const devices = 'Sessões abertas';
  static const current = 'Este aparelho';
  static const remote = 'Outra sessão';
  static const close = 'Encerrar esta sessão';
  static const all = 'Encerrar todas as sessões';
  static const closeHint =
      'Será preciso entrar de novo. O caderno local continuará neste aparelho.';
  static const contact = 'Trocar contato';
  static const next = 'Novo endereço @example.test';
  static const requestBoth = 'Pedir códigos nos dois endereços';
  static const nextPin = 'Código do novo contato';
  static const oldPin = 'Código do contato atual';
  static const change = 'Alterar contato e encerrar outras sessões';
  static const export = 'Exportar meus dados';
  static const family = 'Incluir a família selecionada';
  static const request = 'Pedir código de confirmação';
  static const prepare = 'Autorizar download por até 24 horas';
  static const authorized =
      'Download autorizado. Escolha o formato e salve em um local privado.';
  static const localHint =
      'Escolha um destino privado no aparelho. Os arquivos salvos por você ficam fora da proteção do app.';
  static const hint =
      '$localHint A autorização termina com a sessão, a perda de acesso ou o vencimento.';
  static const report = 'Salvar relatório em texto';
  static const json = 'Salvar arquivo JSON';
  static const exported = 'Arquivo salvo no destino escolhido.';
  static const local = 'Exportar este caderno local';
  static const failed =
      'Não foi possível salvar o arquivo. Escolha outro destino ou renove a autorização.';
  static const returnToAccount = 'Voltar à conta';
  static const locked = 'Confirme a conexão para consultar a conta.';
  static String declared(String date) =>
      'Maioridade e autoridade declaradas em $date';
  static String evidence(String text, String date) => '$text · v1 · $date';
  static String localText(
    String name,
    String phase,
    String total,
    String events,
  ) => 'Miudoo English · Ensaio local\n$name · $phase\n$total\n$events';
}
