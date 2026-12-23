import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'field.dart';
import 'local_pt.dart';
import 'onboarding_art.dart';
import 'practice.dart';

/// Created only for a newly persisted event, never when browsing history.
class ActivityReceipt extends StatefulWidget {
  const ActivityReceipt({
    super.key,
    required this.event,
    required this.events,
    required this.entries,
  });
  final Practice event;
  final List<Practice> events;
  final Iterable<Entry> entries;
  @override
  State<ActivityReceipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<ActivityReceipt>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(vsync: this, duration: bloom);
  bool started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        ModalRoute.isCurrentOf(context) == false) {
      clock.value = 1;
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
        clock.forward();
      });
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final entry = widget.entries
        .where((e) => e.id == event.activity && e.version == event.version)
        .firstOrNull;

    final repeat = widget.events.any(
      (e) => e.intent != event.intent && e.activity == event.activity,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Focus(
            autofocus: true,
            child: Semantics(
              header: true,
              child: Text(
                LocalPt.experienceTotal(widget.events.length),
                style: serif(
                  MediaQuery.textScalerOf(context).scale(16) >= 26 ? 22 : 28,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        FamilyPrint(
          entry?.routineScene ?? ActivityRoutine.book,
          celebration: clock,
          repeat: repeat,
        ),
        if (event.title != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(event.title!, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}
