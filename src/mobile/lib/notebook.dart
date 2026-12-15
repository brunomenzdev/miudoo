import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'pt.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'landscape.dart';

const paper = Color(0xfffaf5e8),
    ink = Color(0xff26392d),
    action = Color(0xff214635),
    accent = Color(0xff8b4026),
    rule = Color(0xffc9cbb5);
const body = TextStyle(fontSize: 16, height: 22 / 16, color: ink);
const contextStyle = TextStyle(
  fontSize: 16,
  height: 22 / 16,
  color: action,
  fontWeight: FontWeight.w600,
);
const callout = TextStyle(
  fontSize: 15,
  height: 20 / 15,
  fontWeight: FontWeight.w600,
  color: accent,
);
const headline = TextStyle(
  fontFamily: 'serif',
  fontSize: 46,
  height: 50 / 46,
  color: action,
);
const section = TextStyle(
  fontFamily: 'serif',
  fontSize: 23,
  height: 29 / 23,
  color: action,
);
const rowTitle = TextStyle(
  fontFamily: 'serif',
  fontSize: 20,
  height: 26 / 20,
  color: ink,
);
const gap = SizedBox(height: 16);
double margin(BuildContext c) => MediaQuery.sizeOf(c).width < 360 ? 16 : 24;

class Notebook extends StatelessWidget {
  const Notebook(this.home, {super.key});
  final Widget home;
  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: paper,
    builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: child!,
    ),
    debugShowCheckedModeBanner: false,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: const [GlobalWidgetsLocalizations.delegate],
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (c, _, _) => builder(c),
    ),
    home: home,
    textStyle: body,
  );
}

class PageSheet extends StatelessWidget {
  const PageSheet({
    required this.children,
    this.phase,
    this.scene = false,
    this.controller,
    super.key,
  });
  final String? phase;
  final bool scene;
  final List<Widget> children;
  final ScrollController? controller;
  @override
  Widget build(BuildContext context) {
    final inset = margin(context);
    final small = MediaQuery.sizeOf(context).height < 740;
    final separate = MediaQuery.textScalerOf(context).scale(32) > 38 || small;
    final today = Semantics(
      header: true,
      child: Text(
        Pt.today,
        style: headline.copyWith(
          fontSize: 32,
          height: 38 / 32,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
    return ColoredBox(
      color: paper,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              controller: controller,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.symmetric(horizontal: inset),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    constraints: const BoxConstraints(minHeight: 54),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: action)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text(
                            'Miudoo English',
                            style: section.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (phase != null)
                            Text('Fase $phase', style: contextStyle),
                        ],
                      ),
                    ),
                  ),
                  if (scene) ...[
                    if (separate && phase != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
                        child: today,
                      ),
                    Stack(
                      children: [
                        RepaintBoundary(
                          child: CustomPaint(
                            size: Size(double.infinity, small ? 96 : 150),
                            painter: const Landscape(),
                          ),
                        ),
                        if (!separate && phase != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(inset, 14, 0, 0),
                            child: today,
                          ),
                      ],
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      scene ? 4 : 20,
                      inset,
                      32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Control extends StatefulWidget {
  const Control(
    this.label,
    this.onTap, {
    this.primary = false,
    this.selected,
    this.checkbox = false,
    this.reserveMark = false,
    this.details,
    this.semanticLabel,
    this.node,
    super.key,
  });
  final String label;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final bool primary;
  final bool? selected;
  final bool checkbox;
  final bool reserveMark;
  final Widget? details;
  final FocusNode? node;
  @override
  State<Control> createState() => _ControlState();
}

class _ControlState extends State<Control> {
  bool down = false, focused = false;
  void press(bool value) => setState(() => down = value);
  @override
  Widget build(BuildContext context) {
    final primary = widget.primary;
    final row = widget.details != null;
    final enabled = widget.onTap != null;
    final fill = primary && enabled;
    final color = fill ? paper : action;
    final style = primary
        ? contextStyle.copyWith(fontSize: 18)
        : row
        ? rowTitle
        : contextStyle;
    final text = Text(
      widget.label,
      style: style.copyWith(
        color: color,
        decoration: down || (!primary && !row)
            ? TextDecoration.underline
            : TextDecoration.none,
      ),
    );
    final radius = BorderRadius.circular(primary ? 8 : 0);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.checkbox ? null : widget.selected,
      checked: widget.checkbox ? widget.selected : null,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.node,
        onShowFocusHighlight: (v) => setState(() => focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => press(true) : null,
          onTapUp: (_) => press(false),
          onTapCancel: () => press(false),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: focused || down
                  ? const [
                      BoxShadow(color: ink, spreadRadius: 4),
                      BoxShadow(color: paper, spreadRadius: 2),
                    ]
                  : null,
              color: paper,
            ),
            child: Container(
              constraints: BoxConstraints(
                minWidth: 48,
                minHeight: primary
                    ? 54
                    : row
                    ? 73
                    : 48,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: primary ? 20 : 0,
                vertical: row ? 12 : 8,
              ),
              decoration: BoxDecoration(
                color: fill ? (down ? ink : action) : paper,
                borderRadius: radius,
                border: row
                    ? const Border(top: BorderSide(color: rule))
                    : primary && !enabled
                    ? Border.all(color: action)
                    : null,
              ),
              child: primary || row
                  ? Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              text,
                              if (row) ...[
                                const SizedBox(height: 4),
                                widget.details!,
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (enabled)
                          ExcludeSemantics(
                            child: Text(
                              '→',
                              style: TextStyle(color: color, fontSize: 24),
                              textScaler: TextScaler.noScaling,
                            ),
                          ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.checkbox)
                          ExcludeSemantics(
                            child: Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(right: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border.all(color: action, width: 2),
                              ),
                              child: widget.selected == true
                                  ? const Text(
                                      '✓',
                                      textScaler: TextScaler.noScaling,
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1,
                                        color: action,
                                      ),
                                    )
                                  : null,
                            ),
                          )
                        else if (widget.selected == true || widget.reserveMark)
                          ExcludeSemantics(
                            child: Visibility(
                              visible: widget.selected == true,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: const Text('✓  ', style: contextStyle),
                            ),
                          ),
                        Flexible(child: text),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.error = false});
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(message, style: error ? body.copyWith(color: accent) : body),
  );
}

class Metadata extends StatelessWidget {
  const Metadata(this.minutes, this.rest, {super.key});
  final int minutes;
  final String rest;
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$minutes min',
          style: const TextStyle(fontWeight: FontWeight.bold, color: action),
        ),
        TextSpan(text: '  ·  $rest'),
      ],
    ),
    style: body.copyWith(fontSize: 15, height: 20 / 15),
  );
}
