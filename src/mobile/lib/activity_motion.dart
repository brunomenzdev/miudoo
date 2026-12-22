import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/semantics.dart' show AttributedString;
import 'package:material_ui/material_ui.dart';

import 'field.dart';

const brief = Duration(milliseconds: 140);
const enter = Duration(milliseconds: 240);
const settle = Duration(milliseconds: 360);
const drift = Duration(milliseconds: 600);
const bloom = Duration(milliseconds: 1200);

// Run only while visible. Rest at the turning points between gentle cycles.
class ActivityMotion extends StatefulWidget {
  const ActivityMotion({
    super.key,
    required this.builder,
    this.loop = false,
    this.duration = bloom,
    this.enabled = true,
  });
  final Widget Function(Animation<double>) builder;
  final Duration duration;
  final bool loop, enabled;
  @override
  State<ActivityMotion> createState() => _MotionState();
}

class _MotionState extends State<ActivityMotion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final clock = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  ScrollPosition? scroll;
  Timer? rest;
  bool active = true, visible = false, allowed = false, reverse = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scroll?.removeListener(check);
    scroll = Scrollable.maybeOf(context)?.position;
    scroll?.addListener(check);
    allowed =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    WidgetsBinding.instance.addPostFrameCallback((_) => check());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    check();
  }

  @override
  void didUpdateWidget(ActivityMotion old) {
    super.didUpdateWidget(old);
    if (widget.enabled != old.enabled) check();
  }

  void check() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final next =
        active &&
        allowed &&
        widget.enabled &&
        top + box.size.height > 0 &&
        top < MediaQuery.sizeOf(context).height;
    if (next == visible) return;
    visible = next;
    if (!visible) {
      rest?.cancel();
      clock.stop();
    } else {
      play();
    }
  }

  void play() {
    if (!visible) return;
    if (!widget.loop && clock.isCompleted) return;
    (reverse ? clock.reverse() : clock.forward()).then((_) {
      if (!mounted || !visible || !widget.loop) return;
      reverse = !reverse;
      rest = Timer(brief, play);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scroll?.removeListener(check);
    rest?.cancel();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(clock);
}

class Expression extends StatelessWidget {
  const Expression(this.phrase, {super.key});
  final String phrase;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = width < 360 ? 36.0 : 40.0;
    final style = serif(size)
        .copyWith(fontStyle: FontStyle.italic, color: rust);
    final text = Semantics(
      excludeSemantics: true,
      attributedLabel: AttributedString(
        phrase,
        attributes: [
          LocaleStringAttribute(
            range: TextRange(start: 0, end: phrase.length),
            locale: const Locale('en', 'US'),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final words = phrase.split(' ');
          // Tighten only when an individual word would break at enlarged sizes.
          final measure = TextPainter(
            text: TextSpan(text: words.join('\n'), style: style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
          )..layout();
          final longest = words.fold<int>(
            1,
            (length, word) => math.max(length, word.length),
          );
          final spacing = ((constraints.maxWidth - measure.width - 2) / longest)
              .clamp(-scaler.scale(size) * .06, 0.0);
          measure.dispose();
          return Text(
            phrase,
            locale: const Locale('en', 'US'),
            textAlign: TextAlign.center,
            style: style.copyWith(letterSpacing: spacing),
          );
        },
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return text;
    return ActivityMotion(
      key: ValueKey(phrase),
      duration: enter,
      builder: (clock) => AnimatedBuilder(
        animation: clock,
        child: text,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, 5 * (1 - Curves.easeOut.transform(clock.value))),
          child: Opacity(opacity: .65 + .35 * clock.value, child: child),
        ),
      ),
    );
  }
}

class Wave extends StatelessWidget {
  const Wave(this.playing, {super.key});
  final bool playing;
  @override
  Widget build(BuildContext context) {
    Widget bars(double t) => SizedBox(
      height: 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, h) in [7, 15, 22, 13, 18, 8].indexed)
            Container(
              width: 2.5,
              height: h * (.74 + .26 * math.cos(t * math.pi * 2 + i)),
              margin: const EdgeInsets.symmetric(horizontal: 1.4),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
    if (!playing || MediaQuery.disableAnimationsOf(context)) return bars(0);
    return ActivityMotion(
      loop: true,
      duration: drift,
      builder: (clock) => AnimatedBuilder(
        animation: clock,
        builder: (_, _) => bars(clock.value),
      ),
    );
  }
}

class GuideStep extends StatelessWidget {
  const GuideStep(this.index, this.icon, this.text, {super.key});
  final int? index;
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final index = this.index;
    final step = Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (index != null)
            Text(
              '${index + 1}',
              style: serif(21)
                  .copyWith(color: rust, fontWeight: FontWeight.bold),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 3, 10, 0),
            child: Icon(icon, color: green, size: 20),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
    if (index == null || MediaQuery.disableAnimationsOf(context)) return step;
    final delay = brief * index;
    return ActivityMotion(
      duration: enter + delay,
      builder: (clock) => AnimatedBuilder(
        animation: clock,
        child: step,
        builder: (_, child) {
          final t = Curves.easeOut.transform(
            ((clock.value * (enter + delay).inMilliseconds -
                        delay.inMilliseconds) /
                    enter.inMilliseconds)
                .clamp(0.0, 1.0),
          );
          return Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: Opacity(
              opacity: t,
              alwaysIncludeSemantics: true,
              child: child,
            ),
          );
        },
      ),
    );
  }
}
