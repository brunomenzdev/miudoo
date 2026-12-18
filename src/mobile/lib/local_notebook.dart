import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'activity_guide.dart';
import 'device.dart';
import 'distribution.dart';
import 'field.dart';
import 'journal.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'garden_view.dart';
import 'history_view.dart';
import 'weekly.dart';
import 'preferences.dart';
import 'profile_form.dart';

enum _Page { today, explore, detail, garden, history, profile }

class LocalNotebook extends StatefulWidget {
  const LocalNotebook({
    super.key,
    required this.book,
    required this.feed,
    required this.legacy,
    this.device,
  });
  final LocalBook book;
  final Distribution feed;
  final Widget legacy;
  final Device? device;
  @override
  State<LocalNotebook> createState() => _LocalNotebookState();
}

class _LocalNotebookState extends State<LocalNotebook>
    with WidgetsBindingObserver {
  LocalBook get book => widget.book;
  Distribution get feed => widget.feed;
  late final Device device = widget.device ?? Device();
  String? visit;
  bool loading = true, failed = false, saved = false;
  _Page page = _Page.today, origin = _Page.today;
  Timer? expiry, poll;
  bool active = true, resumePending = false;
  int? get selected => book.open;
  _Page? destination;
  bool resumed = false;
  bool offer = false;
  Set<Milestone> priorAwards = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
    if (feed.validateOnline != null) {
      poll = Timer.periodic(const Duration(seconds: 15), (_) {
        if (active && !loading && !failed && !feed.checking) revalidate();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    expiry?.cancel();
    poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active && !failed) {
      if (!book.ready || page == _Page.profile) return;
      if (loading || feed.checking) {
        resumePending = true;
      } else {
        refresh();
      }
    }
  }

  void scheduleExpiry() {
    expiry?.cancel();
    if (!feed.expired) {
      expiry = Timer(feed.remaining, () {
        if (mounted) setState(() {});
      });
    }
  }

  void resumeIfNeeded() {
    if (mounted &&
        resumePending &&
        active &&
        !loading &&
        !feed.checking &&
        !failed) {
      resumePending = false;
      refresh();
    }
  }

  Future<void> revalidate() async {
    final version = feed.version;
    final expired = feed.expired;
    try {
      await feed.check(
        background: true,
        onInvalidate: () {
          if (mounted) setState(() {});
        },
      );
    } catch (_) {
      // Keep the garden available while instructions are blocked.
    }
    if (!mounted) return;
    scheduleExpiry();
    if (version != feed.version || expired != feed.expired) setState(() {});
    resumeIfNeeded();
  }

  Future<void> refresh() async {
    if (feed.checking) {
      resumePending = true;
      return;
    }
    setState(() {
      loading = true;
      failed = false;
    });
    expiry?.cancel();
    try {
      await book.load();
      if (book.open != null) {
        page = _Page.detail;
        resumed = true;
      } else if (page == _Page.detail) {
        page = _Page.today;
      }
      try {
        await feed.check();
      } catch (_) {
        // Recovery is offered alongside the local history.
      }
      if (!mounted) return;
      scheduleExpiry();
    } catch (_) {
      failed = true;
    }
    if (mounted) {
      setState(() {
        loading = false;
      });
      resumeIfNeeded();
    }
  }

  Future<void> write(
    Future<Outcome> Function() operation, {
    _Page? then,
  }) async {
    if (loading) return;
    if (!book.uncertain) destination = then;
    setState(() {
      loading = true;
    });
    try {
      final result = await operation();
      if (!mounted) return;
      failed = result != Outcome.saved;
      if (!failed && destination != null) {
        page = destination!;
        saved = page == _Page.garden;
        resumed = false;
        destination = null;
      } else if (!failed) {
        saved = offer = false;
      }
    } catch (_) {
      failed = true;
    }
    if (mounted) {
      setState(() {
        loading = false;
      });
      resumeIfNeeded();
    }
  }

  void go(_Page next) {
    setState(() {
      if (next == _Page.today) visit = null;
      page = next;
      saved = offer = false;
    });
  }

  void back() {
    if (page == _Page.detail) {
      write(() => book.bookmark(null), then: origin);
    } else {
      go(_Page.today);
    }
  }

  void open(Entry entry) {
    if (!available(entry)) return;
    if (page != _Page.detail) origin = page;
    write(() => book.bookmark(entry.id), then: _Page.detail);
  }

  bool available(Entry item) =>
      feed.entries.any((e) => e.id == item.id && e.version == item.version);
  Future<void> earlier(Entry entry) async {
    final date = await pickPracticeDate(context, feed.now());
    if (!mounted || date == null || !available(entry)) return;
    final yes = await confirmAction(
      context,
      LocalPt.recordOn(entry.name, date),
      LocalPt.accept,
    );
    if (mounted && yes && selected == entry.id) confirm(entry, date: date);
  }

  void confirm(Entry item, {bool yesterday = false, DateTime? date}) {
    if (loading || !available(item)) {
      return;
    }
    final random = Random.secure();
    final now = feed.now();
    if (date != null && civilDay(date).isAfter(civilDay(now))) return;
    offer = !book.offered && book.events.isEmpty;
    priorAwards = book.summary.awards;
    final event = Practice.confirm(
      intent: List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      child: 'local',
      author: 'adult',
      entry: item,
      day:
          date ??
          (yesterday ? civilDay(now).subtract(const Duration(days: 1)) : now),
      now: now,
    );
    write(() => book.confirm(event), then: _Page.garden);
  }

  List<Widget> content() {
    if (loading) return [const Center(child: CircularProgressIndicator())];
    if (failed) {
      return [
        live(LocalPt.error),
        control(
          LocalPt.retry,
          () => book.uncertain ? write(book.retry) : refresh(),
        ),
      ];
    }
    if (!book.ready || page == _Page.profile) {
      return [
        ProfileForm(
          book: book,
          now: feed.now,
          entries: feed.entries,
          save: (name, phase, options) => write(
            () => book.profile(name, phase, options: options),
            then: _Page.today,
          ),
          clear: () => write(book.clear, then: _Page.today),
        ),
        if (book.ready) control(LocalPt.back, back) else legacy(),
      ];
    }
    final garden = Garden(book.events, 'local');
    final phase = book.phaseAt(feed.now());
    final group = page == _Page.explore
        ? visit ?? (phase == outside ? ageBands.first : phase)
        : page == _Page.detail
        ? feed.entries.where((e) => e.id == selected).firstOrNull?.phaseKey ??
              phase
        : phase;
    final rows = feed.entries.where((e) => e.phaseKey == group).toList();
    final suggestion =
        rows
            .where((e) => !garden.completed(e.journey, e.chapter))
            .firstOrNull ??
        rows.firstOrNull;
    final entry = page == _Page.detail
        ? rows.where((e) => e.id == selected).firstOrNull
        : suggestion;
    return [
      label('${book.name} · ${LocalPt.band(phase)}'),
      if (group != phase) ...[
        gap,
        label(LocalPt.band(group)),
        const Text(LocalPt.visit),
      ],
      gap,
      if (page == _Page.garden)
        GardenView(
          book: book,
          now: feed.now(),
          saved: saved,
          offer: offer,
          earned: book.summary.awards.difference(priorAwards),
          changeGoal: (n) => write(() => book.setGoal(feed.now(), n)),
          dismiss: () => setState(() {
            saved = false;
          }),
        ),
      if (page == _Page.history)
        HistoryView(
          book: book,
          now: feed.now,
          entries: feed.entries,
          open: open,
          correct: (event, day) =>
              write(() => book.correct(event, day, feed.now())),
        ),
      if (page == _Page.explore) ...[
        heading(LocalPt.explore),
        gap,
        choices(
          ageBands.map(LocalPt.band).toList(),
          ageBands.indexOf(group),
          (i) => setState(() {
            visit = ageBands[i];
          }),
        ),
        gap,
        for (final item in rows) ...[
          line(),
          control(item.name, () => open(item)),
          Text(LocalPt.facts(item)),
          gap,
        ],
      ],
      if (page == _Page.today) ...[heading(LocalPt.today, 44), gap],
      if (page != _Page.garden && page != _Page.history && entry == null) ...[
        live(
          page == _Page.today && phase == outside
              ? LocalPt.uncovered
              : LocalPt.gap,
        ),
        if (page == _Page.detail &&
            rows.any((e) => e.equivalents.contains(selected)))
          for (final item in rows.where(
            (e) => e.equivalents.contains(selected),
          ))
            control(LocalPt.equivalent(item), () => open(item), primary: true),
        if (page != _Page.today || phase != outside)
          control(LocalPt.retry, refresh),
      ],
      if (entry != null && (page == _Page.today || page == _Page.detail)) ...[
        if (page == _Page.today) ...[const Text(LocalPt.reason), space],
        heading(entry.name, 28),
        gap,
        label(LocalPt.facts(entry)),
        gap,
        if (page == _Page.today) ...[
          careNote(entry.care),
          space,
          control(LocalPt.read, () => open(entry), primary: true),
        ] else ...[
          if (resumed) ...[label(LocalPt.resume), gap],
          ActivityGuide(
            initial: book.preferences.support ?? Support.direct,
            key: ValueKey((entry.id, entry.version)),
            item: entry,
            device: device,
            available: () => available(entry),
            hasEquivalent: rows.any((e) => entry.equivalents.contains(e.id)),
          ),
          space,
          control(LocalPt.confirm, () => confirm(entry), primary: true),
          control(LocalPt.yesterday, () => confirm(entry, yesterday: true)),
          control(LocalPt.previousDate, () => earlier(entry)),
          for (final alternative in rows.where(
            (e) => entry.equivalents.contains(e.id),
          ))
            control(LocalPt.equivalent(alternative), () => open(alternative)),
          control(
            LocalPt.change,
            () => write(() => book.bookmark(null), then: _Page.explore),
          ),
        ],
      ],
      if (page == _Page.today) ...[
        gap,
        line(),
        control(LocalPt.explore, () => go(_Page.explore)),
        control(LocalPt.garden, () => go(_Page.garden)),
        control(LocalPt.history, () => go(_Page.history)),
        control(LocalPt.settings, () => go(_Page.profile)),
        legacy(),
      ] else
        control(LocalPt.back, back),
    ];
  }

  Widget legacy() => control(
    LocalPt.legacy,
    () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => widget.legacy)),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: page == _Page.today,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && !loading && !failed) back();
    },
    child: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          key: ValueKey((page, book.ready, loading)),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [label(LocalPt.notice), space, ...content()],
          ),
        ),
      ),
    ),
  );
}
