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
import 'onboarding.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'garden_view.dart';
import 'history_view.dart';
import 'weekly.dart';
import 'preferences.dart';
import 'profile_form.dart';
import 'daily.dart';
import 'suggestion.dart';
import 'today_controls.dart';
import 'journey_view.dart';
import 'reminders.dart';
import 'help_inbox.dart';
import 'family_page.dart';
import 'family_pt.dart';
import 'privacy_page.dart';
import 'privacy_pt.dart';

enum _Page { today, explore, detail, garden, history, profile, journey }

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
  Timer? expiry, poll, midnight;
  bool active = true, resumePending = false;
  int? get selected => book.open;
  _Page? destination;
  bool resumed = false;
  bool offer = false;
  Set<Milestone> priorAwards = {};
  Daily get access => Daily.arrive(book.visit, feed.now(), book.events);
  Suggestion choose(Daily daily) => suggestNow(
    entries: feed.entries,
    phase: book.phaseAt(feed.now()),
    now: feed.now(),
    events: book.events,
    preferences: book.preferences,
    ratings: book.ratings,
    moment: daily.moment,
    previousDay: daily.previous,
  );

  Daily visibleVisit(Daily daily) {
    if (page != _Page.today ||
        daily.prompt != ReturnPrompt.none ||
        feed.expired) {
      return daily;
    }
    return daily.show(choose(daily).entry?.id);
  }

  Future<void> remember() async {
    if (!book.ready) return;
    final result = await book.recordVisit(visibleVisit(access));
    if (result != Outcome.saved) failed = true;
  }

  void changeToday(Daily next) =>
      write(() => book.recordVisit(visibleVisit(next)));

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
    midnight?.cancel();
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
    midnight?.cancel();
    final now = feed.now();
    final tomorrow = now.isUtc
        ? DateTime.utc(now.year, now.month, now.day + 1)
        : DateTime(now.year, now.month, now.day + 1);
    midnight = Timer(tomorrow.difference(now), () {
      if (!mounted ||
          !active ||
          failed ||
          !book.ready ||
          page == _Page.profile) {
        return;
      }
      if (loading || feed.checking) {
        resumePending = true;
      } else {
        refresh();
      }
    });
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
    if (version != feed.version || expired != feed.expired) {
      setState(() {});
      if (page == _Page.today && book.ready && !loading && !failed) {
        changeToday(access);
      }
    }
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
      await remember();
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
      if (!failed && page == _Page.today) await remember();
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
    if (next == _Page.today && book.ready) changeToday(access);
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

  bool variant(Entry item) =>
      item.variation != null &&
      book.open == item.id &&
      book.variationVersion == item.version &&
      feed.entries.any((e) => item.equivalents.contains(e.id));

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
      variation: variant(item),
      day:
          date ??
          (yesterday ? civilDay(now).subtract(const Duration(days: 1)) : now),
      now: now,
    );
    final daily = access;
    final next =
        yesterday &&
            daily.prompt == ReturnPrompt.yesterday &&
            daily.previous == item.id
        ? daily.respond(ReturnAnswer.completed)
        : daily;
    write(() => book.confirm(event, access: next), then: _Page.garden);
  }

  Future<void> direct(Entry item) async {
    final date = feed.now();
    final yes = await confirmAction(
      context,
      LocalPt.recordOn(item.name, date),
      LocalPt.accept,
    );
    if (mounted && yes && available(item)) confirm(item, date: date);
  }

  List<Widget> returnChoices(Daily daily) {
    final prior = feed.entries.where((e) => e.id == daily.previous).firstOrNull;
    void reply(ReturnAnswer choice) => changeToday(daily.respond(choice));
    if (daily.prompt == ReturnPrompt.yesterday) {
      return [
        if (prior != null) ...[
          heading(LocalPt.yesterdayQuestion(prior.name), 28),
          space,
          control(
            LocalPt.didIt,
            () => confirm(prior, yesterday: true),
            primary: true,
          ),
          control(LocalPt.didNot, () => reply(ReturnAnswer.declined)),
        ] else
          live(LocalPt.gap),
        control(LocalPt.skip, () => reply(ReturnAnswer.skipped)),
      ];
    }
    return [
      heading(LocalPt.planning, 28),
      space,
      control(
        LocalPt.proceed,
        () => reply(ReturnAnswer.continued),
        primary: true,
      ),
      if (prior != null)
        control(LocalPt.review, () async {
          await write(
            () => book.recordVisit(daily.respond(ReturnAnswer.reviewed)),
          );
          if (mounted && !failed && available(prior)) open(prior);
        }),
      control(
        LocalPt.replan,
        () => write(
          () => book.recordVisit(daily.respond(ReturnAnswer.replanned)),
          then: _Page.profile,
        ),
      ),
    ];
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
    if (page == _Page.profile) {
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
        control(LocalPt.back, back),
      ];
    }

    final phase = book.phaseAt(feed.now());
    final group = page == _Page.explore
        ? visit ?? (phase == outside ? ageBands.first : phase)
        : page == _Page.detail
        ? feed.entries.where((e) => e.id == selected).firstOrNull?.phaseKey ??
              phase
        : phase;
    final rows = feed.entries.where((e) => e.phaseKey == group).toList();
    final daily = access;
    final asking = page == _Page.today && daily.prompt != ReturnPrompt.none;
    final suggestion = choose(daily);
    final entry = page == _Page.detail
        ? rows.where((e) => e.id == selected).firstOrNull
        : page == _Page.explore
        ? rows.firstOrNull
        : suggestion.entry;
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
          events: book.events,
          plan: book.plan,
          now: feed.now(),
          saved: saved,
          offer: offer,
          earned: book.summary.awards.difference(priorAwards),
          changeGoal: (n) => write(() => book.setGoal(feed.now(), n)),
          dismiss: () => setState(() {
            saved = false;
          }),
        ),
      if (page == _Page.garden &&
          saved &&
          !offer &&
          book.events.length == 2) ...[
        gap,
        line(),
        gap,
        const Text(LocalPt.reminderOffer),
        control(LocalPt.reminders, reminders),
      ],
      if (page == _Page.journey)
        JourneyView(
          rows: feed.entries
              .where(
                (e) =>
                    e.phaseKey == phase ||
                    book.events.any((event) => event.journey == e.journey),
              )
              .toList(),
          events: book.events,
          open: open,
        ),
      if (page == _Page.history)
        HistoryView(
          assess: (event, assessment) =>
              write(() => book.assess(event, assessment)),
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
      if (asking) ...returnChoices(daily),
      if (!asking &&
          page != _Page.garden &&
          page != _Page.journey &&
          page != _Page.history &&
          entry == null) ...[
        live(
          page == _Page.today && phase == outside
              ? book.preferences.birth == null
                    ? LocalPt.noAge
                    : LocalPt.uncovered
              : page == _Page.today
              ? LocalPt.missing(suggestion.gap)
              : LocalPt.gap,
        ),
        if (page == _Page.detail &&
            rows.any((e) => e.equivalents.contains(selected)))
          for (final item in rows.where(
            (e) => e.equivalents.contains(selected),
          ))
            control(LocalPt.equivalent(item), () => open(item), primary: true),
        if (page != _Page.today ||
            phase != outside && suggestion.gap == GapReason.noContent)
          control(LocalPt.retry, refresh),
      ],
      if (!asking &&
          entry != null &&
          (page == _Page.today || page == _Page.detail)) ...[
        if (page == _Page.today) ...[
          Text(LocalPt.reasonNow(suggestion.reason!)),
          space,
        ],
        heading(entry.name, 28),
        gap,
        label(LocalPt.facts(entry)),
        gap,
        if (page == _Page.today) ...[
          careNote(entry.care),
          space,
          control(LocalPt.read, () => open(entry), primary: true),
          gap,
          Text(
            LocalPt.times(
              book.events.where((e) => e.activity == entry.id).length,
            ),
          ),
        ] else ...[
          if (resumed) ...[label(LocalPt.resume), gap],
          ActivityGuide(
            variation: variant(entry),
            toggle: () => write(
              () => book.bookmark(
                entry.id,
                variationVersion: variant(entry) ? null : entry.version,
              ),
              then: _Page.detail,
            ),
            level: book.preferences.level,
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
          control(LocalPt.report, () => help(entry)),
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
        if (!asking && phase != outside)
          TodayControls(
            choice: suggestion,
            rows: rows,
            access: daily,
            change: changeToday,
            pause: () => write(
              () => book.profile(
                book.name,
                phase,
                options: book.preferences.pause(entry!.id, true),
              ),
            ),
            direct: () => direct(entry!),
          ),
        control(LocalPt.explore, () => go(_Page.explore)),
        control(LocalPt.journey, () => go(_Page.journey)),
        control(LocalPt.garden, () => go(_Page.garden)),
        control(LocalPt.history, () => go(_Page.history)),
        if (book.events.isNotEmpty) control(LocalPt.reminders, reminders),
        control(LocalPt.settings, () => go(_Page.profile)),
        if (!asking && book.offerAccount) ...[
          gap,
          line(),
          gap,
          heading(FamilyPt.accountOffer, 22),
          gap,
          const Text(FamilyPt.accountBenefit),
        ],
        control(FamilyPt.title, () async {
          if (book.offerAccount) {
            await write(book.dismissAccountOffer);
            if (!mounted || failed) return;
          }
          if (!context.mounted) return;
          await Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => FamilyPage(book, feed)),
          );
        }),
        if (!asking && book.offerAccount) ...[
          control(FamilyPt.localOnly, () => write(book.dismissAccountOffer)),
          gap,
          line(),
          gap,
        ],
        control(
          PrivacyPt.title,
          () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => PrivacyPage(book)),
          ),
        ),
        control(LocalPt.help, () => help()),
        legacy(),
      ] else
        control(LocalPt.back, back),
    ];
  }

  void reminders() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => ReminderPage(device: device)),
  );

  void help([Entry? item]) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          HelpPage(inbox: HelpInbox(HelpStorage(), localService), item: item),
    ),
  );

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
        child: !loading && !failed && !book.ready
            ? Onboarding(
                book: book,
                now: feed.now,
                save: (name, phase, options) => write(
                  () => book.profile(name, phase, options: options),
                  then: _Page.today,
                ),
                account: control(
                  FamilyPt.title,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => FamilyPage(book, feed),
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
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
