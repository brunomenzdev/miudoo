import 'dart:async';

import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'notebook.dart';
import 'platform.dart';
import 'reading_pt.dart';

enum _Support {
  direct(ReadingPt.direct),
  steps(ReadingPt.steps),
  phrases(ReadingPt.phrases);

  const _Support(this.label);
  final String label;
}

/// Reading and playback are transient and never write an experience.
class Reading extends StatefulWidget {
  const Reading(
    this.item, {
    required this.store,
    this.reason,
    this.practiceLabel,
    super.key,
  });
  final String? practiceLabel;
  final Activity item;
  final DeviceStore store;
  final String? reason;

  @override
  State<Reading> createState() => _ReadingState();
}

class _ReadingState extends State<Reading> with WidgetsBindingObserver {
  _Support support = _Support.direct;
  bool help = false, why = false, failed = false;
  Future<bool>? playback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(Reading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id ||
        oldWidget.store != widget.store) {
      stop(oldWidget.store);
      support = _Support.direct;
      help = why = failed = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && playback != null) {
      setState(() => stop(widget.store));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop(widget.store);
    super.dispose();
  }

  void stop(DeviceStore store) {
    if (playback == null) return;
    playback = null;
    unawaited(store.stop());
  }

  Future<void> listen() async {
    if (playback != null) return;
    final request = widget.store.speak(widget.item.phrase);
    setState(() {
      failed = false;
      playback = request;
    });
    final success = await request;
    if (!mounted || playback != request) return;
    setState(() {
      playback = null;
      failed = !success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final alternative = catalog
        .where((a) => a.id == item.alternative && a.complete)
        .firstOrNull;
    final keyword = ReadingPt.keywords[item.id];
    const smallGap = SizedBox(height: 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(ReadingPt.draft, style: callout),
        smallGap,
        Semantics(header: true, child: Text(item.title, style: headline)),
        smallGap,
        Metadata(item.minutes, ReadingPt.materials(item)),
        if (widget.practiceLabel != null) Text(widget.practiceLabel!),
        gap,
        if (!item.complete)
          const Notice(ReadingPt.unavailable, error: true)
        else ...[
          Text(item.goal),
          gap,
          const Text(ReadingPt.care, style: contextStyle),
          Text(item.care),
          smallGap,
          const Text(ReadingPt.participation),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: const Text(ReadingPt.support, style: section),
          ),
          Wrap(
            spacing: 16,
            children: [
              for (final mode in _Support.values)
                Control(
                  mode.label,
                  () => setState(() => support = mode),
                  reserveMark: true,
                  selected: support == mode,
                ),
            ],
          ),
          smallGap,
          if (support == _Support.steps) ...[
            Text(ReadingPt.first(item), style: contextStyle),
            smallGap,
            Text('2. ${item.instruction}'),
            smallGap,
            const Text(ReadingPt.pause),
          ] else ...[
            Text(item.instruction),
            if (support == _Support.phrases) ...[
              gap,
              const Text(ReadingPt.dialogue, style: contextStyle),
              smallGap,
              Text(ReadingPt.line(item.dialogue), style: rowTitle),
              Text(ReadingPt.reply(item), style: rowTitle),
            ],
          ],
          if (failed) ...[
            smallGap,
            const Notice(ReadingPt.failure, error: true),
          ],
          if (playback != null)
            Control(ReadingPt.stop, () => setState(() => stop(widget.store)))
          else
            Control(failed ? ReadingPt.retry : ReadingPt.listen, listen),
          if (alternative != null) ...[
            smallGap,
            Text(ReadingPt.alternative(item, alternative), style: contextStyle),
          ],
          gap,
          const SizedBox(height: 1, child: ColoredBox(color: rule)),
          if (keyword != null) ...[
            Control(
              ReadingPt.learn,
              () => setState(() => help = !help),
              selected: help,
            ),
            if (help) ...[Text(keyword), smallGap],
          ],
          Control(
            ReadingPt.why,
            () => setState(() => why = !why),
            selected: why,
          ),
          if (why) ...[
            Text(widget.reason ?? item.goal),
            smallGap,
            const Text(ReadingPt.pending),
          ],
        ],
        gap,
      ],
    );
  }
}
