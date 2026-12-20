import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;

import 'local_book.dart';
import 'local_notebook.dart';

import 'catalog.dart';
import 'recommend.dart';
import 'distribution.dart';

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'print.dart';
import 'device.dart';
import 'device_lock.dart';
import 'journal.dart';
import 'pt.dart';

void main() => runApp(
  Caderno(
    device: Device(),
    distribution: localDistribution(),
    internal: kDebugMode,
    useDeviceLock: kDebugMode,
  ),
);

class Caderno extends StatelessWidget {
  const Caderno({
    super.key,
    required this.device,
    required this.distribution,
    this.internal = false,
    this.useDeviceLock = false,
  });
  final bool internal;
  final bool useDeviceLock;
  final Device device;
  final Distribution distribution;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    builder: useDeviceLock ? (_, child) => DeviceLock(child: child!) : null,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: notebookTheme(),
    home: internal
        ? LocalNotebook(
            device: device,
            book: LocalBook(BookStorage()),
            feed: internalDistribution(),
            legacy: Notebook(device: device, distribution: distribution),
          )
        : Notebook(device: device, distribution: distribution),
  );
}

enum Screen {
  loading,
  failure,
  start,
  today,
  adjust,
  visit,
  detail,
  resume,
  deferred,
  picker,
  confirm,
  success,
  summary,
}

class Notebook extends StatefulWidget {
  const Notebook({super.key, required this.device, required this.distribution});
  final Device device;
  final Distribution distribution;
  @override
  State<Notebook> createState() => _NotebookState();
}

class _NotebookState extends State<Notebook> with WidgetsBindingObserver {
  late final ledger = Ledger(widget.device);
  Journal get j => ledger.current!;
  Screen page = Screen.loading;
  Timer? expiry;
  bool reloadPending = false, catalogError = false;
  List<Entry> get items => widget.distribution.entries;
  Entry? lookup(int? id) =>
      items.where((e) => e.id == id && e.available).firstOrNull;
  void refresh() {
    if (busy || page == Screen.loading || page == Screen.failure) {
      reloadPending = true;
      return;
    }
    load();
  }

