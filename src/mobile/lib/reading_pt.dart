import 'catalog.dart';

// Synthetic reading copy, pending language and pedagogical review.
abstract final class ReadingPt {
  static const draft = 'Ensaio entre adultos · Sem uso com crianças';
  static const direct = 'Direto';
  static const steps = 'Passo a passo';
  static const phrases = 'Expressões';
  static const support = 'Apoio para você';
  static const care = 'Cuidados';
  static const participation =
      'A criança pode participar sem falar, imitar ou olhar a tela.';
  static const listen = 'Ouvir';
  static const stop = 'Parar áudio';
  static const retry = 'Tentar de novo';
  static const failure =
      'Áudio indisponível. Você pode ler a frase ou tentar de novo.';
  static const learn = 'Aprenda como fazer';
  static const why = 'Por que esta atividade?';
  static const pending =
      'Ficha fictícia. Referências e revisão pedagógica e de inglês pendentes.';
  static const dialogue = 'Diálogo entre dois adultos';
  static const pause = '3. Faça uma pausa, sem esperar uma resposta.';
  static const unavailable =
      'Faltam orientações ou cuidados. Troque de atividade ou deixe para depois.';
  static String materials(Activity a) => '${a.routine} · Sem materiais';
  static String alternative(Activity from, Activity a) {
    final condition = switch (from.id) {
      'B3' => 'Se houver mais tempo na despedida',
      'T3' => 'Se houver mais tempo no descanso',
      'B1' || 'B2' => 'Se houver uma despedida',
      'T1' || 'T2' => 'Se for hora de descansar',
      _ => 'Se houver menos tempo',
    };
    return '$condition, confira “${a.title}” (${a.minutes} min, ${a.routine.toLowerCase()}).';
  }

  static String first(Activity a) => '1. Momento · ${a.routine}';
  static String line(String words) => '— $words';
  static String reply(Activity a) => line('${a.phrase} (${a.translation})');

  static const keywords = {
    'B1': '“Sunshine” é luz do sol. Aqui é um jeito carinhoso de dizer “meu sol”.',
    'B2': '“Hello there!” é uma saudação informal. Aqui equivale a “Oi, tudo bem?”.',
    'B3': '“Bye-bye!” é uma forma carinhosa de dizer “tchau”.',
    'B4': '“Soon” significa “em breve”. Aqui a expressão toda quer dizer “até logo”.',
    'T1': '“Where’s” é a forma curta de “where is”, que significa “onde está”.',
    'T2': '“Look” chama a atenção para algo. Aqui, “olha”.',
    'T3': '“Quiet” indica silêncio. Na frase, a casa está quieta.',
    'T4': '“Good night” é uma despedida antes de dormir.',
  };
}
