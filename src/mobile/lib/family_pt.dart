abstract final class FamilyPt {
  static const accountOffer =
      'Quer guardar uma cópia ou compartilhar as práticas?';
  static const accountBenefit =
      'Com uma conta gratuita você pode recuperar o percurso em outro aparelho e convidar quem cuida com você. Se preferir continuar só aqui, poderá abrir Família e conta depois.';
  static const localOnly = 'Continuar só neste aparelho';
  static const notices = 'Avisos de serviço';
  static const noNotices = 'Nenhum aviso nos últimos 30 dias.';
  static const noticeKinds = {
    'login': 'Segurança · Novo acesso à conta',
    'contact': 'Segurança · Contato alterado',
    'export': 'Privacidade · Exportação autorizada',
    'billing': 'Cobrança de teste · Atualização na assinatura',
    'joined': 'Família · Convite aceito',
    'access': 'Família · Acesso atualizado',
  };
  static String serviceNotice(String kind, bool read, String when) =>
      '${read ? "Lido" : "Novo"} · $when\n${noticeKinds[kind] ?? notices}';
  static const sharedRoutine = 'Rotinas habituais deste perfil';
  static const routineHint =
      'Visíveis para quem cuida deste perfil. Cada adulto pode ajustar a rotina para agora ou escolher outras em Minhas preferências.';
  static const materials = 'Sugerir só atividades sem materiais para a família';
  static const materialsHint =
      'Vale para todos os perfis. Cada adulto pode mudar essa escolha em Ajustar para agora.';
  static String sentBy(String name) => 'Convite de $name';
  static String expires(String date) => 'Válido até $date';
  static String scope(bool admin, Iterable<String> profiles) => admin
      ? 'Administração · Todos os perfis atuais e futuros'
      : 'Cuidados · ${profiles.join(", ")}';
  static const resend = 'Reenviar convite';
  static const replaceInvite =
      'O convite anterior perderá a validade. O novo convite valerá por sete dias.';
  static const permissions =
      'Para alterar permissões, abra Minhas famílias e depois Privacidade e sessões.';
  static String confirmed(String name, String date, int seeds) =>
      'Prática confirmada na família · $name · $date. ${seeds == 0 ? "A planta cresceu. As sementes desta atividade já foram somadas nesse dia." : "A planta cresceu e o jardim ganhou $seeds sementes."}';
  static const accessChanged =
      'Envio guardado neste aparelho. Confira o acesso ao perfil e ao plano antes de sincronizar de novo.';
  static String pendingEvent(String name, String date) => '$date · $name';
  static const combine = 'Revisar práticas locais';
  static const keepLocal = 'Manter separado';
  static const requestReview = 'Solicitar revisão';
  static const reviewHint =
      'O caderno local permanece separado. Só as práticas enviadas e aprovadas entrarão no perfil selecionado. Nota e participação ficarão visíveis na família. A condução é privada. O nascimento e as preferências do perfil de destino não mudam.';
  static const nothingNew =
      'Todas as práticas locais já estão neste histórico.';
  static const waitingReview = 'O pedido aguarda revisão da administração.';
  static const selectReview =
      'Marque apenas as vivências que devem entrar no histórico. Confira datas e repetições. As demais ficarão de fora.';
  static const possible = 'Pode ser outra anotação da mesma vivência.';
  static const reject = 'Recusar pedido';
  static const acceptSelected = 'Incluir as práticas marcadas';
  static String reviewTarget(String family, String name, int count) =>
      '$family · $name · ${practices(count)}';
  static String practices(int count) =>
      count == 1 ? '1 prática' : '$count práticas';
  static String from(String name) => 'Pedido de $name';
  static const inactivity = {
    'first': 'Há 24 meses sem acesso. Abra o espaço para continuar ou exportar os dados antes do encerramento em 60 dias.',
    'last': 'Último aviso de inatividade. Abra a família para continuar. O encerramento começa 60 dias após o primeiro aviso.',
    'review': 'O encerramento por inatividade aguarda revisão.',
  };
  static const newChild = 'Adicionar perfil';
  static const edit = 'Editar perfil';
  static const copy = 'Copiar do caderno local';
  static const nickname = 'Apelido fictício';
  static const birth = 'Mês de nascimento (MM/AAAA, opcional)';
  static const save = 'Salvar perfil';
  static const discard = 'Descartar alteração pendente';
  static const revision =
      'A versão mudou. Confira o registro atualizado antes de tentar de novo.';
  static const authorized =
      'Perfil compartilhado com os administradores. Para outros cuidadores, selecione o perfil ao convidar.';
  static const pendingLabel = 'Alteração para sincronizar';
  static const correct = 'Revisar prática';
  static const title = 'Família e conta';
  static const back = 'Voltar ao caderno local';
  static const synthetic =
      'Ensaio com dados fictícios. Use um endereço @example.test e consulte o código na caixa local do computador. Nenhum e-mail será enviado.';
  static const email = 'Endereço de teste';
  static const name = 'Como quer aparecer (opcional)';
  static const pin = 'Código de uso único';
  static const adult = 'Tenho 18 anos ou mais';
  static const authority =
      'Tenho autorização para cuidar dos dados que vou compartilhar';
  static const request = 'Pedir código de acesso';
  static const sent =
      'Consulte a caixa de teste. O código vale por dez minutos.';
  static const enter = 'Entrar ou recuperar acesso';
  static const signOut = 'Sair deste aparelho';
  static const familyName = 'Nome da família';
  static const create = 'Criar família e copiar perfil';
  static const separate =
      'O caderno local continuará separado. Novas práticas só serão compartilhadas quando registradas dentro da família.';
  static const resume = 'Retomar transferência';
  static const refresh = 'Sincronizar';
  static const offline =
      'Sem confirmação do serviço. Verifique o pareamento e tente sincronizar novamente.';
  static const denied = 'Acesso indisponível. Consulte suas famílias de novo.';
  static const invalid = 'Confira os dados e o código de acesso.';
  static const expired = 'Entre novamente para validar sua sessão.';
  static const locked =
      'Conecte-se para validar o acesso aos dados da família.';
  static const conflict =
      'Não foi possível sincronizar esta prática. Revise a pendência.';
  static const duplicate =
      'Outro adulto registrou esta ficha no mesmo dia. Foi outra vivência?';
  static const keep = 'Sim, registrar outra vivência';
  static const drop = 'Descartar meu envio pendente';
  static const accept = 'Aceitar convite';
  static const decline = 'Recusar';
  static const admin = 'Administrar toda a família';
  static const invite = 'Convidar adulto';
  static const inviteHint =
      'O convite vale sete dias. Reenviar ao mesmo endereço cancela o anterior.';
  static const manage = 'Participantes e convites';
  static const cancel = 'Cancelar convite';
  static const revoke = 'Revogar acesso';
  static const warning =
      'O acesso remoto termina agora. Um aparelho desconectado pode manter dados por até 24 horas desde a última validação.';
  static const switchFamily = 'Minhas famílias';
  static const profiles = 'Escolha o perfil ativo';
  static const history = 'Práticas compartilhadas';
  static const practice = 'Escolher uma ficha';
  static const people = 'Quem participou com você?';
  static const done = 'Fizemos juntos';
  static const none =
      'Sem fichas disponíveis para esta fase. Confira a conexão e a fase do perfil.';
  static const returnToProfile = 'Voltar aos perfis';
  static const waiting = 'Aguarde a sincronização antes de sair.';
  static const me = 'Eu';
  static const former = 'Participante anterior';
  static const verified = 'Cópia conferida no serviço.';
  static String preview(String name, String phase, int count) =>
      '$name · ${phase == "outside" ? "Fora das faixas do catálogo" : "$phase meses"} · ${practices(count)}. A cópia inclui fase, nascimento se informado, avaliações, preferências privadas e metas. Outros adultos autorizados verão as práticas e a participação.';
  static String invitation(String family, bool admin, int count) => admin
      ? '$family · Administração de todos os perfis'
      : '$family · Cuidado de ${count == 1 ? "1 perfil" : "$count perfis"}';
  static String pending(int n) =>
      n == 1 ? '1 envio pendente' : '$n envios pendentes';
  static String event(String title, String day, String who) =>
      '$title · $day · $who';
}
