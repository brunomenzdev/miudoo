import 'package:material_ui/material_ui.dart';

import 'local_pt.dart';

const solar = Color(0xfff6d98b),
    skyBlue = Color(0xffc9e3ee),
    lilac = Color(0xffdfd8f2),
    peach = Color(0xfff5d7c4);

enum RoutineScene {
  morning(solar, Icons.wb_sunny_outlined),
  night(lilac, Icons.bedtime_outlined),
  play(peach, Icons.toys_outlined),
  walk(skyBlue, Icons.directions_walk_outlined),
  window(skyBlue, Icons.window_outlined),
  home(peach, Icons.home_outlined),
  dress(peach, Icons.checkroom_outlined),
  meal(solar, Icons.restaurant_outlined),
  bath(skyBlue, Icons.bathtub_outlined),
  arrival(solar, Icons.door_front_door_outlined),
  farewell(lilac, Icons.waving_hand_outlined),
  book(skyBlue, Icons.menu_book_outlined);

  const RoutineScene(this.sky, this.icon);
  final Color sky;
  final IconData icon;

  static RoutineScene from(String routine) => forRoutine(routine);

  static RoutineScene forRoutine(String routine) {
    final name = routine.trim().toLowerCase();
    if (LocalPt.bedtime.contains(name)) return night;
    if (LocalPt.meals.contains(name)) return meal;
    if (LocalPt.baths.contains(name)) return bath;
    return switch (name) {
      LocalPt.arrival => arrival,
      LocalPt.farewell => farewell,
      'ao acordar' => morning,
      'descanso' || 'hora de dormir' => night,
      'brincadeira' || 'brincadeiras' => play,
      'passeio' || 'passeios' || 'saída' => walk,
      'janela' => window,
      'na sala' => home,
      'ao vestir' => dress,
      'alimentação' || 'refeição' => meal,
      'banho' => bath,
      _ => book,
    };
  }
}
