import 'catalog.dart';
import 'recommend.dart';

import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';

import 'journal.dart';
import 'pt.dart';

const paper = Color(0xfffaf5e8),
    ink = Color(0xff26392d),
    green = Color(0xff214635),
    rust = Color(0xff8b4026),
    rule = Color(0xffc9cbb5);
const gap = SizedBox(height: 16), space = SizedBox(height: 24);
TextStyle serif(double size) => TextStyle(
  fontFamily: 'serif',
  fontSize: size,
  height: size >= 32 ? 1.1 : 1.28,
  color: green,
);
Widget heading(String title, [double size = 32]) =>
    Semantics(header: true, child: Text(title, style: serif(size)));
Widget label(String text) => Text(
  text,
  style: const TextStyle(color: rust, fontWeight: FontWeight.w600),
);
Widget live(String text) => Semantics(liveRegion: true, child: label(text));
Widget line([bool strong = false]) =>
    Divider(height: 1, thickness: 1, color: strong ? green : rule);

Widget notebookInput(
  String name, {
  required TextEditingController controller,
  bool enabled = true,
  bool secret = false,
  int? maxLength,
  ValueChanged<String>? onChanged,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    ExcludeSemantics(child: label(name)),
    Semantics(
      label: name,
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: secret,
        onChanged: onChanged,
        maxLength: maxLength,
        autocorrect: false,
        enableSuggestions: false,
        scrollPadding: const EdgeInsets.only(bottom: 64, top: 110),
      ),
    ),
  ],
);

Widget control(
  String title,
  VoidCallback? act, {
  bool primary = false,
  bool? selected,
  String? semantics,
  Widget? content,
  FocusNode? focusNode,
}) {
  final height = primary
      ? 54.0
      : content != null
      ? 73.0
      : 48.0;
  return Builder(
    builder: (context) {
      final still = MediaQuery.disableAnimationsOf(context);
      return Semantics(
        selected: selected,
        child: TextButton(
          onPressed: act,
          focusNode: focusNode,
          style: ButtonStyle(
            enableFeedback: !still,
            animationDuration: still
                ? Duration.zero
                : const Duration(milliseconds: 140),
            splashFactory: NoSplash.splashFactory,
            overlayColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.pressed)
                  ? (primary ? ink : const Color(0x22214635))
                  : Colors.transparent,
            ),
            alignment: Alignment.centerLeft,
            minimumSize: WidgetStatePropertyAll(
              Size(primary || content != null ? double.infinity : 48, height),
            ),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(
                horizontal: primary
                    ? 20
                    : selected != null
                    ? 12
                    : 0,
                vertical: content == null ? 8 : 12,
              ),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            side: WidgetStateProperty.resolveWith(
              (s) =>
                  s.contains(WidgetState.focused) ||
                      s.contains(WidgetState.pressed)
                  ? BorderSide(
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                      color: ink,
                    )
                  : selected != null
                  ? BorderSide(color: green, width: selected ? 2 : 1)
                  : BorderSide.none,
            ),
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => primary && s.contains(WidgetState.disabled)
                  ? rule
                  : primary
                  ? (s.contains(WidgetState.pressed) ? ink : green)
                  : selected == true
                  ? const Color(0xffdde5cd)
                  : Colors.transparent,
            ),
            foregroundColor: WidgetStatePropertyAll(
              primary && act != null ? paper : green,
            ),
            textStyle: WidgetStatePropertyAll(
              TextStyle(
                fontFamily: 'Roboto',
                fontWeight: selected == false
                    ? FontWeight.w400
                    : FontWeight.w600,
                fontSize: primary ? 18 : 16,
                height: 1.35,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected == true)
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 6),
                  child: Icon(Icons.check, size: 18),
                ),
              Flexible(
                fit: primary || content != null ? FlexFit.tight : FlexFit.loose,
                child:
                    content ??
                    Text(
                      title,
                      semanticsLabel: semantics,
                      style: TextStyle(
                        decoration: primary || selected != null
                            ? null
                            : TextDecoration.underline,
                        decorationColor: green,
                      ),
                    ),
              ),
              if ((primary || content != null) &&
                  MediaQuery.textScalerOf(context).scale(16) < 28)
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 8),
                  child: Icon(Icons.arrow_forward, size: 22),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Widget mainAction(String text, VoidCallback act, {String? semantics}) =>
    control(text, act, primary: true, semantics: semantics);
Widget choices(List<String> titles, int? current, ValueChanged<int> select) =>
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, t) in titles.indexed)
          Builder(
            builder: (context) => control(t, () {
              if (i != current && !MediaQuery.disableAnimationsOf(context)) {
                HapticFeedback.selectionClick();
              }
              select(i);
            }, selected: i == current),
          ),
      ],
    );
Widget option(Entry a, Journal j, VoidCallback act, {bool explain = true}) =>
    Column(
      children: [
        line(),
        control(
          a.name,
          act,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.name,
                semanticsLabel: !explain && !j.fits(a)
                    ? '${a.name}. ${a.reason(j)}'
                    : null,
                style: serif(20).copyWith(fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  text: '${a.minutes} min',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: '  ·  ${a.routine}  ·  ${practices(j.count(a.id))}',
                      style: const TextStyle(fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 15),
              ),
              if (explain && !j.fits(a)) label(a.reason(j)),
            ],
          ),
        ),
      ],
    );

Widget careNote(String text) => Container(
  decoration: const BoxDecoration(
    border: BorderDirectional(start: BorderSide(width: 2, color: rust)),
  ),
  padding: const EdgeInsetsDirectional.only(start: 12),
  child: Text(text),
);

class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 170),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOut,
      builder: (_, v, child) =>
          Transform.translate(offset: Offset(0, 5 * (1 - v)), child: child),
      child: child,
    );
  }
}
