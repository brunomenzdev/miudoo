import 'package:flutter/widgets.dart';
import 'package:miudoo_internal/notebook.dart';

void main() => runApp(const Notebook(Gallery()));

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool selected = true;
  bool saved = false;
  bool error = true;
  @override
  Widget build(BuildContext context) => PageSheet(
    phase: 'Brisa',
    children: [
      const Text('Controles', style: headline),
      gap,
      Control(
        'Direto',
        () => setState(() => selected = !selected),
        selected: selected,
      ),
      Control(
        'Tchau, mão',
        () => setState(() => selected = true),
        details: const Metadata(1, 'Despedida  ·  1 prática'),
      ),
      gap,
      Control(
        'Confirmar exemplo',
        () => setState(() => saved = !saved),
        primary: true,
      ),
      gap,
      if (saved) ...[const Notice('Experiência vivida'), gap],
      const Control('Registrando…', null, primary: true),
      gap,
      const Notice('Aguarde o fim do registro.'),
      gap,
      if (error) ...[
        const Notice('Áudio indisponível. Você pode ler a frase.', error: true),
        Control('Tentar de novo', () => setState(() => error = false)),
      ] else
        const Notice('Exemplo recuperado.'),
      gap,
      const Notice('Nenhuma ficha disponível neste aparelho.'),
    ],
  );
}
