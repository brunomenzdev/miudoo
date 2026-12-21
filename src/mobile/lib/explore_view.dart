import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'explore_art.dart';
import 'field.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'today_view.dart';

const _sheet = Color(0xfffffcf6),
    _type = Color(0xff292d27),
    _secondary = Color(0xff58564e),
    _chip = Color(0xffeee6d7);

class ExploreView extends StatelessWidget {
  const ExploreView({
    super.key,
    required this.profile,
    required this.band,
    required this.visiting,
    required this.rows,
    required this.catalogEmpty,
    required this.select,
    required this.open,
    required this.retry,
    required this.back,
    this.returnTo,
  });
  final String profile, band;
  final bool visiting, catalogEmpty;
  final List<Entry> rows;
  final ValueChanged<String> select;
  final ValueChanged<Entry> open;
  final VoidCallback retry, back;
  final int? returnTo;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Entry>>{};
    for (final row in rows) {
      (groups[row.routine] ??= []).add(row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(profile),
        gap,
        _AgeSelector(band, select),
        if (visiting) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: const Text(
              LocalPt.visit,
              style: TextStyle(fontSize: 14, color: rust),
            ),
          ),
        ],
        SoftEntry(
          key: ValueKey(band),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rows.isEmpty) ...[
                space,
                const Center(
                  child: SizedBox(
                    width: 96,
                    child: ExploreIllustration(ActivityRoutine.book),
                  ),
                ),
                gap,
                Semantics(
                  liveRegion: true,
                  child: Text(
                    catalogEmpty ? LocalPt.emptyExplore : LocalPt.emptyBand,
                    textAlign: TextAlign.center,
                    style: serif(21),
                  ),
                ),
                gap,
                mainAction(LocalPt.retry, retry),
              ],
              for (final group in groups.entries) ...[
                const SizedBox(height: 20),
                heading(LocalPt.momentTitle(group.key), 23),
                for (final (i, item) in group.value.indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _Tile(
                      key: ValueKey(item.id),
                      item: item,
                      index: i,
                      restore: item.id == returnTo,
                      onTap: () => open(item),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (visiting) ...[
          gap,
          Center(
            child: TextButton.icon(
              onPressed: back,
              icon: const Icon(Icons.arrow_back),
              label: const Text(LocalPt.back),
            ),
          ),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.profile);
  final String profile;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final large = MediaQuery.textScalerOf(context).scale(16) > 20;
      final title = heading(LocalPt.explore, large ? 32 : 38);
      const intro = Text(
        LocalPt.exploreIntro,
        style: TextStyle(color: _secondary, fontSize: 15, height: 1.35),
      );
      final art = SizedBox(
        width: box.maxWidth * (large ? .28 : .4),
        child: const ExploreIllustration.reading(),
      );
      final identity = Text(
        profile,
        style: const TextStyle(
          color: rust,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (large) ...[
            Row(
              children: [
                Expanded(child: identity),
                art,
              ],
            ),
            title,
            const SizedBox(height: 6),
            intro,
          ] else
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      const SizedBox(height: 4),
                      title,
                      const SizedBox(height: 6),
                      intro,
                    ],
                  ),
                ),
                art,
              ],
            ),
        ],
      );
    },
  );
}

class _AgeSelector extends StatefulWidget {
  const _AgeSelector(this.band, this.select);
  final String band;
  final ValueChanged<String> select;
  @override
  State<_AgeSelector> createState() => _AgeSelectorState();
}

class _AgeSelectorState extends State<_AgeSelector> {
  final selectedKey = GlobalKey();
  @override
  void didUpdateWidget(_AgeSelector old) {
    super.didUpdateWidget(old);
    if (old.band != widget.band) reveal(true);
  }

  void reveal(bool animate) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = selectedKey.currentContext;
      if (target == null) return;
      Scrollable.of(target).position.ensureVisible(
        target.findRenderObject()!,
        alignment: .5,
        duration: animate && !MediaQuery.disableAnimationsOf(context)
            ? enter
            : Duration.zero,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) {
        if (event.metrics.axis == Axis.horizontal) reveal(false);
        return false;
      },
      child: LayoutBuilder(
        builder: (_, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 6,
            children: [
              for (final band in ageBands)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth),
                  child: chip(band, still),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget chip(String band, bool still) {
    final active = band == widget.band;
    return TextButton(
      onPressed: () {
        if (!active) feedbackForTap(context, () => widget.select(band));
      },
      style:
          TextButton.styleFrom(
            animationDuration: still ? Duration.zero : enter,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            foregroundColor: active ? paper : ink,
            backgroundColor: active ? green : _chip,
            shape: const StadiumBorder(),
            textStyle: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ).copyWith(
            side: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.focused)
                  ? BorderSide(color: active ? paper : ink, width: 2)
                  : BorderSide.none,
            ),
          ),
      child: Semantics(
        selected: active,
        child: Row(
          key: active ? selectedKey : null,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              const Icon(Icons.check, size: 18),
              const SizedBox(width: 5),
            ],
            Flexible(child: Text(LocalPt.band(band))),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    required this.restore,
  });
  final Entry item;
  final int index;
  final VoidCallback onTap;
  final bool restore;
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final still = MediaQuery.disableAnimationsOf(context);
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final art = SizedBox(
      width: large ? 56 : 68,
      child: ExploreIllustration(item.routineScene, index: widget.index),
    );
    final title = Text(
      item.name,
      style: serif(18).copyWith(fontWeight: FontWeight.bold, color: _type),
    );
    final facts = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.schedule, size: 15, color: _secondary),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            LocalPt.exploreFacts(item),
            style: const TextStyle(
              color: _secondary,
              fontSize: 14,
              height: 1.35,
            ),
          ),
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
        color: _sheet,
        borderRadius: radius,
        child: InkWell(
          autofocus: widget.restore,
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
            label: LocalPt.exploreLabel(item),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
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
