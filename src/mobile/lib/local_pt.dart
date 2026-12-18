import 'catalog.dart';
import 'practice.dart';
import 'weekly.dart';

abstract final class LocalPt {
  static const history = 'Histórico';
  static const emptyHistory =
      'Quando você confirmar uma vivência, ela aparecerá aqui.';
  static const previousDate = 'Registrar em outra data';
  static const changeDate = 'Corrigir data';
  static const remove = 'Excluir prática';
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
  static String activity(Practice event, String? current) =>
      event.title ?? current ?? 'Atividade ${event.activity}';
  static String eventInfo(Practice event, bool first) =>
      '${date(event.day)} · ${first ? "Primeira vez" : "Repetição"} · Você\n${event.journey} · Capítulo ${event.chapter + 1}';
  static String effects(
    ProgressSummary before,
    ProgressSummary after,
    DateTime? day,
  ) =>
      '${day == null ? "Excluir esta prática?" : "Alterar para ${date(day)}?"}\nO jardim e as conquistas serão recalculados.\nAntes · ${total(before.garden)}\nDepois · ${total(after.garden)}\n${totals(after)}\nConquistas: ${before.awards.length} → ${after.awards.length}';
  static const notice = 'Miudoo English · Teste interno';
  static const start = 'Abrir o caderno';
  static const intro =
      'Use apenas um nome inventado. Este ensaio é para adultos e contém rascunhos sem revisão. A criança fica longe da tela.';
  static const loss =
      'Os registros ficam neste aparelho. Desinstalar o app pode apagá-los.';
  static const name = 'Nome fictício';
  static const phase = 'Escolha uma faixa orientativa';
  static String band(String value) =>
      value == 'outside' ? outside : '${value.replaceAll('-', '–')} meses';
  static const outside = 'Fora das faixas do catálogo';
  static const uncovered =
      'Ainda não há uma jornada para essa idade. Você pode explorar as fichas sem assumir que sejam adequadas.';
  static const visit =
      'Exploração livre · Confira a faixa e as condições antes de escolher. A jornada principal não muda.';
  static const settings = 'Perfil e preferências';
  static const clear = 'Limpar perfil local';
  static const clearWarning =
      'Apagar o nome, as preferências e todas as práticas deste perfil neste aparelho? O jardim também será apagado. Esta ação não pode ser desfeita.';
  static const birth = 'Informar mês e ano';
  static const removeBirth = 'Continuar sem a data';
  static const birthLabel = 'Nascimento fictício · MM/AAAA';
  static const birthHint =
      'Opcional. O mês e o ano ajudam a sugerir uma faixa. Escolha manualmente se a transição ainda não fizer sentido.';
  static const autoPhase = 'Atualizar a faixa pelo mês';
  static const invalidBirth = 'Informe mês e ano válidos, até o mês atual.';
  static const draftError =
      'Não foi possível salvar o cadastro. Verifique o armazenamento e tente de novo.';
  static const more = 'Ajustar tempo e apoio';
  static const time = 'Tempo habitual';
  static const english = 'Como prefere o apoio em inglês?';
  static const englishHint =
      'Opcional. Sua escolha muda só a apresentação das instruções.';
  static const any = 'Sem preferência';
  static const routine = 'Rotinas preferidas';
  static const reduced = 'Usar menos personalização';
  static const reducedHint =
      'Ignorar notas e padrões de prática nas sugestões, mantendo a continuidade e as condições que você informou.';
  static const reset = 'Redefinir preferências';
  static String limit(int n) => n == 0 ? any : 'Até $n min';
  static const save = 'Guardar perfil';
  static const invalid = 'Informe um nome fictício e escolha uma faixa.';
  static const legacy = 'Ensaio separado · Brisa e Trama';
  static const today = 'Hoje';
  static const explore = 'Explorar';
  static const garden = 'Jardim';
  static const back = 'Voltar';
  static const retry = 'Tentar novamente';
  static const error =
      'Não foi possível confirmar os dados. Tente novamente antes de continuar.';
  static const gap =
      'Esta opção está indisponível. Verifique a conexão com o serviço de teste ou escolha outra atividade.';
  static String equivalent(Entry item) => 'Abrir alternativa · ${item.name}';
  static const read = 'Abrir ficha';
  static const resume = 'Retomar a vivência';
  static const change = 'Trocar atividade';
  static const participation =
      'Se vocês adaptaram a proposta ou pararam mais cedo, vale registrar quando houve participação.';
  static const yesterday = 'Confirmo que realizamos ontem';
  static const directions = 'Antes de guardar o celular';
  static const example = 'Outra expressão para o mesmo momento';
  static String stepOne(Entry item) => '1. ${item.action}…';
  static String stepTwo(Entry item) =>
      '2. “${item.en}” (${item.translation}) ${item.end}';
  static String about(Entry item) => '${item.routine} · ${item.goal}';
  static const confirm = 'Confirmo que realizamos hoje';
  static const done = 'Prática salva neste aparelho.';
  static const reason = 'Uma opção curta da faixa escolhida, sem materiais.';
  static const putAway =
      'Guarde o celular. Registre só depois de uma experiência com participação.';
  static String facts(Entry e) =>
      '${e.minutes} min · ${e.routine} · ${e.materials}';
  static String total(Garden g) =>
      'Sementes: ${g.seeds} · Práticas: ${g.practices}';
  static String growth(String name, Garden g) =>
      '$name · ${g.growth(name) == 1 ? "1 registro" : "${g.growth(name)} registros"} · ${g.flowered(name) ? "Em flor" : "Em crescimento"}';
}
