import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'activity_guide.dart';
import 'catalog.dart';
import 'device.dart';
import 'distribution.dart';
import 'family.dart';
import 'family_pt.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'test_service.dart';

enum _View { list, profiles, members, choose, guide }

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
  String? message, reason;
  Json? directory;
  _View view = _View.list;
  Entry? entry;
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
      if (client.snapshot == null && view != _View.list ||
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
    setState(() => active = state == AppLifecycleState.resumed);
    if (active && !busy) {
      run(sync, silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer.cancel();
    for (final c in [email, pin, name, familyName, recipient]) {
      c.dispose();
    }
    super.dispose();
  }

  void show(_View target) {
    view = target;
    entry = null;
    participants.clear();
    grants.clear();
    admin = false;
    variation = false;
  }

  Future<void> sync() async {
    if (!client.loaded) await client.load();
    if (!client.signedIn) return;
    if (view == _View.list) {
      directory = await client.call('list', {});
    }
    if (client.currentId != null) {
      await client.sync();
    }
    reason = null;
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
      if (silent && message == FamilyPt.offline) {
        message = null;
      }
    } on ServiceFailure catch (e) {
      if (e.status == 409) {
        reason = e.reason;
      }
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
      TextField(
        controller: c,
        obscureText: secret,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(labelText: text),
      );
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

  List<Widget> list() {
    final book = widget.book;
    return [
      for (final row in directory?.list('families') ?? [])
        button(row['name'], () => open(row['id']), primary: true),
      if (client.snapshot != null && directory == null)
        button(client.snapshot!['name'], () async => show(_View.profiles)),
      for (final row in directory?.list('invitations') ?? []) ...[
        label(FamilyPt.invitation(row['name'], row['admin'], row['count'])),
        button(FamilyPt.accept, () => reply(row, true)),
        button(FamilyPt.decline, () => reply(row, false)),
      ],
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

  List<Widget> members(Json family) => [
    heading(FamilyPt.manage, 24),
    for (final m in family.list('members')) ...[
      label(m['mine'] ? FamilyPt.me : m['name']),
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
    for (final i in family.list('invites')) ...[
      Text(i['email']),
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
  bool available() =>
      client.snapshot != null &&
      widget.feed.entries.any(
        (e) => e.id == entry?.id && e.version == entry?.version && e.available,
      );
  List<Widget> shared(Json f) {
    final children = f.list('children').cast<Json>();
    final child = children.where((c) => c['id'] == client.selected).firstOrNull;
    final rows = widget.feed.entries.where(
      (e) => e.available && e.phaseKey == child?['phase'],
    );
    return [
      heading(f['name']),
      if (client.queue.isNotEmpty) ...[
        live(FamilyPt.pending(client.queue.length)),
        if (reason != null) ...[
          if (reason == 'duplicate')
            button(FamilyPt.keep, () async {
              await client.resolve(separate: true);
              await sync();
            }),
          button(FamilyPt.drop, () async {
            await client.resolve(separate: false);
            await sync();
          }),
        ],
      ],
      if (view == _View.members && f['admin'])
        ...members(f)
      else if (view == _View.profiles) ...[
        label(FamilyPt.profiles),
        for (final c in children)
          control(
            c['name'],
            busy ? null : () => run(() => client.select(c['id'])),
            selected: c == child,
          ),
        if (child != null)
          button(
            FamilyPt.practice,
            () async => show(_View.choose),
            primary: true,
          ),
        if (f['admin'])
          button(FamilyPt.manage, () async => show(_View.members)),
        if (child != null) ...[
          gap,
          heading(FamilyPt.history, 24),
          for (final e in child.list('events').reversed) ...[
            gap,
            Text(
              FamilyPt.event(
                e['title'],
                e['day'],
                e['author'] ?? FamilyPt.former,
              ),
            ),
            line(),
          ],
        ],
      ] else if (child != null) ...[
        label(child['name']),
        if (view == _View.choose) ...[
          if (rows.isEmpty) const Text(FamilyPt.none),
          for (final item in rows)
            button(item.name, () async {
              show(_View.guide);
              entry = item;
              participants.add(child['id']);
            }),
        ] else if (available()) ...[
          ActivityGuide(
            key: ValueKey(entry!.id),
            item: entry!,
            device: device,
            initial: Support.direct,
            available: available,
            variation: variation,
            toggle: () => setState(() => variation = !variation),
            hasEquivalent: false,
          ),
          gap,
          label(FamilyPt.people),
          for (final c in children)
            if (c == child)
              label(c['name'])
            else if (c['phase'] == child['phase'])
              check(
                c['name'],
                participants.contains(c['id']),
                (v) => v
                    ? participants.add(c['id'])
                    : participants.remove(c['id']),
              ),
          button(FamilyPt.done, () async {
            if (!available()) return;
            await client.record(
              entry!,
              participants.toList(),
              variation: variation,
            );
            show(_View.profiles);
            await sync();
          }, primary: true),
        ] else
          const Text(FamilyPt.none),
      ],
      if (view != _View.profiles)
        button(FamilyPt.returnToProfile, () async => show(_View.profiles)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = client.snapshot;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          key: ValueKey((view, client.signedIn)),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label(LocalPt.notice),
              gap,
              heading(FamilyPt.title),
              gap,
              if (active) ...[
                if (message != null) live(message!),
                if (!client.loaded)
                  button(LocalPt.retry, sync)
                else if (!client.signedIn)
                  ...login()
                else ...[
                  button(FamilyPt.refresh, sync),
                  if (view == _View.list)
                    ...list()
                  else ...[
                    button(FamilyPt.switchFamily, () async {
                      show(_View.list);
                      directory = null;
                      await sync();
                    }),
                    if (f == null) live(FamilyPt.locked) else ...shared(f),
                  ],
                ],
                gap,
                control(FamilyPt.back, () => Navigator.pop(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
