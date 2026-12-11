import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/prototype_state.dart';
import 'theme/app_theme.dart';

class MiudooApp extends StatefulWidget {
  const MiudooApp({super.key, this.state});
  final PrototypeState? state;
  @override
  State<MiudooApp> createState() => _MiudooAppState();
}

class _MiudooAppState extends State<MiudooApp> {
  late final PrototypeState state = widget.state ?? PrototypeState();
  @override
  void dispose() {
    if (widget.state == null) state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Miudoo English',
    debugShowCheckedModeBanner: false,
    theme: T.theme,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: ListenableBuilder(
      listenable: state,
      builder: (context, _) => state.onboarded
          ? HomeScreen(state: state)
          : OnboardingScreen(state: state),
    ),
  );
}
