import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'field.dart';
import 'local_pt.dart';
import 'practice.dart';

/// Created only for a newly persisted event, never when browsing history.
class ActivityReceipt extends StatefulWidget {
  const ActivityReceipt({
    super.key,
    required this.event,
    required this.events,
    required this.entries,
    this.destination,
  });
  final Practice event;
  final List<Practice> events;
  final Iterable<Entry> entries;
  final GlobalKey? destination;
  @override
  State<ActivityReceipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<ActivityReceipt>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(vsync: this, duration: bloom);
  final badge = GlobalKey();
  OverlayEntry? flight;
  bool started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        ModalRoute.isCurrentOf(context) == false) {
      clock.value = 1;
      removeFlight();
      started = true;
    } else if (!started) {
      started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            MediaQuery.disableAnimationsOf(context) ||
            ModalRoute.isCurrentOf(context) == false) {
          return;
        }
        HapticFeedback.lightImpact();
        fly();
        clock.forward().then((_) => removeFlight());
      });
    }
  }

  void removeFlight() {
    flight?.remove();
    flight?.dispose();
    flight = null;
  }

  void fly() {
    final start = badge.currentContext?.findRenderObject() as RenderBox?;
    final target =
        widget.destination?.currentContext?.findRenderObject() as RenderBox?;
    if (start == null || target == null) return;
    final overlay = Overlay.of(context);
    final root = overlay.context.findRenderObject() as RenderBox;
    final from = start.localToGlobal(
      start.size.center(Offset.zero),
      ancestor: root,
    );
    final to = target.localToGlobal(
      target.size.center(Offset.zero),
      ancestor: root,
    );
    flight = OverlayEntry(
      builder: (_) => AnimatedBuilder(
        animation: clock,
        child: const IgnorePointer(child: ExcludeSemantics(child: _Seal())),
        builder: (_, child) {
          final t = Curves.easeOut.transform(
            ((clock.value - .35) / .65).clamp(0.0, 1.0),
          );
          final point =
              Offset.lerp(from, to, t)! - Offset(0, 260 * t * (1 - t));
          return Positioned(
            left: point.dx - 18,
            top: point.dy - 18,
            child: Transform.scale(
              scale:
                  Curves.easeOutBack.transform(
                    (clock.value * 3).clamp(0.0, 1.0),
                  ) *
                  (1 - .45 * t),
              child: Opacity(
                opacity: ((1 - t) * 6).clamp(0.0, 1.0),
                child: child,
              ),
            ),
          );
        },
      ),
    );
    overlay.insert(flight!);
  }

  @override
  void dispose() {
    removeFlight();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final entry = widget.entries
        .where((e) => e.id == event.activity && e.version == event.version)
        .firstOrNull;
    final still = MediaQuery.disableAnimationsOf(context);
    final phrase = event.variation ? entry?.variation?.en : entry?.en;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              ExcludeSemantics(child: _Seal(key: badge)),
              const SizedBox(width: 12),
              Expanded(
                child: Focus(
                  autofocus: true,
                  child: heading(
                    LocalPt.experienceTotal(widget.events.length),
                    24,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!still && entry != null && phrase != null)
          ActivityScene(
            entry.routineScene,
            celebration: clock,
            phrase: phrase,
            repeat: widget.events.any(
              (e) => e.intent != event.intent && e.activity == event.activity,
            ),
          ),
      ],
    );
  }
}

class _Seal extends StatelessWidget {
  const _Seal({super.key});
  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: green),
    child: SizedBox.square(
      dimension: 36,
      child: Icon(Icons.eco_outlined, color: paper, size: 24),
    ),
  );
}
