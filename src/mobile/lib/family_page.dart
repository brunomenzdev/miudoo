import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'activity_guide.dart';
import 'activity_receipt.dart';
import 'assessment.dart';
import 'assessment_form.dart';
import 'garden_view.dart';
import 'preferences.dart';
import 'practice_confirmation.dart';
import 'practice.dart';
import 'private_form.dart';
import 'review_form.dart';
import 'weekly.dart';
import 'catalog.dart';
import 'device.dart';
import 'daily.dart';
import 'today_controls.dart';
import 'distribution.dart';
import 'family.dart';
import 'family_history.dart';
import 'diary.dart';
import 'plan_page.dart';
import 'billing_pt.dart';
import 'family_suggestion.dart';
import 'family_pt.dart';
import 'privacy_page.dart';
import 'privacy_pt.dart';
import 'reminders.dart';
import 'field.dart';
import 'history_view.dart';
import 'help_inbox.dart';
import 'journey_view.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'pt.dart' show Pt;
import 'test_service.dart';

enum _View {
  list,
  notices,
  profiles,
  members,
  choose,
  journey,
  guide,
  garden,
  add,
  edit,
  personal,
  review,
}

class FamilyPage extends StatefulWidget {
  const FamilyPage(this.book, this.feed, {super.key});
  final LocalBook book;
  final Distribution feed;
  @override
  State<FamilyPage> createState() => _FamilyPageState();
}

class _FamilyPageState extends State<FamilyPage> with WidgetsBindingObserver {
  final client = FamilyClient(FamilyStorage(), localService);
  final email = TextEditingController(),
      pin = TextEditingController(),
      name = TextEditingController(),
      familyName = TextEditingController(),
      recipient = TextEditingController();
  bool adult = false,
      authority = false,
      admin = false,
      busy = false,
      active = true,
      variation = false;
  final nickname = TextEditingController(), birth = TextEditingController();
  String? phase, message;
  PendingFailure? rejection;
  String? get reason => rejection?.matches(client.queue.firstOrNull) == true
      ? rejection!.reason ?? 'invalid'
      : null;
  int? editingRevision;
  final sharedRoutines = <String>{};
  Json? directory;
  List<Json> notices = [];
  _View view = _View.list;
  JourneyReading journeyReading = JourneyReading();
  (String, String)? journeyProfile;

  JourneyReading readingFor(String family, String child) {
    if (journeyProfile != (family, child)) {
      journeyReading = JourneyReading();
      journeyProfile = (family, child);
    }
    return journeyReading;
  }

  (String, String)? journeyOrigin;

  bool get fromJourney {
    final snapshot = client.snapshot;
    return view == _View.guide &&
        snapshot != null &&
        journeyOrigin == (snapshot['id'], client.selected) &&
        snapshot.list('children').any((c) => c['id'] == client.selected);
  }