  final scroll = ScrollController();
  final history = <(Screen, double, Entry?, int)>[];
  final top = FocusNode();
  Entry? active, recording;
  Phase? initial;
  bool celebrate = false,
      seeded = true,
      busy = false,
      conflict = false,
      playing = false,
      audioFailed = false;
  int support = 0, time = 5, day = 0;
  Set<int> routines = {};
  VoidCallback? recovery;
  bool get visiting =>
      page == Screen.visit || page == Screen.detail && active!.phase != j.phase;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    expiry?.cancel();
    scroll.dispose();
    top.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
    if (state == AppLifecycleState.paused &&
        page == Screen.detail &&
        !busy &&
        !visiting) {
      go(Screen.resume, reset: true);
    }
  }

  Future<void> load() async {
    expiry?.cancel();
    if (playing) widget.device.stop();
    playback++;
    playing = false;
    reloadPending = false;
    history.clear();
    setState(() {
      page = Screen.loading;
      recovery = null;
    });
    try {
      await ledger.load();
      if (!mounted) return;
      final feed = widget.distribution;
      catalogError = false;

      try {
        await feed.check();
        if (!mounted) return;
        if (!feed.expired) expiry = Timer(feed.remaining, refresh);
      } catch (_) {
        catalogError = true;
      }
      if (!mounted) return;
      if (reloadPending) {
        await load();
        return;
      }
      active = lookup(ledger.current?.selection);
      go(
        ledger.current == null
            ? Screen.start
            : active == null
            ? Screen.today
            : Screen.resume,
        reset: true,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          page = Screen.failure;
          recovery = load;
        });
      }
    }
  }

  void go(Screen next, {bool reset = false, Entry? entry, bool pop = false}) {
    playback++;
    if (playing) {
      widget.device.stop();
    }
    playing = audioFailed = false;
    support = 0;
    double offset = 0;
    int focus = -1;
    if (reset) {
      history.clear();
    } else if (pop && history.isNotEmpty) {
      final previous = history.removeLast();
      next = previous.$1;
      offset = previous.$2;
      active = previous.$3;
      focus = previous.$4;
    } else if (!pop) {
      history.add((
        page,
        scroll.hasClients ? scroll.offset : 0,
        active,
        top.traversalDescendants.toList().indexWhere(
          (node) => node.hasPrimaryFocus,
        ),
      ));
    }
    if (entry != null) {
      active = entry;
    }
    if ((next == Screen.detail || next == Screen.resume) &&
        lookup(active?.id) == null) {
      history.clear();
      next = Screen.today;
      active = null;
      focus = -1;
      offset = 0;
    }
    celebrate = next == Screen.success && !pop;
    setState(() => page = next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      scroll.jumpTo(offset.clamp(0, scroll.position.maxScrollExtent));
      final nodes = top.traversalDescendants.toList();
      if (focus >= 0 && focus < nodes.length) {
        nodes[focus].requestFocus();
      } else {
        top.requestFocus();
      }
    });
  }

  void returnPage() {
    if (page == Screen.detail &&
        !visiting &&
        history.lastOrNull?.$1 == Screen.detail) {
      final prior = history.last.$3!;
      save(j.choose(prior.id), () => go(Screen.detail, pop: true));
    } else {
      go(Screen.today, pop: true);
    }
  }

  void today() => go(Screen.today, reset: true);
  Future<void> save(Journal next, VoidCallback done) async {
    if (busy ||
        page == Screen.loading ||
        next.revision != (ledger.current?.revision ?? 0) + 1) {
      return;
    }
    setState(() {
      busy = true;
    });
    final result = await ledger.save(next);
    if (!mounted) return;
    setState(() => busy = false);
    if (result == Outcome.saved) {
      if (reloadPending) {
        await load();
        return;
      }
      done();
      return;
    }
    setState(() {
      conflict = result == Outcome.conflict;
      recovery = conflict ? load : () => save(next, done);
      page = Screen.failure;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void open(Entry a) {
    if (lookup(a.id) == null) {
      refresh();
      return;
    }
    if (a.phase != j.phase) {
      go(Screen.detail, entry: a);
      return;
    }
    save(j.choose(a.id), () => go(Screen.detail, entry: a));
  }

  void defer() => save(j.choose(null), () => go(Screen.deferred, reset: true));
  void change() {
    time = j.minutes;
    routines = {...j.routines};
    go(Screen.adjust);
  }

  void record(Entry a) {
    recording = a;
    day = 0;
    go(Screen.confirm);
  }

  int playback = 0;
  Future<void> hear(Entry a) async {
    if (playing) return;
    if (lookup(a.id) == null) {
      refresh();
      return;
    }
    setState(() {
      playing = true;
      audioFailed = false;
    });
    final request = ++playback;
    final ok = await widget.device.speak(a.en);
    if (mounted &&
        request == playback &&
        active == a &&
        page == Screen.detail) {
      setState(() {
        playing = false;
        audioFailed = !ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final phase = ledger.current == null
        ? null
        : visiting
        ? j.phase.other
        : j.phase;
    final margin = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    final art = page == Screen.today && j.suggest(items) != null;
    final root = history.isEmpty;
    return PopScope(
      canPop: root && !busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !busy && !root && page != Screen.failure) returnPage();
      },
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 608),
              child: Stack(
                children: [
                  AbsorbPointer(
                    absorbing: busy,
                    child: ExcludeFocus(
                      excluding: busy,
                      child: ExcludeSemantics(
                        excluding: busy,
                        child: SingleChildScrollView(
                          controller: scroll,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: margin,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 54,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        spacing: 12,
                                        children: [
                                          Text(
                                            Pt.brand,
                                            style: serif(18).copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (phase != null)
                                            Text(
                                              Pt.phaseLabel(visiting, phase),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              line(true),
                              Focus(
                                focusNode: top,
                                skipTraversal: true,
                                child: Semantics(
                                  key: ValueKey(page),
                                  container: true,
                                  scopesRoute: true,
                                  explicitChildNodes: true,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (art || page == Screen.start)
                                        Landscape(
                                          today: art,
                                          evening:
                                              art && j.phase == Phase.story,
                                        ),
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          margin,
                                          art ? 4 : 20,
                                          margin,
                                          36,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Reveal(
                                              key: ValueKey(page),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: body(),
                                              ),
                                            ),
                                            if (ledger.current != null &&
                                                page != Screen.failure &&
                                                page != Screen.loading) ...[
                                              space,
                                              line(),
                                              gap,
                                              if (page != Screen.resume) ...[
                                                label(warning),
                                                gap,
                                              ],
                                              Text(loss),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (busy)
                    Positioned.fill(
                      child: ColoredBox(
                        color: paper.withValues(alpha: .9),
                        child: Center(
                          child: live(
                            page == Screen.confirm ? Pt.registering : Pt.saving,
                          ),
                        ),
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

  List<Widget> body() {
    switch (page) {
      case Screen.loading:
        return [space, live(Pt.opening), gap, line(true)];
      case Screen.failure:
        return [
          label(Pt.rehearsal),
          gap,
          heading(Pt.checkRecords),
          gap,
          live(conflict ? Pt.stale : Pt.unreadable),
          space,
          mainAction(conflict ? Pt.reopen : retry, recovery!),
        ];
      case Screen.start:
        return [
          label(Pt.rehearsal),
          gap,
          heading(Pt.selectPhase),
          gap,
          const Text(warning),
          gap,
          const Text(loss),
          space,
          choices(
            phases,
            initial?.index,
            (i) => setState(() => initial = Phase.values[i]),
          ),
          gap,
          if (initial != null) ...[
            heading(journeys[initial!.index], 23),
            Text(initial == Phase.breeze ? Pt.breezeInfo : Pt.storyInfo),
            gap,
          ],
          heading(Pt.rehearsalHistory, 23),
          gap,
          choices(
            [Pt.priorHistory, Pt.noHistory],
            seeded ? 0 : 1,
            (i) => setState(() => seeded = i == 0),
          ),
          gap,
          if (initial == null) label(Pt.phaseHint),
          gap,
          control(
            Pt.begin,
            initial == null
                ? null
                : () => save(Journal.start(initial!, seeded), today),
            primary: true,
          ),
        ];
      case Screen.today:
        return selection();
      case Screen.visit:
        return [
          label(Pt.visitTitle),
          gap,
          heading(journeys[j.phase.other.index]),
          gap,
          Text(j.phase == Phase.breeze ? Pt.storyLimit : Pt.breezeLimit),
          control(origin, returnPage),
          gap,
          if (!items.any((a) => a.phase != j.phase)) label(Pt.noCards),
          for (final a in items.where((a) => a.phase != j.phase))
            option(a, j, () => open(a), explain: false),
          line(true),
          control(origin, returnPage),
        ];
      case Screen.adjust:
        return [
          heading(adjust),
          space,
          label(Pt.timeTitle),
          space,
          choices(
            [Pt.fiveMinutes, Pt.oneMinute],
            time == 5 ? 0 : 1,
            (i) => setState(() => time = i == 0 ? 5 : 1),
          ),
          space,
          heading(Pt.momentTitle, 23),
          const Text(Pt.choicesHint),
          gap,
          for (final (i, t) in moments.indexed)
            CheckboxListTile(
              key: MediaQuery.disableAnimationsOf(context)
                  ? ValueKey((i, routines.contains(i)))
                  : ValueKey(i),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(t),
              value: routines.contains(i),
              onChanged: (checked) => setState(() {
                if (checked == true) {
                  routines.add(i);
                } else {
                  routines.remove(i);
                }
              }),
            ),
          gap,
          mainAction(
            Pt.showOptions,
            () => save(j.adjust(time, routines), today),
          ),
          control(back, returnPage),
        ];
      case Screen.detail:
        return detail(active!);
      case Screen.resume:
        return [
          heading(Pt.resumeTitle),
          gap,
          Text(active!.name, style: serif(26)),
          gap,
          Text(active!.meta),
          gap,
          careNote(active!.care),
          gap,
          Text(active!.steps),
          gap,
          label(warning),
          gap,
          label(Pt.resumeNote),
          space,
          mainAction(
            Pt.resume(active!.name),
            () => go(Screen.detail, reset: true),
          ),
          control(Pt.chooseOther, () => save(j.choose(null), today)),
          control(cancel, defer),
        ];
      case Screen.deferred:
        return [
          heading(Pt.deferredTitle),
          gap,
          const Text(Pt.kept),
          space,
          mainAction(Pt.restart, today),
          control(summary, () => go(Screen.summary)),
        ];
      case Screen.picker:
        return [
          heading(register),
          gap,
          const Text(Pt.activityQuestion),
          gap,
          for (final a in items.where((a) => a.phase == j.phase))
            option(a, j, () => record(a), explain: false),
          control(back, returnPage),
        ];
      case Screen.confirm:
        final intent = j.record(recording!.id, day);
        return [
          label(register),
          gap,
          heading(recording!.name),
          gap,
          label(Pt.dayTitle),
          gap,
          choices(days, day, (i) => setState(() => day = i)),
          space,
          heading(Pt.participationQuestion, 24),
          gap,
          const Text(Pt.adapted),
          space,
          mainAction(confirm, () {
            // A completed write can precede disposal of the old button by one frame.
            if (page == Screen.confirm && intent.revision == j.revision + 1) {
              save(intent, () => go(Screen.success, reset: true));
            }
          }),
          control(back, returnPage),
          control(later, defer),
        ];
      case Screen.success:
        return [
          Sprig(j.total, bloom: celebrate),
          gap,
          heading(Pt.recorded),
          gap,
          Text('${recording!.name} · ${days[day]}'),
          gap,
          Text(
            totals(j, j.phase),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          space,
          mainAction(summary, () => go(Screen.summary)),
          control(again, () => record(recording!)),
          control(home, today),
        ];
      case Screen.summary:
        return [
          if (j.seeded || j.events.isNotEmpty) Sprig(j.total),
          gap,
          label(Pt.summaryTitle),
          gap,
          heading(journeys[j.phase.index]),
          gap,
          Text(
            totals(j, j.phase),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (j.phase.chapters.every(j.completed)) label(Pt.finished),
          for (final i in j.phase.chapters) ...[
            space,
            heading(moments[i], 23),
            Text(
              j.completed(i)
                  ? Pt.doneChapter
                  : items.where((e) => e.chapter == i).length == 2
                  ? Pt.pendingChapter
                  : Pt.pending,
            ),
            gap,
            ...chapterOptions(i),
          ],
          line(true),
          gap,
          control(home, today),
          control(back, returnPage),
        ];
    }
  }

  List<Widget> chapterOptions(int chapter) {
    final entries = items.where((a) => a.chapter == chapter);
    final shared =
        entries.length > 1 &&
        entries.every(
          (a) => !j.fits(a) && a.reason(j) == entries.first.reason(j),
        );
    return [
      if (entries.isEmpty) label(Pt.gapInGroup),
      if (shared) ...[label(entries.first.reason(j)), gap],
      for (final a in entries) option(a, j, () => open(a), explain: !shared),
    ];
  }

  List<Widget> selection() {
    final pick = j.suggest(items);
    final empty = items.isEmpty;
    final missing = j.phase.chapters.where(
      (i) => !items.any((a) => a.chapter == i),
    );
    return [
      if (pick == null) heading(days.first),
      if (widget.distribution.rejected) live(Pt.invalidCatalog),
      if (!empty &&
          j.selection != null &&
          lookup(j.selection) == null &&
          !missing.contains(recordedChapters[j.selection]))
        live(Pt.unavailable),
      if (!empty)
        for (final i in missing) ...[
          const SizedBox(height: 8),
          live(Pt.missing(moments[i])),
        ],
      SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (pick != null)
              label(j.count(pick.id) > 0 ? Pt.repeat : Pt.suggested),
            control(available(j.minutes), change),
          ],
        ),
      ),
      if (empty) ...[
        heading(
          catalogError
              ? Pt.catalogError
              : widget.distribution.expired
              ? Pt.expired
              : Pt.noCards,
          26,
        ),
        gap,
        mainAction(Pt.reload, refresh),
        control(later, defer),
        gap,
      ] else if (pick == null) ...[
        heading(Pt.noMatch, 26),
        gap,
        const Text(Pt.adjustHint),
        gap,
        mainAction(adjust, change),
        control(later, defer),
      ] else ...[
        heading(pick.name, 44),
        const SizedBox(height: 8),
        Text(pick.meta, style: const TextStyle(fontWeight: FontWeight.w600)),
        gap,
        careNote(pick.care),
        gap,
        mainAction(
          Pt.viewActivity,
          () => open(pick),
          semantics: '${Pt.viewActivity} · ${pick.name}',
        ),
        space,
        heading(Pt.alternatives, 23),
        gap,
      ],
      for (final a in items.where((a) => a.phase == j.phase && a != pick))
        option(a, j, () => open(a)),
      line(true),
      gap,
      if (!empty) ...[
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              control(explore, () => go(Screen.visit)),
              if (pick != null) control(later, defer),
            ],
          ),
        ),
        if (pick != null) control(adjust, change),
        if (lookup(j.selection) case final prior?)
          control(Pt.previousChoice, () => open(prior)),
        if (items.any((e) => e.phase == j.phase))
          control(register, () => go(Screen.picker)),
        control(Pt.refresh, refresh),
      ],
      control(summary, () => go(Screen.summary)),
      if (!empty) control(cancel, defer),
    ];
  }

  List<Widget> detail(Entry a) {
    final alt = j.alternativeFor(a, items);
    return [
      control(visiting ? origin : back, visiting ? leaveVisit : returnPage),
      if (!j.fits(a)) ...[label(Pt.consult(a.reason(j))), gap],
      heading(a.name, 36),
      gap,
      Text(a.meta, style: const TextStyle(fontWeight: FontWeight.w600)),
      gap,
      careNote(a.care),
      gap,
      line(true),
      gap,
      Text(a.goal),
      gap,
      Text(a.phrase, style: serif(24).copyWith(fontStyle: FontStyle.italic)),
      Text(a.translation),
      gap,
      heading(Pt.guide, 23),
      gap,
      choices(supports, support, (i) => setState(() => support = i)),
      gap,
      if (support == Support.direct.index) Text(a.steps),
      if (support == Support.steps.index) ...[
        Text('1. ${a.routine} · ${a.action}…'),
        gap,
        Text('2. ${a.phrase} (${a.translation})${a.ending}'),
        gap,
        const Text(Pt.numberedPause),
      ],
      if (support == Support.expressions.index) ...[
        Text('• ${a.cue}'),
        Text('• ${a.phrase} · ${a.translation}'),
        gap,
        Text(a.steps),
      ],

      control(
        playing
            ? Pt.playingAudio
            : audioFailed
            ? retry
            : Pt.listen,
        playing ? null : () => hear(a),
      ),
      if (audioFailed) ...[
        live(audioError),
        Text('${a.phrase} · ${a.translation}'),
      ],
      gap,
      if (!visiting && j.fits(a)) ...[label(Pt.putAway), space],
      if (j.fits(a)) ...[
        heading(Pt.why, 23),
        Text('${a.routine} · ${a.reason(j)}'),
      ],
      gap,
      label(Pt.draft),
      gap,
      if (!visiting) ...[
        if (j.fits(a)) ...[
          mainAction(j.count(a.id) > 0 ? again : register, () => record(a)),
          gap,
        ],
        control(Pt.swap, today),
        control(adjust, change),
        if (lookup(j.previous) case final prior?)
          control(Pt.previousChoice, () => open(prior)),
        control(later, defer),
        control(cancel, defer),
      ],
      space,
      heading(Pt.alternative, 23),
      gap,
      if (alt != null)
        option(alt, j, () => open(alt))
      else
        label(Pt.gapInGroup),
      line(true),
      if (visiting)
        control(back, returnPage)
      else
        control(explore, () => go(Screen.visit)),
    ];
  }

  void leaveVisit() {
    while (history.isNotEmpty && history.last.$1 != Screen.visit) {
      history.removeLast();
    }
    if (history.isNotEmpty) history.removeLast();
    returnPage();
  }
}

ThemeData notebookTheme() => ThemeData(
  scaffoldBackgroundColor: paper,
  colorScheme: ColorScheme.fromSeed(
    seedColor: green,
    surface: paper,
    primary: green,
    onSurface: ink,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 16, height: 1.4, color: ink),
  ),
);
