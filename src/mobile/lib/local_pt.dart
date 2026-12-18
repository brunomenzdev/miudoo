import 'catalog.dart';
import 'practice.dart';

abstract final class LocalPt {
  static const notice = 'Miudoo English · Teste interno';
  static const start = 'Abrir o caderno';
  static const intro =
      'Use apenas um nome inventado. Este ensaio é para adultos e contém rascunhos sem revisão. A criança fica longe da tela.';
  static const loss =
      'Os registros ficam neste aparelho. Desinstalar o app pode apagá-los.';
  static const name = 'Nome fictício';
  static const phase = 'Escolha uma faixa orientativa';
  static String band(String value) => '${value.replaceAll('-', '–')} meses';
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
      '$name · ${g.growth(name) == 1 ? "1 registro" : "${g.growth(name)} registros"} · ${g.flowered(name) ? "Floresceu" : "Em crescimento"}';
}