  void closeGuide() =>
      setState(() => show(fromJourney ? _View.journey : _View.profiles));
  Entry? entry;
  String? browsing, confirmedIntent;
  bool registering = false;
  final guideSession = GuideSession();
  final grants = <String>{}, participants = <String>{};
  late Timer timer;
  final device = Device();
  int ticks = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    run(() async {
      await client.load();
      await sync();
    });
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!active || !client.signedIn) return;
      if (client.snapshot?['plan']?['active'] == true && !client.entitled ||
          client.snapshot == null && view != _View.list ||
          entry != null && !available()) {
        setState(() {});
      }
      if (++ticks % 15 == 0 && !busy) {
        run(sync, silent: true);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      active = state == AppLifecycleState.resumed;
      // The shared page unmounts its content in the background.
      if (!active) confirmedIntent = null;
    });
    if (active && !busy) {
      run(sync, silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer.cancel();
    nickname.dispose();
    birth.dispose();
    for (final c in [email, pin, name, familyName, recipient]) {
      c.dispose();
    }
    super.dispose();
  }

  void show(_View target) {
    if (target == _View.list) {
      diaryProfile = null;
      diary = DiaryReading();
    }
    if (target != _View.guide) {
      if (target != _View.journey || !fromJourney) {
        journeyReading = JourneyReading();
      }
      journeyOrigin = null;
    }
    view = target;
    guideSession.reset();
    browsing = null;
    confirmedIntent = null;
    entry = null;
    participants.clear();
    grants.clear();
    admin = false;
    variation = false;
  }

  Future<void> sync() async {
    if (!client.loaded) await client.load();
    if (!client.signedIn) return;
    if (view == _View.notices) {
      notices = (await client.call('notices', {})).list('items');
    } else if (view == _View.list) {
      directory = await client.call('list', {});
    }
    if (client.currentId != null) {
      await client.sync();
    }
    rejection = null;
  }

  Future<void> run(
    Future<void> Function() action, {
    bool silent = false,
  }) async {
    if (busy) return;
    busy = true;
    if (!silent) {
      setState(() => message = null);
    }
    try {
      await action();
      await rememberToday();
      if (silent && message == FamilyPt.offline) {
        message = null;
      }
    } on PendingFailure catch (e) {
      rejection = e;
      message = null;
    } on ServiceFailure catch (e) {
      message = switch (e.status) {
        400 || 429 => FamilyPt.invalid,
        401 => FamilyPt.expired,
        403 => FamilyPt.denied,
        409 => e.reason == 'duplicate' ? FamilyPt.duplicate : FamilyPt.conflict,
        _ => FamilyPt.offline,
      };
      if (e.status == 403 || e.status == 401) {
        directory = null;
        show(_View.list);
      }
    } catch (_) {
      message = FamilyPt.offline;
    } finally {
      busy = false;
      if (mounted) setState(() {});
    }
  }

  Widget button(
    String title,
    Future<void> Function() action, {
    bool primary = false,
  }) => control(title, busy ? null : () => run(action), primary: primary);
  Widget input(TextEditingController c, String text, {bool secret = false}) =>
      notebookInput(text, controller: c, secret: secret);
  Widget check(String text, bool value, ValueChanged<bool> change) =>
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(text),
        value: value,
        onChanged: busy ? null : (v) => setState(() => change(v == true)),
      );
  List<Widget> login() => [
    const Text(FamilyPt.synthetic),
    input(email, FamilyPt.email),
    button(FamilyPt.request, () async {
      await client.call('code', {'email': email.text.trim()});
      message = FamilyPt.sent;
    }),
    input(pin, FamilyPt.pin, secret: true),
    input(name, FamilyPt.name),
    check(FamilyPt.adult, adult, (v) => adult = v),
    check(FamilyPt.authority, authority, (v) => authority = v),
    if (adult && authority)
      button(FamilyPt.enter, () async {
        final values = {
          'email': email.text.trim(),
          'code': pin.text.trim(),
          'name': name.text.trim(),
          'adult': adult,
          'authority': authority,
        };
        pin.clear();
        await client.login(values);
        await sync();
      }, primary: true),
  ];
  Future<void> open(String id) async {
    if (client.snapshot?['id'] == id) {
      show(_View.profiles);
    }
    await client.call('open', {'family': id});
    await client.refresh(id);
    show(_View.profiles);
    await client.sync();
  }

  Future<void> reply(Json invite, bool accept) async {
    await client.call('reply', {
      'family': invite['family'],
      'invite': invite['id'],
      'accept': accept,
    });
    await sync();
    if (accept) await open(invite['family']);
  }

  Future<void> privacy() async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PrivacyPage(widget.book, client: client),
      ),
    );
    if (!mounted) return;
    if (!client.signedIn || client.currentId == null) {
      directory = null;
      show(_View.list);
    }
    await sync();
  }

  Future<void> openNotice(Json row) async {
    final checked = await client.call('notice', {'id': row['id']});
    if (!mounted) return;
    if (checked['family'] != null) {
      await open(checked['family']);
    } else if (checked['kind'] == 'billing') {
      await planPage(payments: true);
    } else {
      await privacy();
    }
  }

  List<Widget> inbox() => [
    heading(FamilyPt.notices, 24),
    if (notices.isEmpty) const Text(FamilyPt.noNotices),
    for (final row in notices)
      button(
        FamilyPt.serviceNotice(
          row['kind'],
          row['read'],
          localTime(row['created']),
        ),
        () => openNotice(row),
      ),
  ];

  List<Widget> list() {
    final book = widget.book;
    return [
      for (final row in directory?.list('families') ?? []) ...[
        if (FamilyPt.inactivity[row['inactivity']] case final warning?)
          label(warning),
        button(row['name'], () => open(row['id']), primary: true),
      ],
      if (client.snapshot != null && directory == null)
        button(client.snapshot!['name'], () async => show(_View.profiles)),
      for (final row in directory?.list('invitations') ?? []) ...[
        label(FamilyPt.sentBy(row['sender'] ?? FamilyPt.former)),
        Text(FamilyPt.invitation(row['name'], row['admin'], row['count'])),
        if (row['expires'] != null) Text(invitationExpiry(row)),
        button(FamilyPt.accept, () => reply(row, true)),
        button(FamilyPt.decline, () => reply(row, false)),
      ],
      button(LocalPt.help, () async {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => HelpPage(
              inbox: HelpInbox(AccountHelpStorage(client), client.service),
            ),
          ),
        );
        if (mounted) await sync();
      }),
      button(FamilyPt.notices, () async {
        notices = (await client.call('notices', {})).list('items');
        show(_View.notices);
      }),
      if (client.transferring)
        button(FamilyPt.resume, () async {
          await client.resumeTransfer();
          show(_View.profiles);
          message = FamilyPt.verified;
        })
      else if (book.ready) ...[
        gap,
        input(familyName, FamilyPt.familyName),
        gap,
        Text(
          FamilyPt.preview(
            book.name,
            book.phaseAt(widget.feed.now()),
            book.events.length,
          ),
        ),
        gap,
        const Text(FamilyPt.separate),
        button(FamilyPt.create, () async {
          if (familyName.text.trim().isEmpty) {
            message = FamilyPt.invalid;
            return;
          }
          final copy = preview(book, widget.feed.now());
          if (!await confirmAction(
            context,
            FamilyPt.separate,
            FamilyPt.create,
          )) {
            return;
          }
          await client.transfer(familyName.text.trim(), copy);
          show(_View.profiles);
          message = FamilyPt.verified;
        }, primary: true),
      ],
      if (client.pending.isEmpty && !client.transferring)
        button(FamilyPt.signOut, () async {
          await client.logout();
          directory = null;
          adult = authority = false;
        })
      else
        label(FamilyPt.waiting),
    ];
  }

  String invitationExpiry(Json row) {
    return FamilyPt.expires(localTime(row['expires']));
  }

  String localTime(String value) {
    final date = DateTime.parse(value).toLocal();
    return '${LocalPt.date(date)} · ${TimeOfDay.fromDateTime(date).format(context)}';
  }

  String scope(Json family, Json grant) => FamilyPt.scope(
    grant['admin'],
    family
        .list('children')
        .where((c) => grant['children'].contains(c['id']))
        .map((c) => c['name'] as String),
  );
  List<Widget> members(Json family) => [
    heading(FamilyPt.manage, 24),
    for (final m in family.list('members')) ...[
      label(m['mine'] ? FamilyPt.me : m['name']),
      Text(scope(family, m)),
      gap,
      if (!m['mine'] && !m['admin'])
        button(FamilyPt.revoke, () async {
          if (!await confirmAction(
            context,
            FamilyPt.warning,
            FamilyPt.revoke,
          )) {
            return;
          }
          await client.call('revoke', {
            'family': family['id'],
            'member': m['id'],
          });
          await sync();
        }),
    ],
    const Text(FamilyPt.permissions),
    gap,
    for (final i in family.list('invites')) ...[
      label(i['email']),
      Text(scope(family, i)),
      Text(invitationExpiry(i)),
      button(FamilyPt.resend, () async {
        if (!await confirmAction(
          context,
          FamilyPt.replaceInvite,
          FamilyPt.resend,
        )) {
          return;
        }
        await client.call('invite', {
          'family': family['id'],
          'email': i['email'],
          'children': i['children'],
          'admin': i['admin'],
        });
        await sync();
      }),
      button(FamilyPt.cancel, () async {
        await client.call('cancel', {
          'family': family['id'],
          'invite': i['id'],
          'accept': false,
        });
        await sync();
      }),
    ],
    line(),
    gap,
    const Text(FamilyPt.inviteHint),
    input(recipient, FamilyPt.email),
    check(FamilyPt.admin, admin, (v) => admin = v),
    if (!admin)
      for (final c in family.list('children'))
        check(
          c['name'],
          grants.contains(c['id']),
          (v) => v ? grants.add(c['id']) : grants.remove(c['id']),
        ),
    if (admin || grants.isNotEmpty)
      button(FamilyPt.invite, () async {
        await client.call('invite', {
          'family': family['id'],
          'email': recipient.text.trim(),
          'admin': admin,
          'children': admin ? [] : grants.toList(),
        });
        if (mounted) recipient.clear();
        grants.clear();
        admin = false;
        await sync();
      }, primary: true),
  ];
  void profile(Json? child) {
    show(child == null ? _View.add : _View.edit);
    nickname.text = child?['name'] ?? '';
    phase = child?['phase'];
    birth.text = child?['birth'] ?? '';
    editingRevision = child?['revision'];
    sharedRoutines
      ..clear()
      ..addAll(List<String>.from(child?['routines'] ?? []));
  }

  Future<void> mutate(String route, Json fields) async {
    await client.enqueue(route, fields);
    show(_View.profiles);
    await sync();
  }

  List<Widget> profileForm(Json f) => [
    heading(view == _View.add ? FamilyPt.newChild : FamilyPt.edit, 24),
    const Text(FamilyPt.authorized),
    input(nickname, FamilyPt.nickname),
    input(birth, FamilyPt.birth),
    gap,
    label(LocalPt.phase),
    for (final band in [...ageBands, outside])
      control(
        LocalPt.band(band),
        () => setState(() => phase = band),
        selected: phase == band,
      ),
    if (editingRevision != null) ...[
      gap,
      label(FamilyPt.sharedRoutine),
      const Text(FamilyPt.routineHint),
      for (final r in {
        ...entries.where((e) => e.phaseKey == phase).map((e) => e.routine),
        ...sharedRoutines,
      })
        check(
          r,
          sharedRoutines.contains(r),
          (v) => v ? sharedRoutines.add(r) : sharedRoutines.remove(r),
        ),
    ],
    button(FamilyPt.save, () async {
      if (phase == null ||
          nickname.text.trim().isEmpty ||
          nickname.text.length > 48) {
        message = FamilyPt.invalid;
        return;
      }
      try {
        if (birth.text.trim().isNotEmpty) {
          BirthMonth.parse(birth.text, widget.feed.now());
        }
      } on FormatException {
        message = FamilyPt.invalid;
        return;
      }
      final fields = {
        'name': nickname.text.trim(),
        'phase': phase,
        if (birth.text.trim().isNotEmpty) 'birth': birth.text.trim(),
      };
      if (editingRevision == null) {
        await client.transfer('', {...fields, 'events': []}, family: f['id']);
        show(_View.profiles);
      } else {
        await mutate('profile', {
          ...fields,
          'routines': sharedRoutines.toList(),
          'revision': editingRevision,
        });
      }
    }, primary: true),
    if (view == _View.add && widget.book.ready)
      button(FamilyPt.copy, () async {
        final copy = preview(widget.book, widget.feed.now());
        if (!await confirmAction(
          context,
          '${FamilyPt.preview(copy["name"], copy["phase"], widget.book.events.length)}\n${FamilyPt.separate}',
          FamilyPt.copy,
        )) {
          return;
        }
        await client.transfer('', copy, family: f['id']);
        show(_View.profiles);
      }),
  ];
  bool currentRecord(Json family, Json child, Json e, {bool rating = false}) =>
      mounted &&
      active &&
      view == _View.profiles &&
      identical(client.snapshot, family) &&
      client.selected == child['id'] &&
      family.list('children').contains(child) &&
      child.list('events').contains(e) &&
      (e['mine'] == true || !rating && family['admin'] == true);

  Future<void> correct(Json family, Json child, Json e, bool remove) async {
    if (!currentRecord(family, child, e)) return;
    final history = SharedHistory(child);
    final event = history.events.singleWhere((p) => p.intent == e['intent']);
    final now = widget.feed.now();
    final date = remove
        ? null
        : await pickPracticeDate(context, now, original: event.day);
    if (!mounted ||
        !remove && date == null ||
        !currentRecord(family, child, e)) {
      return;
    }
    final after = ProgressSummary([
      for (final p in history.events)
        if (p != event) p else if (date != null) p.onDay(date, now),
    ], history.plan);
    if (!await confirmCorrection(context, history.progress, after, date)) {
      return;
    }
    if (!currentRecord(family, child, e)) return;
    await mutate('change', {
      'intent': e['intent'],
      'revision': e['revision'],
      'action': remove ? 'delete' : 'date',
      if (date != null) 'day': calendarDay(date),
    });
  }

  DiaryReading diary = DiaryReading();
  (Object?, Object?, bool)? diaryProfile;
  Widget familyDiary(Json f, Json child) {
    final paid = client.entitled;
    final profile = (f['id'], child['id'], paid);
    if (diaryProfile != profile) {
      diaryProfile = profile;
      diary = DiaryReading();
    }
    final available = {
      for (final item in entries)
        if (item.available) item.id: item,
    };
    // Use only access metadata for the existing subscription message.
    final locked = paid
        ? <int>{}
        : {
            for (final item in widget.feed.authorized(additional: true))
              if (item.access == Access.subscription) item.id,
          };
    return FamilyHistory(
      key: ValueKey(profile),
      reading: diary,
      child: child,
      extra: paid,
      now: widget.feed.now(),
      explore: busy ? null : () => run(() async => show(_View.choose)),
      row: (e, event, first) {
        final item = available[event.activity];
        final a = e['assessment'] == null
            ? null
            : Assessment.decode(e['assessment']);
        return DiaryEntry(
          event: event,
          first: first,
          item: item,
          reading: diary,
          assessment: a,
          busy: busy,
          author: e['author'] ?? FamilyPt.former,
          readLabel: item?.access == Access.subscription
              ? BillingPt.item(LocalPt.reviewActivity)
              : null,
          read: item == null
              ? null
              : () => run(() async {
                  if (identical(client.snapshot, f) &&
                      client.selected == child['id']) {
                    await guide(item, child);
                  }
                }),
          locked: locked.contains(event.activity)
              ? () => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [label(BillingPt.locked), ...fallback(child)],
                )
              : null,
          assess: e['mine'] != true
              ? null
              : () => run(() async {
                  if (!currentRecord(f, child, e, rating: true)) return;
                  final rating = await editAssessment(context, a);
                  if (rating != null &&
                      currentRecord(f, child, e, rating: true)) {
                    await mutate('change', {
                      'intent': e['intent'],
                      'revision': e['revision'],
                      'action': 'assess',
                      if (!rating.empty) 'assessment': rating.toJson(),
                    });
                  }
                }),
          correct: e['mine'] == true || f['admin'] == true
              ? (remove) => run(() => correct(f, child, e, remove))
              : null,
        );
      },
    );
  }

  List<Entry> get entries =>
      widget.feed.authorized(additional: client.entitled);
  List<Widget> fallback(Json child) {
    final free = widget.feed.entries
        .where((e) => e.available && e.phaseKey == child['phase'])
        .firstOrNull;
    return [
      if (free != null)
        button(BillingPt.availableFree, () => guide(free, child)),
    ];
  }

  Future<void> planPage({bool payments = false}) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PlanPage(client, payments: payments),
      ),
    );
    if (!mounted) return;
    if (!client.signedIn) {
      directory = null;
      show(_View.list);
    }
    await sync();
  }

  String title(Entry e) =>
      e.access == Access.subscription ? BillingPt.item(e.name) : e.name;
  Future<void> guide(Entry item, Json child) async {
    final family = client.currentId;
    if (!await client.allow(item) ||
        !entries.any((e) => e.id == item.id && e.version == item.version)) {
      message = BillingPt.locked;
      return;
    }
    if (!mounted ||
        !active ||
        family != client.currentId ||
        client.selected != child['id'] ||
        client.snapshot?.list('children').any((c) => c['id'] == child['id']) !=
            true) {
      return;
    }
    if (view == _View.journey) {
      final snapshot = client.snapshot;
      if (client.selected != child['id'] || snapshot == null) return;
      journeyOrigin = (snapshot['id'] as String, child['id'] as String);
    }
    show(_View.guide);
    entry = item;
    participants.add(child['id']);
  }

  Future<void> rememberToday() async {
    final f = client.snapshot;
    if (!mounted || !active || view != _View.profiles || f == null) return;
    final child = f
        .list('children')
        .where((c) => c['id'] == client.selected)
        .firstOrNull;
    if (child == null) return;
    final now = widget.feed.now();
    var daily = client.arrival(child, now);
    if (daily.prompt == ReturnPrompt.none) {
      daily = daily.show(
        familySuggestion(f, child, entries, now, daily).entry?.id,
      );
    }
    await client.remember(child, daily);
    await client.flushVisits();
  }

  Future<void> dated(
    Entry item,
    List<String> ids,
    DateTime date, {
    bool variant = false,
  }) async {
    if (!mounted ||
        !await confirmAction(
          context,
          LocalPt.recordOn(item.name, date),
          LocalPt.accept,
        )) {
      return;
    }
    if (!await client.allow(item)) {
      message = BillingPt.locked;
      return;
    }
    await confirmShared(item, ids, day: date, variant: variant);
  }

  Future<void> confirmShared(
    Entry item,
    List<String> ids, {
    DateTime? day,
    required bool variant,
  }) async {
    if (registering) return;
    setState(() => registering = true);
    try {
      final intent = await client.record(
        item,
        ids,
        day: day,
        variation: variant,
      );
      show(_View.profiles);
      await sync();
      final child = client.snapshot
          ?.list('children')
          .where((c) => c['id'] == client.selected)
          .firstOrNull;
      if (active &&
          child != null &&
          SharedHistory(child).receipt(intent) != null) {
        show(_View.garden);
        confirmedIntent = intent;
      }
    } finally {
      if (mounted) setState(() => registering = false);
    }
  }

  List<Widget> today(Json f, Json child) {
    final now = widget.feed.now();
    final daily = client.arrival(child, now);
    Future<void> reply(ReturnAnswer answer) =>
        client.remember(child, daily.respond(answer));
    final rows = entries
        .where((e) => e.available && e.phaseKey == child['phase'])
        .toList();
    final prior = rows.where((e) => e.id == daily.previous).firstOrNull;
    final ids = <String>[child['id']];
    if (daily.prompt == ReturnPrompt.yesterday) {
      return [
        if (prior != null) ...[
          heading(LocalPt.yesterdayQuestion(prior.name), 24),
          button(
            LocalPt.didIt,
            () =>
                dated(prior, ids, daily.day.subtract(const Duration(days: 1))),
            primary: true,
          ),
          button(LocalPt.didNot, () => reply(ReturnAnswer.declined)),
        ] else
          live(LocalPt.gap),
        button(LocalPt.skip, () => reply(ReturnAnswer.skipped)),
      ];
    }
    if (daily.prompt == ReturnPrompt.planning) {
      return [
        heading(LocalPt.planning, 24),
        button(
          LocalPt.proceed,
          () => reply(ReturnAnswer.continued),
          primary: true,
        ),
        if (prior != null)
          button(LocalPt.review, () async {
            await reply(ReturnAnswer.reviewed);
            await guide(prior, child);
          }),
        button(LocalPt.replan, () async {
          await reply(ReturnAnswer.replanned);
          show(_View.personal);
        }),
      ];
    }
    final pick = familySuggestion(f, child, entries, now, daily);
    final item = pick.entry;
    return [
      gap,
      heading('${LocalPt.today} · ${child["name"]}', 24),
      if (item != null) ...[
        gap,
        Text(LocalPt.reasonNow(pick.reason!)),
        gap,
        heading(title(item), 28),
        label(LocalPt.facts(item)),
        gap,
        careNote(item.care),
        gap,
        button(LocalPt.read, () => guide(item, child), primary: true),
      ] else
        Text(LocalPt.missing(pick.gap)),
      TodayControls(
        key: ValueKey(child['id']),
        choice: pick,
        rows: rows,
        access: daily,
        homeWithoutMaterials: f['noMaterials'] == true,
        change: (next) => run(() => client.remember(child, next)),
        direct: () => run(() => dated(item!, ids, now)),
        pause: () => run(
          () => mutate('options', {
            'revision': child['optionsRevision'],
            'value': Preferences.shared(child).pause(item!.id, true).personal,
          }),
        ),
      ),
    ];
  }

  Widget garden(Json f, Json child) {
    final history = SharedHistory(child);
    final now = widget.feed.now();
    final receipt = history.receipt(confirmedIntent);
    return GardenView(
      events: history.events,
      plan: history.plan,
      now: now,
      saved: receipt != null,
      receipt: receipt == null
          ? null
          : ActivityReceipt(
              key: ValueKey(receipt.event.intent),
              event: receipt.event,
              events: history.events,
              entries: entries,
            ),
      offer: false,
      earned: receipt?.earned ?? const {},
      confirmation: receipt == null
          ? null
          : FamilyPt.confirmed(
              receipt.event.title ?? receipt.event.journey,
              LocalPt.date(receipt.event.day),
              receipt.seeds,
            ),
      growing: receipt?.event.journey,
      confirmedIntent: receipt?.event.intent,
      dismiss: () => setState(() => confirmedIntent = null),
      changeGoal: !f['admin']
          ? null
          : (days) => run(
              () => mutate('target', {
                'revision': child['revision'],
                'week': calendarDay(monday(now)),
                'days': days,
              }),
            ),
    );
  }

  bool available() =>
      client.snapshot != null &&
      entries.any(
        (e) => e.id == entry?.id && e.version == entry?.version && e.available,
      );
  List<Widget> shared(Json f) {
    final children = f.list('children').cast<Json>();
    final child = children.where((c) => c['id'] == client.selected).firstOrNull;
    final phase = child?['phase'];
    final group =
        entry?.phaseKey ??
        browsing ??
        (phase == outside ? ageBands.first : phase);
    final rows = entries.where((e) => e.available && e.phaseKey == group);
    final alternatives = rows.where(
      (e) => entry?.equivalents.contains(e.id) == true,
    );
    Widget option(
      IconData icon,
      String title,
      Future<void> Function() action,
    ) => guideAction(icon, title, busy ? null : () => run(action));
    final useVariation =
        variation && alternatives.isNotEmpty && entry?.variation != null;
    final events = child == null ? null : SharedHistory(child).events;
    return [
      if (view != _View.guide) heading(f['name']),
      if (client.queue.isNotEmpty) ...[
        live(FamilyPt.pending(client.queue.length)),
        if (reason != null) ...[
          live(switch (reason) {
            'duplicate' => FamilyPt.duplicate,
            'catalog' => LocalPt.unavailable,
            'forbidden' => FamilyPt.accessChanged,
            _ => FamilyPt.conflict,
          }),
          if (client.queue.first['event'] case final Json event)
            label(
              FamilyPt.pendingEvent(
                entries
                        .where((e) => e.id == event['activity'])
                        .firstOrNull
                        ?.name ??
                    LocalPt.unavailable,
                LocalPt.date(DateTime.parse(event['day'])),
              ),
            ),
          if (reason == 'duplicate')
            button(FamilyPt.keep, () async {
              await client.resolve(separate: true);
              await sync();
            }),
          if (reason == 'conflict') label(FamilyPt.revision),
          button(
            client.queue.first.containsKey('route')
                ? FamilyPt.discard
                : FamilyPt.drop,
            () async {
              await client.resolve(separate: false);
              await sync();
            },
          ),
        ],
      ],
      if (view == _View.review && child != null)
        ReviewForm(
          key: ValueKey((f['revision'], child['id'])),
          family: f,
          child: child,
          local: widget.book,
          now: widget.feed.now,
          submit: (route, data) => run(() => mutate(route, data)),
          back: () => setState(() => show(_View.profiles)),
        )
      else if (view == _View.personal && child != null)
        PrivateForm(
          key: ValueKey(child['id']),
          child: child,
          entries: entries,
          allowed: f['personalized'],
          now: widget.feed.now,
          save: (revision, options) => run(
            () => mutate('options', {
              'revision': revision,
              'value': options.personal,
            }),
          ),
        )
      else if (view == _View.garden && child != null) ...[
        label(child['name']),
        garden(f, child),
      ] else if ((view == _View.add || view == _View.edit) && f['admin'])
        ...profileForm(f)
      else if (view == _View.members && f['admin'])
        ...members(f)
      else if (view == _View.profiles) ...[
        label(FamilyPt.profiles),
        for (final c in children)
          control(
            c['name'],
            busy ? null : () => run(() => client.select(c['id'])),
            selected: c == child,
          ),
        if (child != null) ...[
          ...today(f, child),
          button(LocalPt.journey, () async => show(_View.journey)),
          button(FamilyPt.practice, () async => show(_View.choose)),
        ],
        if (child != null)
          button(LocalPt.garden, () async => show(_View.garden)),
        if (child != null)
          button(LocalPt.personal, () async => show(_View.personal)),
        button(BillingPt.title, planPage),
        if (child != null &&
            (widget.book.events.isNotEmpty ||
                f.list('requests').any((p) => p['child'] == child['id'])))
          button(FamilyPt.combine, () async => show(_View.review)),
        if (f['admin']) ...[
          if (child != null) button(FamilyPt.edit, () async => profile(child)),
          if (!client.transferring)
            button(FamilyPt.newChild, () async => profile(null)),
          button(FamilyPt.manage, () async => show(_View.members)),
          if (child != null) ...[
            gap,
            control(
              FamilyPt.materials,
              busy
                  ? null
                  : () => run(
                      () => mutate('materials', {
                        'revision': f['materialsRevision'] ?? 0,
                        'noMaterials': f['noMaterials'] != true,
                      }),
                    ),
              selected: f['noMaterials'] == true,
            ),
            const Text(FamilyPt.materialsHint),
          ],
        ],
        if (child != null) ...[
          gap,
          label(FamilyPt.history),
          familyDiary(f, child),
        ],
      ] else if (child != null) ...[
        if (view != _View.guide)
          label(
            view == _View.journey
                ? '${child['name']} · ${LocalPt.band(phase)}'
                : child['name'],
          ),
        if (view == _View.journey) ...[
          JourneyView(
            key: ValueKey((f['id'], child['id'])),
            phase: phase,
            rows: entries,
            events: events!,
            reading: readingFor(f['id'], child['id']),
            title: title,
            open: (e) => run(() => guide(e, child)),
          ),
          if (!client.entitled) button(BillingPt.paid, planPage),
        ],
        if (view != _View.journey && view != _View.guide && group != phase) ...[
          label(LocalPt.band(group)),
          const Text(LocalPt.visit),
        ],
        if (view == _View.choose) ...[
          Wrap(
            children: [
              for (final band in ageBands)
                control(
                  LocalPt.band(band),
                  () => setState(() => browsing = band),
                  selected: group == band,
                ),
            ],
          ),
          if (rows.isEmpty) const Text(FamilyPt.none),
          for (final item in rows) ...[
            button(title(item), () => guide(item, child)),
            Text(LocalPt.facts(item)),
            gap,
          ],
          if (!client.entitled) button(BillingPt.paid, planPage),
        ] else if (view == _View.guide && available()) ...[
          ActivityGuide(
            session: guideSession,
            profile: "${child['name']} · ${LocalPt.band(child['phase'])}",
            visit: group != phase ? LocalPt.band(group) : null,
            back: closeGuide,
            key: ValueKey(entry!.id),
            item: entry!,
            device: device,
            initial: Preferences.shared(child).support ?? Support.direct,
            available: available,
            variation: useVariation,
            toggle: () => setState(() => variation = !variation),
            hasEquivalent: alternatives.isNotEmpty,
            now: widget.feed.now,
            participants: [
              PracticeParticipants(
                child: child,
                children: children,
                selected: participants,
                toggle: busy
                    ? null
                    : (id, value) => setState(() {
                        if (value) {
                          participants.add(id);
                        } else {
                          participants.remove(id);
                        }
                      }),
              ),
            ],
            confirm: busy
                ? null
                : (date) => run(() async {
                    final item = entry;
                    if (item == null || !available()) return;
                    if (date.choice == Registration.calendar &&
                        !await client.allow(item)) {
                      message = BillingPt.locked;
                      return;
                    }
                    // A caregiver may return to the instructions during the access check.
                    if (!mounted ||
                        guideSession.stageFor(item) != GuideStage.recording) {
                      return;
                    }
                    if (!available() ||
                        item != entry ||
                        client.currentId != f['id'] ||
                        client.selected != child['id'] ||
                        !participants.contains(child['id']) ||
                        participants.any(
                          (id) => !client.snapshot!
                              .list('children')
                              .any(
                                (c) =>
                                    c['id'] == id &&
                                    c['phase'] == child['phase'],
                              ),
                        )) {
                      message = FamilyPt.accessChanged;
                      return;
                    }
                    if (date.day.isAfter(civilDay(widget.feed.now()))) return;
                    await confirmShared(
                      item,
                      participants.toList(),
                      day: date.day,
                      variant: useVariation,
                    );
                  }),
            report: option(Icons.flag_outlined, LocalPt.report, () async {
              final item = entry!;
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HelpPage(
                    inbox: HelpInbox(
                      AccountHelpStorage(client),
                      client.service,
                    ),
                    item: item,
                  ),
                ),
              );
              if (mounted) await sync();
            }),
            actions: [
              for (final alternative in alternatives)
                option(
                  Icons.compare_arrows_rounded,
                  LocalPt.equivalent(alternative),
                  () => guide(alternative, child),
                ),
            ],
          ),
        ] else if (view == _View.guide) ...[
          if (fromJourney) control(LocalPt.journey, closeGuide),
          label(
            entry?.access == Access.subscription && !client.entitled
                ? BillingPt.locked
                : LocalPt.unavailable,
          ),
          ...fallback(child),
        ],
      ],
      if (view != _View.profiles && (view != _View.guide || !available()))
        button(FamilyPt.returnToProfile, () async => show(_View.profiles)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = client.snapshot;
    final returnToDiary =
        view == _View.guide &&
        diary.returnTo != null &&
        f != null &&
        diaryProfile == (f['id'], client.selected, client.entitled);
    return PopScope(
      canPop: !fromJourney && !returnToDiary,
      onPopInvokedWithResult: (popped, _) {
        if (!popped &&
            (fromJourney || returnToDiary) &&
            !busy &&
            !registering) {
          closeGuide();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey((view, client.signedIn, entry?.id)),
            padding: view == _View.guide && available()
                ? EdgeInsets.zero
                : const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (view != _View.guide || !available()) ...[
                  label(LocalPt.notice),
                  gap,
                  heading(FamilyPt.title),
                  gap,
                ],
                if (registering)
                  live(Pt.registering)
                else if (active) ...[
                  if (message != null) live(message!),
                  if (!client.loaded)
                    button(LocalPt.retry, sync)
                  else if (!client.signedIn)
                    ...login()
                  else ...[
                    if (view == _View.list ||
                        message != null ||
                        client.queue.isNotEmpty)
                      button(FamilyPt.refresh, sync),
                    if (view == _View.list)
                      button(BillingPt.manage, () => planPage(payments: true)),
                    if (view == _View.list &&
                        f != null &&
                        f
                            .list('children')
                            .any((c) => c.list('events').isNotEmpty))
                      button(LocalPt.grouped, () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ReminderPage(device: device, client: client),
                          ),
                        );
                        if (mounted) await sync();
                      }),
                    if (view == _View.list) button(PrivacyPt.title, privacy),
                    if (view == _View.list)
                      ...list()
                    else ...[
                      if (view != _View.guide || !available())
                        button(FamilyPt.switchFamily, () async {
                          show(_View.list);
                          directory = null;
                          await sync();
                        }),
                      if (view == _View.notices)
                        ...inbox()
                      else if (f == null)
                        live(FamilyPt.locked)
                      else
                        ...shared(f),
                    ],
                  ],
                  gap,
                  if (view != _View.guide || !available())
                    control(FamilyPt.back, () => Navigator.pop(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PracticeParticipants extends StatelessWidget {
  const PracticeParticipants({
    super.key,
    required this.child,
    required this.children,
    required this.selected,
    required this.toggle,
  });
  final Json child;
  final Iterable<Json> children;
  final Set<String> selected;
  final void Function(String, bool)? toggle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      gap,
      heading(FamilyPt.people, 21),
      gap,
      label(child['name']),
      for (final c in children)
        if (c['id'] != child['id'] && c['phase'] == child['phase'])
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(c['name']),
            value: selected.contains(c['id']),
            onChanged: toggle == null
                ? null
                : (v) => toggle!(c['id'], v == true),
          ),
    ],
  );
}
