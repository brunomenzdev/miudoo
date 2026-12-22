import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'explore_art.dart';
import 'local_pt.dart';
import 'field.dart' show green, serif;

const _sheet = Color(0xfffffcf6),
    _type = Color(0xff292d27),
    _secondary = Color(0xff58564e),
    _chip = Color(0xffeee6d7);

class ActivityTile extends StatefulWidget {
  const ActivityTile({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    this.restore = false,
    this.journey,
    this.focusNode,
  });
  final Entry item;
  final int index;
  final VoidCallback onTap;
  final bool restore;
  final FocusNode? focusNode;
  final ({String title, String? status, bool repeated, bool showRoutine})?
  journey;
  @override
  State<ActivityTile> createState() => _ActivityTileState();
}

class _ActivityTileState extends State<ActivityTile> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final journey = widget.journey;
    final still = MediaQuery.disableAnimationsOf(context);
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final art = SizedBox(
      width: journey != null
          ? 50
          : large
          ? 56
          : 68,
      child: ExploreIllustration(item.routineScene, index: widget.index),
    );
    final title = Text(
      journey?.title ?? item.name,
      style: serif(18).copyWith(fontWeight: FontWeight.bold, color: _type),
    );
    final metadata = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.schedule, size: 15, color: _secondary),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            journey?.showRoutine == true
                ? LocalPt.facts(item)
                : LocalPt.exploreFacts(item),
            style: const TextStyle(
              color: _secondary,
              fontSize: 14,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
    final facts = journey?.status == null
        ? metadata
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              metadata,
              const SizedBox(height: 3),
              Row(
                children: [
                  if (journey!.repeated)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.replay, size: 16, color: green),
                    ),
                  Expanded(
                    child: Text(
                      journey.status!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
    const arrow = Icon(Icons.chevron_right, size: 22, color: green);
    final radius = BorderRadius.circular(20);
    return AnimatedScale(
      scale: down && !still ? .98 : 1,
      duration: still ? Duration.zero : brief,
      curve: Curves.easeOut,
      child: Material(
        color: journey == null ? _sheet : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          autofocus: widget.restore,
          focusNode: widget.focusNode,
          borderRadius: radius,
          focusColor: _chip,
          splashFactory: still ? NoSplash.splashFactory : null,
          onHighlightChanged: still
              ? null
              : (value) => setState(() => down = value),
          onTap: widget.onTap,
          child: Semantics(
            button: true,
            excludeSemantics: true,
            label: journey == null
                ? LocalPt.exploreLabel(item)
                : LocalPt.journeyActivity(
                    journey.title,
                    item,
                    journey.status,
                    journey.repeated,
                  ),
            child: Padding(
              padding: journey == null
                  ? const EdgeInsets.fromLTRB(12, 12, 10, 12)
                  : const EdgeInsets.symmetric(vertical: 10),
              child: large
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            art,
                            const SizedBox(width: 10),
                            Expanded(child: title),
                            arrow,
                          ],
                        ),
                        const SizedBox(height: 8),
                        facts,
                      ],
                    )
                  : Row(
                      children: [
                        art,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [title, const SizedBox(height: 5), facts],
                          ),
                        ),
                        arrow,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
