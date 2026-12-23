import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'activity_guide.dart';
import 'activity_receipt.dart';
import 'pt.dart' show Pt, retry;
import 'device.dart';
import 'distribution.dart';
import 'field.dart';
import 'explore_view.dart';
import 'journal.dart';
import 'local_book.dart';
import 'onboarding.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'practice_confirmation.dart';
import 'garden_view.dart';
import 'history_view.dart';
import 'diary.dart';
import 'weekly.dart';
import 'preferences.dart';
import 'profile_view.dart';
import 'daily.dart';
import 'suggestion.dart';
import 'today_controls.dart';
import 'today_view.dart';
import 'routine_art.dart';
import 'journey_view.dart';
import 'reminders.dart';
import 'help_inbox.dart';
import 'family_page.dart';
import 'family_pt.dart';
import 'privacy_page.dart';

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
  final guideSession = GuideSession();
  ({String phase, String band})? visit;
  int? exploreReturn;
  JourneyReading journeyReading = JourneyReading();
  bool loading = true, failed = false, saved = false;
  _Page page = _Page.today, origin = _Page.today;
  final profileChanges = ValueNotifier(0);
  void updateProfile() {
    if (mounted && page == _Page.profile) {
      profileChanges.value++;
      setState(() {});
    }
  }

  Timer? expiry, poll, midnight;
  bool active = true, resumePending = false;
  bool get availableSelection => feed.entries.any((e) => e.id == selected);
  int? get selected => book.open;
  _Page? destination;
  String? recordingIntent;
  bool resumed = false;
  bool keepingPage = false;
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
      write(() => book.recordVisit(visibleVisit(next)), keep: _Page.today);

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
    profileChanges.dispose();
    expiry?.cancel();
    poll?.cancel();
    midnight?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active && !failed) {
      if (!book.ready) return;
      if (page == _Page.profile) {
        scheduleExpiry();
        updateProfile();
        return;
      }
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
      if (!mounted || !active || failed || !book.ready) return;
      if (page == _Page.profile) {
        updateProfile();
        scheduleExpiry();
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
        if (mounted) {
          if (page == _Page.profile) {
            updateProfile();
          } else {
            setState(() {});
          }
        }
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
      if (page == _Page.profile) {
        updateProfile();
      } else {
        refresh();
      }
    }
  }

  Future<void> revalidate() async {
    final rejected = feed.rejected;
    if (feed.checking) return;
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
    if (version != feed.version ||
        expired != feed.expired ||
        rejected != feed.rejected) {
      if (page == _Page.profile) {
        updateProfile();
      } else {
        setState(() {});
      }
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
      saved = false;
      destination = null;
      recordingIntent = null;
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
        keepingPage = false;
        loading = false;
      });
      resumeIfNeeded();
    }
  }

  Future<void> write(
    Future<Outcome> Function() operation, {
    _Page? then,
    _Page? keep,
  }) async {
    if (loading) return;
    if (!book.uncertain) destination = then;
    keepingPage = book.ready && keep == page;
    setState(() {
      loading = true;
    });
    try {
      final result = await operation();
      if (!mounted) return;
      failed = result != Outcome.saved;
      if (!failed && destination != null) {
        page = destination!;
        if (!book.ready) visit = null;
        saved =
            page == _Page.garden &&
            book.events.lastOrNull?.intent == recordingIntent &&
            recordingIntent != null;
        recordingIntent = null;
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
        keepingPage = false;
        loading = false;
      });
      resumeIfNeeded();
    }
  }

  DiaryReading diary = DiaryReading();
  void go(_Page next) {
    if (page == _Page.profile && next != page) {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
    }
    if (next == _Page.history) diary = DiaryReading();
    setState(() {
      if (next == _Page.today) visit = null;
      exploreReturn = null;
      if (next != _Page.journey) journeyReading = JourneyReading();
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
    guideSession.reset();
    if (!available(entry)) return;
    if (page != _Page.detail) origin = page;
    if (page == _Page.explore) exploreReturn = entry.id;
    write(() => book.bookmark(entry.id), then: _Page.detail);
  }

  bool available(Entry item) =>
      feed.entries.any((e) => e.id == item.id && e.version == item.version);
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
    recordingIntent = event.intent;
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

  static const tabs = [
    _Page.today,
    _Page.explore,
    _Page.journey,
    _Page.profile,
  ];

  Future<void> options(
    Daily daily,
    Suggestion choice,
    List<Entry> rows,
    String phase,
  ) async {
    final item = choice.entry;
    final revision = book.visit;
    final action = await showModalBottomSheet<VoidCallback>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (ctx) {
        void finish(VoidCallback action) => Navigator.pop(ctx, action);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading(LocalPt.optionsTitle, 26),
                gap,
                TodayControls(
                  choice: choice,
                  rows: rows,
                  access: daily,
                  includeSwap: false,
                  change: (next) => finish(() => changeToday(next)),
                  direct: () => finish(() => direct(item!)),
                  pause: () => finish(
                    () => write(
                      () => book.profile(
                        book.name,
                        phase,
                        options: book.preferences.pause(item!.id, true),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted ||
        action == null ||
        loading ||
        failed ||
        page != _Page.today) {
      return;
    }
    if (book.visit != revision ||
        daily.day != civilDay(feed.now()) ||
        item != null && !available(item)) {
      refresh();
      return;
    }
    action();
  }

  List<Widget> today(Daily daily, List<Entry> rows, String phase) {
    final suggestion = choose(daily);
    final entry = suggestion.entry;
    final done = book.events.any((e) => e.day == daily.day);
    void menu() => options(daily, suggestion, rows, phase);
    return [
      TodayHeader(
        name: book.name,
        now: feed.now(),
        done: done,
        profile: () => go(_Page.profile),
      ),
      if (daily.prompt != ReturnPrompt.none) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: const RoutineArt(RoutineScene.book),
        ),
        space,
        ...returnChoices(daily),
      ] else if (entry != null)
        ActivityCard(
          entry: entry,
          start: () => open(entry),
          options: menu,
          swap: () => changeToday(daily.adjust(daily.moment.dismiss(entry.id))),
        )
      else ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: const RoutineArt(RoutineScene.book),
        ),
        space,
        live(
          phase == outside
              ? book.preferences.birth == null
                    ? LocalPt.noAge
                    : LocalPt.uncovered
              : LocalPt.missing(suggestion.gap),
        ),
        gap,
        if (phase == outside || suggestion.gap == GapReason.paused)
          control(LocalPt.settings, () => go(_Page.profile), primary: true)
        else if (suggestion.gap == GapReason.noContent)
          control(LocalPt.retry, refresh, primary: true)
        else if (daily.undo != null)
          control(
            LocalPt.previous,
            () => changeToday(daily.restore()),
            primary: true,
          )
        else
          control(
            LocalPt.resumeNow,
            () => changeToday(daily.adjust(const Moment())),
            primary: true,
          ),
        if (phase != outside)
          TextButton(onPressed: menu, child: const Text(LocalPt.adjust)),
      ],
      const SizedBox(height: 8),
      ProgressPreview(
        events: book.events,
        today: daily.day,
        open: () => go(_Page.garden),
      ),
    ];
  }

  List<Widget> content() {
    final garden = page == _Page.garden || destination == _Page.garden;
    if (loading && !keepingPage) {
      if (destination == _Page.garden) {
        return [live(Pt.registering), const GardenSkeleton()];
      }
      if (garden) return [const GardenSkeleton()];
      return [const Center(child: CircularProgressIndicator())];
    }
    if (failed) {
      return [
        if (destination == _Page.garden) ...[
          Focus(autofocus: true, child: heading(LocalPt.checkingRecord, 26)),
          gap,
        ],
        live(LocalPt.error),
        control(
          garden ? retry : LocalPt.retry,
          () => book.uncertain ? write(book.retry) : refresh(),
          primary: destination == _Page.garden,
        ),
      ];
    }
    if (page == _Page.profile) {
      return [
        ProfileView(
          book: book,
          feed: feed,
          changes: profileChanges,
          save: (name, phase, options) =>
              book.profile(name, phase, options: options),
          edited: () {
            if (!book.ready || book.open != null) {
              visit = null;
              refresh();
            } else {
              setState(() {
                if (visit?.phase != book.phaseAt(feed.now())) visit = null;
              });
            }
          },
          family: () async {
            if (book.offerAccount) {
              await write(book.dismissAccountOffer, keep: _Page.profile);
              if (!mounted || failed) return;
            }
            if (!context.mounted) return;
            await Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => FamilyPage(book, feed)),
            );
          },
          dismiss: () => write(book.dismissAccountOffer, keep: _Page.profile),
          privacy: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => PrivacyPage(book)),
          ),
          reminders: reminders,
          help: () => help(),
          legacy: legacy(),
          back: back,
          clear: () => write(book.clear, then: _Page.today),
        ),
      ];
    }

    final phase = book.phaseAt(feed.now());
    if (page == _Page.garden) {
      return [
        GardenView(
          profile: '${book.name} · ${LocalPt.band(phase)}',
          back: back,
          events: book.events,
          plan: book.plan,
          now: feed.now(),
          saved: saved,
          receipt: saved && book.events.isNotEmpty
              ? ActivityReceipt(
                  key: ValueKey(book.events.last.intent),
                  event: book.events.last,
                  events: book.events,
                  entries: feed.entries,
                )
              : null,
          offer: offer,
          earned: book.summary.awards.difference(priorAwards),
          changeGoal: (n) => write(() => book.setGoal(feed.now(), n)),
          dismiss: () => setState(() => saved = false),
        ),
        if (saved && !offer && book.events.length == 2)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(),
                gap,
                const Text(LocalPt.reminderOffer),
                control(LocalPt.reminders, reminders),
              ],
            ),
          ),
      ];
    }
    final group = page == _Page.explore
        ? visit?.phase == phase
              ? visit!.band
              : (phase == outside ? ageBands.first : phase)
        : page == _Page.detail
        ? feed.entries.where((e) => e.id == selected).firstOrNull?.phaseKey ??
              phase
        : phase;
    final rows = feed.entries.where((e) => e.phaseKey == group).toList();
    final daily = access;
    if (page == _Page.today) return today(daily, rows, phase);
    if (page == _Page.explore) {
      return [
        ExploreView(
          profile: '${book.name} · ${LocalPt.band(phase)}',
          band: group,
          visiting: group != phase,
          rows: rows,
          catalogEmpty: feed.entries.isEmpty,
          select: (band) => setState(() {
            exploreReturn = null;
            visit = (phase: phase, band: band);
          }),
          returnTo: exploreReturn,
          open: open,
          retry: refresh,
          back: back,
        ),
      ];
    }
    final entry = page == _Page.detail
        ? rows.where((e) => e.id == selected).firstOrNull
        : null;
    return [
      if (page == _Page.history) control(LocalPt.back, back),
      if (page != _Page.detail || entry == null) ...[
        label('${book.name} · ${LocalPt.band(phase)}'),
        if (group != phase) ...[
          gap,
          label(LocalPt.band(group)),
          const Text(LocalPt.visit),
        ],
        if (page != _Page.journey) gap,
      ],
      if (page == _Page.journey)
        JourneyView(
          rows: feed.entries,
          events: book.events,
          phase: phase,
          reading: journeyReading,
          open: open,
          retry: refresh,
          actions: Wrap(
            spacing: 12,
            children: [
              TextButton.icon(
                onPressed: () => go(_Page.garden),
                icon: const Icon(Icons.insights_outlined),
                label: const Text(LocalPt.garden),
              ),
              TextButton.icon(
                onPressed: () => go(_Page.history),
                icon: const Icon(Icons.history),
                label: const Text(LocalPt.history),
              ),
            ],
          ),
        ),
      if (page == _Page.history)
        HistoryView(
          reading: diary,
          explore: () => go(_Page.explore),
          assess: (event, assessment) =>
              write(() => book.assess(event, assessment), keep: _Page.history),
          book: book,
          now: feed.now,
          entries: feed.entries,
          open: open,
          correct: (event, day) => write(
            () => book.correct(event, day, feed.now()),
            keep: _Page.history,
          ),
        ),
      if (page == _Page.detail && entry == null) ...[
        live(LocalPt.gap),
        for (final item in rows.where((e) => e.equivalents.contains(selected)))
          control(LocalPt.equivalent(item), () => open(item), primary: true),
        control(LocalPt.retry, refresh),
      ],
      if (entry != null && page == _Page.detail) ...[
        ActivityGuide(
          session: guideSession,
          profile: '${book.name} · ${LocalPt.band(phase)}',
          visit: group != phase
              ? '${LocalPt.visit} · ${LocalPt.band(group)}'
              : null,
          back: back,
          resumed: resumed,
          retryCatalog: feed.rejected ? revalidate : null,
          variation: variant(entry),
          toggle: () => write(
            () => book.bookmark(
              entry.id,
              variationVersion: variant(entry) ? null : entry.version,
            ),
            keep: _Page.detail,
          ),
          level: book.preferences.level,
          initial: book.preferences.support ?? Support.direct,
          key: ValueKey((entry.id, entry.version)),
          item: entry,
          device: device,
          available: () => available(entry),
          hasEquivalent: rows.any((e) => entry.equivalents.contains(e.id)),
          now: feed.now,
          name: book.name,
          allowYesterday: true,
          confirm: (date) {
            if (selected != entry.id ||
                guideSession.stageFor(entry) != GuideStage.recording) {
              return;
            }
            confirm(
              entry,
              date: date.day,
              yesterday: date.choice == Registration.yesterday,
            );
          },
          report: guideAction(
            Icons.flag_outlined,
            LocalPt.report,
            () => help(entry),
          ),
          actions: [
            for (final alternative in rows.where(
              (e) => entry.equivalents.contains(e.id),
            ))
              guideAction(
                Icons.compare_arrows_rounded,
                LocalPt.equivalent(alternative),
                () => open(alternative),
              ),
            guideAction(
              Icons.shuffle_rounded,
              LocalPt.change,
              () => write(() => book.bookmark(null), then: _Page.explore),
            ),
          ],
        ),
      ],
      if (page != _Page.history && (page != _Page.detail || entry == null))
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
      bottomNavigationBar:
          book.ready &&
              (!loading || keepingPage) &&
              !failed &&
              (tabs.contains(page) || page == _Page.garden) &&
              MediaQuery.viewInsetsOf(context).bottom == 0
          ? NotebookNavigation(
              current: tabs.indexOf(
                page == _Page.garden ? _Page.journey : page,
              ),
              select: (index) {
                if (!loading && tabs[index] != page) go(tabs[index]);
              },
            )
          : null,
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
            : AbsorbPointer(
                absorbing: loading,
                child: SingleChildScrollView(
                  key: ValueKey((page, book.ready, loading && !keepingPage)),
                  padding: page == _Page.profile
                      ? EdgeInsets.fromLTRB(
                          MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
                          16,
                          MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
                          24,
                        )
                      : page == _Page.journey || page == _Page.history
                      ? const EdgeInsets.fromLTRB(20, 14, 20, 24)
                      : page == _Page.explore
                      ? const EdgeInsets.fromLTRB(16, 18, 16, 24)
                      : page == _Page.today
                      ? const EdgeInsets.fromLTRB(20, 10, 20, 20)
                      : (page == _Page.garden ||
                                page == _Page.detail && availableSelection) &&
                            (!loading || keepingPage) &&
                            !failed
                      ? const EdgeInsets.only(bottom: 24)
                      : const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: content(),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    ),
  );
}
