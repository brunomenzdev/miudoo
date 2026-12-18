import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'distribution.dart';
import 'field.dart';
import 'journal.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'print.dart';

enum _Page { today, explore, detail, garden }

class LocalNotebook extends StatefulWidget {
  const LocalNotebook({
    super.key,
    required this.book,
    required this.feed,
    required this.legacy,
  });
  final LocalBook book;
  final Distribution feed;
  final Widget legacy;
  @override
  State<LocalNotebook> createState() => _LocalNotebookState();
}

class _LocalNotebookState extends State<LocalNotebook>
    with WidgetsBindingObserver {
  LocalBook get book => widget.book;
  Distribution get feed => widget.feed;
  final name = TextEditingController();
  String phase = '';
  bool loading = true, failed = false, invalid = false, saved = false;
  _Page page = _Page.today, origin = _Page.today;
  Timer? expiry, poll;
  bool active = true, resumePending = false;
  int? selected;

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
    name.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active && !failed) {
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

  Future<void> write(Future<Outcome> Function() operation) async {
    if (loading) return;
    setState(() {
      loading = true;
    });
    try {
      final result = await operation();
      if (!mounted) return;
      failed = result != Outcome.saved;
      if (!failed && page == _Page.detail) {
        page = _Page.garden;
        saved = true;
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
      page = next;
      saved = false;
    });
  }

  void back() => go(page == _Page.detail ? origin : _Page.today);

  void open(Entry entry) {
    origin = page;
    selected = entry.id;
    go(_Page.detail);
  }

  void confirm(Entry item) {
    if (loading ||
        !feed.entries.any(
          (e) => e.id == item.id && e.version == item.version,
        )) {
      return;
    }
    final random = Random.secure();
    final now = feed.now();
    final event = Practice.confirm(
      intent: List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      child: 'local',
      author: 'adult',
      entry: item,
      day: now,
      now: now,
    );
    write(() => book.confirm(event));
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
    if (book.name.isEmpty) {
      return [
        heading(LocalPt.start),
        gap,
        const Text(LocalPt.intro),
        gap,
        const Text(LocalPt.loss),
        space,
        TextField(
          controller: name,
          maxLength: 48,
          decoration: const InputDecoration(labelText: LocalPt.name),
        ),
        gap,
        label(LocalPt.phase),
        gap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in LocalBook.phases)
              control(
                LocalPt.band(p),
                () => setState(() {
                  phase = p;
                }),
                selected: p == phase,
              ),
          ],
        ),
        space,
        if (invalid) live(LocalPt.invalid),
        control(LocalPt.save, () {
          if (name.text.trim().isEmpty || phase.isEmpty) {
            setState(() {
              invalid = true;
            });
            return;
          }
          write(() => book.profile(name.text, phase));
        }, primary: true),
        gap,
        legacy(),
      ];
    }
    final garden = Garden(book.events, 'local');
    final rows = feed.entries.where((e) => e.phaseKey == book.phase).toList();
    final suggestion =
        rows
            .where((e) => !garden.completed(e.journey, e.chapter))
            .firstOrNull ??
        rows.firstOrNull;
    final entry = page == _Page.detail
        ? rows.where((e) => e.id == selected).firstOrNull
        : suggestion;
    return [
      label('${book.name} · ${LocalPt.band(book.phase)}'),
      gap,
      if (page == _Page.garden) ...[
        heading(LocalPt.garden),
        gap,
        if (saved) live(LocalPt.done),
        gap,
        Text(LocalPt.total(garden)),
        space,
        for (final journey in book.events.map((e) => e.journey).toSet()) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: Sprig(min(4, garden.growth(journey)), bloom: saved),
          ),
          Text(LocalPt.growth(journey, garden)),
          line(),
        ],
      ],
      if (page == _Page.explore) ...[
        heading(LocalPt.explore),
        gap,
        for (final item in rows) ...[
          line(),
          control(item.name, () => open(item)),
          Text(LocalPt.facts(item)),
          gap,
        ],
      ],
      if (page == _Page.today) ...[heading(LocalPt.today, 44), gap],
      if (page != _Page.garden && entry == null) ...[
        live(LocalPt.gap),
        if (page == _Page.detail &&
            rows.any((e) => e.equivalents.contains(selected)))
          for (final item in rows.where(
            (e) => e.equivalents.contains(selected),
          ))
            control(
              LocalPt.equivalent(item),
              () => setState(() {
                selected = item.id;
              }),
              primary: true,
            ),
        control(LocalPt.retry, refresh),
      ],
      if (entry != null && (page == _Page.today || page == _Page.detail)) ...[
        if (page == _Page.today) ...[const Text(LocalPt.reason), space],
        heading(entry.name, 28),
        gap,
        label(LocalPt.facts(entry)),
        gap,
        if (page == _Page.detail) ...[
          Text(entry.goal),
          gap,
          Text(
            entry.en,
            style: serif(30).copyWith(fontStyle: FontStyle.italic),
          ),
          Text(entry.translation),
          gap,
          Text('${entry.action} “${entry.en}” ${entry.end}'),
          gap,
        ],
        Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: rust, width: 2)),
          ),
          padding: const EdgeInsets.only(left: 12),
          child: Text(entry.care),
        ),
        space,
        if (page == _Page.today)
          control(LocalPt.read, () => open(entry), primary: true)
        else ...[
          const Text(LocalPt.putAway),
          gap,
          control(LocalPt.confirm, () => confirm(entry), primary: true),
        ],
      ],
      if (page == _Page.today) ...[
        gap,
        line(),
        control(LocalPt.explore, () => go(_Page.explore)),
        control(LocalPt.garden, () => go(_Page.garden)),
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
          key: ValueKey((page, book.name, loading)),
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
