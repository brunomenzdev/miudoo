import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'access_form.dart';
import 'catalog.dart';
import 'device.dart';
import 'device_lock.dart';
import 'family.dart';
import 'family_pt.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'privacy_pt.dart';
import 'test_service.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage(this.book, {this.client, super.key});
  final LocalBook book;
  final FamilyClient? client;
  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> with WidgetsBindingObserver {
  final current = TextEditingController(),
      next = TextEditingController(),
      nextCode = TextEditingController(),
      exportCode = TextEditingController();
  FamilyClient get client => widget.client!;
  Json? account, permit;
  List<Json> sessions = [];
  bool busy = false, visible = true, include = false, exportRequested = false;
  String? status;
  final scroll = ScrollController();
  final personalizationFocus = FocusNode(),
      reportFocus = FocusNode(),
      requestFocus = FocusNode();
  Timer? expiry;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.client != null) {
      run(load);
      expiry = Timer.periodic(const Duration(seconds: 1), (_) {
        if (visible && client.currentId != null && client.snapshot == null) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    expiry?.cancel();
    current.dispose();
    next.dispose();
    nextCode.dispose();
    exportCode.dispose();
    personalizationFocus.dispose();
    reportFocus.dispose();
    requestFocus.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => visible = state == AppLifecycleState.resumed);
    if (visible && !busy && widget.client != null) run(load);
  }

  Future<void> load() async {
    account = await client.call('privacy', {});
    sessions = (await client.call('sessions', {})).list('sessions');
  }

  Future<void> run(Future<void> Function() action, {FocusNode? restore}) async {
    if (busy) return;
    setState(() {
      busy = true;
      status = null;
    });
    try {
      await action();
    } on ServiceFailure catch (e) {
      if (e.status == 401) {
        account = null;
        sessions = [];
        permit = null;
      }
      status = switch (e.status) {
        400 || 409 || 429 => FamilyPt.invalid,
        403 => FamilyPt.denied,
        401 => FamilyPt.expired,
        _ => FamilyPt.offline,
      };
    } catch (_) {
      status = PrivacyPt.failed;
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (restore != null &&
            (status == PrivacyPt.saved ||
                status == PrivacyPt.authorized ||
                status == FamilyPt.sent)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !visible || restore.context == null) return;
            restore.requestFocus();
            Scrollable.ensureVisible(restore.context!, alignment: 0.45);
          });
        } else if (status != null && scroll.hasClients) {
          scroll.jumpTo(0);
        }
      }
    }
  }

  Widget button(String text, Future<void> Function() action) =>
      control(text, busy ? null : () => run(action));
  Widget field(
    String text,
    TextEditingController input, {
    bool secret = true,
  }) => notebookInput(text, controller: input, enabled: !busy, secret: secret);
  Future<void> permission(String purpose, bool enabled) async {
    final result = await client.call('permission', {
      'purpose': purpose,
      'version': 1,
      'enabled': enabled,
    });
    account!['evidence'] = result['evidence'];
    status = PrivacyPt.saved;
  }

  Future<void> request({bool both = false}) async {
    if (both) {
      await client.call('code', {'email': next.text.trim()});
    }
    await client.call('code', {'email': account!['email']});
    exportRequested = !both;
    status = FamilyPt.sent;
  }

  String take(TextEditingController controller) {
    final value = controller.text.trim();
    controller.clear();
    return value;
  }

  Future<void> updateContact() async {
    await client.call('contact', {
      'email': next.text.trim(),
      'code': take(current),
      'newCode': take(nextCode),
    });
    permit = null;
    if (mounted) next.clear();
    await load();
    status = PrivacyPt.saved;
  }

  Future<void> prepare() async {
    final family = client.snapshot;
    if (include && family?['admin'] != true) {
      status = FamilyPt.locked;
      return;
    }
    permit = await client.call('export', {
      'code': take(exportCode),
      if (include) 'family': family!['id'],
    });
    status = PrivacyPt.authorized;
  }

  String localFile(bool structured) {
    final b = widget.book;
    final data = preview(b, DateTime.now());
    if (structured) {
      return const JsonEncoder.withIndent('  ').convert({
        ...data,
        'preferences': b.preferences.toJson(),
        'history': b.events,
      });
    }
    return PrivacyPt.localText(
      b.name,
      LocalPt.band(b.phaseAt(DateTime.now())),
      LocalPt.totals(b.summary),
      b.events
          .map((e) => '${LocalPt.date(e.day)} · ${e.title ?? e.journey}')
          .join('\n'),
    );
  }

  Future<void> save(bool structured) async {
    if (await Device.channel.invokeMethod<bool>('selectReport', structured) !=
        true) {
      return;
    }
    final String contents;
    if (widget.client == null) {
      contents = localFile(structured);
    } else {
      final result = await client.call('download', {'id': permit!['id']});
      contents = result[structured ? 'structured' : 'report'];
    }
    if (contents.isEmpty ||
        await Device.channel.invokeMethod<bool>('writeReport', contents) !=
            true) {
      throw StateError('Empty report');
    }
    status = PrivacyPt.exported;
  }

  Future<void> close(String id) async {
    if (!await confirmAction(
      context,
      PrivacyPt.closeHint,
      id == 'all' ? PrivacyPt.all : PrivacyPt.close,
    )) {
      return;
    }
    if (id == 'all') {
      await client.closeAll();
      if (mounted) Navigator.pop(context);
    } else {
      await client.call('logout', {'id': id});
      await load();
    }
  }

  List<Widget> connected(Json user) {
    final evidence = user.list('evidence');
    Json? last(String purpose) =>
        evidence.where((e) => e['purpose'] == purpose).lastOrNull;
    String date(String text) => LocalPt.date(DateTime.parse(text).toLocal());
    final enabled = last('personalization')?['enabled'] == true;
    final family = client.snapshot;
    return [
      heading(PrivacyPt.account, 24),
      Text(user['email']),
      Text(PrivacyPt.declared(date(user['declared']))),
      gap,
      const Text(PrivacyPt.terms),
      for (final entry in {
        'terms': PrivacyPt.accept,
        'notice': PrivacyPt.read,
      }.entries)
        if (last(entry.key) case final row?)
          label(PrivacyPt.evidence(entry.value, date(row['at'])))
        else
          button(entry.value, () => permission(entry.key, true)),
      control(
        enabled ? PrivacyPt.withdraw : PrivacyPt.optional,
        busy
            ? null
            : () => run(
                () => permission('personalization', !enabled),
                restore: personalizationFocus,
              ),
        focusNode: personalizationFocus,
      ),
      gap,
      heading(PrivacyPt.devices, 24),
      for (final s in sessions) ...[
        gap,
        Text(
          '${s["current"] ? PrivacyPt.current : PrivacyPt.remote} · ${DateTime.parse(s["issued"]).toLocal().toString().split(".").first}',
        ),
        if (!s['current']) button(PrivacyPt.close, () => close(s['id'])),
      ],
      if (client.pending.isEmpty && !client.transferring)
        button(PrivacyPt.all, () => close('all'))
      else
        label(FamilyPt.waiting),
      gap,
      heading(PrivacyPt.contact, 24),
      const Text(FamilyPt.synthetic),
      field(PrivacyPt.next, next, secret: false),
      button(PrivacyPt.requestBoth, () => request(both: true)),
      field(PrivacyPt.nextPin, nextCode),
      field(PrivacyPt.oldPin, current),
      button(PrivacyPt.change, updateContact),
      gap,
      heading(PrivacyPt.export, 24),
      if (family?['admin'] == true)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${PrivacyPt.family} · ${family!["name"]}'),
          value: include,
          onChanged: busy
              ? null
              : (v) => setState(() {
                  include = v == true;
                  permit = null;
                }),
        ),
      control(
        PrivacyPt.request,
        busy ? null : () => run(request, restore: requestFocus),
        focusNode: requestFocus,
      ),
      if (status == FamilyPt.sent && exportRequested) live(FamilyPt.sent),
      field(FamilyPt.pin, exportCode),
      control(
        PrivacyPt.prepare,
        busy ? null : () => run(prepare, restore: reportFocus),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(PrivacyPt.title),
            gap,
            if (visible) ...[
              if (status != null &&
                  status != PrivacyPt.authorized &&
                  !(exportRequested && status == FamilyPt.sent))
                live(status!)
              else
                const SizedBox.shrink(),
              const LockSettings(),
              const Text(PrivacyPt.purpose),
              gap,
              const Text(PrivacyPt.visibility),
              gap,
              const Text(PrivacyPt.retention),
              space,
              if (widget.client != null) ...[
                if (account == null)
                  button(LocalPt.retry, load)
                else
                  ...connected(account!),
              ] else if (widget.book.ready)
                heading(PrivacyPt.local, 24),
              if (widget.client == null && widget.book.ready ||
                  permit != null) ...[
                gap,
                Text(
                  widget.client == null ? PrivacyPt.localHint : PrivacyPt.hint,
                ),
                if (status == PrivacyPt.authorized) live(PrivacyPt.authorized),
                control(
                  PrivacyPt.report,
                  busy ? null : () => run(() => save(false)),
                  focusNode: reportFocus,
                ),
                button(PrivacyPt.json, () => save(true)),
              ],
              if (widget.client != null && account != null) ...[
                space,
                AccessForm(client, account!['email'], () {
                  if (!client.signedIn || client.currentId == null) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      permit = null;
                    });
                  }
                }),
              ],
              control(
                widget.client == null
                    ? FamilyPt.back
                    : PrivacyPt.returnToAccount,
                () => Navigator.pop(context),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
