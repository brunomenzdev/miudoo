import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'family.dart';
import 'family_pt.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_pt.dart';
import 'privacy_pt.dart';
import 'test_service.dart';

class AccessForm extends StatefulWidget {
  const AccessForm(this.client, this.email, this.changed, {super.key});
  final FamilyClient client;
  final String email;
  final VoidCallback changed;
  @override
  State<AccessForm> createState() => _AccessFormState();
}

class _AccessFormState extends State<AccessForm> {
  final pin = TextEditingController();
  final grants = <String>{};
  Json? selected;
  String? note;
  bool busy = false;
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      note = null;
    });
    try {
      await action();
    } on ServiceFailure catch (e) {
      note = switch (e.status) {
        400 || 429 => FamilyPt.invalid,
        409 => e.reason == 'protected' ? PrivacyPt.protected : PrivacyPt.retry,
        401 || 403 => FamilyPt.denied,
        _ => FamilyPt.offline,
      };
      if (e.status == 401 && mounted) widget.changed();
    } catch (_) {
      note = FamilyPt.offline;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget option(
    String action,
    String name, {
    Json? family,
    Json? member,
    String? child,
  }) => control(
    PrivacyPt.target(action, name),
    busy
        ? null
        : () => setState(() {
            pin.clear();
            note = null;
            grants.clear();
            if (member != null) {
              grants.addAll((member['children'] as List).cast<String>());
            }
            selected = {
              'action': action,
              'name': name,
              if (family != null) ...{
                'family': family['id'],
                'revision': family['revision'],
              },
              if (member != null) 'member': member['id'],
              'child': ?child,
            };
          }),
  );
  Future<void> submit() async {
    final payload = {...selected!};
    final String action = payload['action'];
    final String name = payload.remove('name');
    final ok = await confirmAction(
      context,
      '$name\n${PrivacyPt.effects[action]}',
      PrivacyPt.actions[action]!,
    );
    if (!ok || !mounted) return;
    if (action != 'account' &&
        widget.client.snapshot?['revision'] != payload['revision']) {
      note = PrivacyPt.retry;
      return;
    }
    payload['confirmed'] = true;
    payload['code'] = pin.text.trim();
    if (action == 'grants') payload['children'] = grants.toList();
    pin.clear();
    final state = await widget.client.govern(payload);
    selected = null;
    note = switch (state) {
      'waiting' => PrivacyPt.pending,
      'held' => PrivacyPt.held,
      _ => PrivacyPt.saved,
    };
    if (mounted) widget.changed();
  }

  List<Widget> options(Json f) {
    final Json? vote = f['decision'];
    return [
      heading(f['name'], 24),
      if (f['held']) ...[
        label(PrivacyPt.held),
        if (f['review'] == 'safety') label(PrivacyPt.routed),
      ] else ...[
        if (vote != null) ...[
          label(PrivacyPt.pending),
          if (vote['approved']) label(PrivacyPt.approved),
        ],
        if (f['admin']) ...[
          for (final m in f.list('members')) ...[
            if (!m['admin']) ...[
              option('grants', m['name'], family: f, member: m),
              option('promote', m['name'], family: f, member: m),
            ] else if (f.list('members').where((m) => m['admin']).length > 1)
              option(
                'removeAdmin',
                m['mine'] ? FamilyPt.me : m['name'],
                family: f,
                member: m,
              ),
          ],
          for (final child in f.list('children'))
            option('child', child['name'], family: f, child: child['id']),
          option('family', f['name'], family: f),
        ],
        option('leave', f['name'], family: f),
        option('dispute', f['name'], family: f),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.client.snapshot;
    final String? action = selected?['action'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(PrivacyPt.manage, 24),
        gap,
        if (note != null) live(note!),
        if (widget.client.pending.isNotEmpty || widget.client.transferring)
          label(FamilyPt.waiting)
        else if (action == null) ...[
          if (f != null) ...options(f),
          option('account', widget.email),
        ] else if (action != 'account' && f == null)
          label(FamilyPt.locked)
        else ...[
          label(PrivacyPt.target(action, selected!['name'])),
          Text(PrivacyPt.effects[action]!),
          if (action == 'grants')
            for (final c in f!.list('children'))
              CheckboxListTile(
                value: grants.contains(c['id']),
                title: Text(c['name']),
                onChanged: busy
                    ? null
                    : (v) => setState(() {
                        if (v == true) {
                          grants.add(c['id']);
                        } else {
                          grants.remove(c['id']);
                        }
                      }),
              ),
          control(
            PrivacyPt.request,
            busy
                ? null
                : () => run(() async {
                    await widget.client.call('code', {'email': widget.email});
                    note = FamilyPt.sent;
                  }),
          ),
          TextField(
            controller: pin,
            enabled: !busy,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            decoration: const InputDecoration(labelText: FamilyPt.pin),
          ),
          control(
            PrivacyPt.confirm,
            busy || action == 'grants' && grants.isEmpty
                ? null
                : () => run(submit),
          ),
          control(
            LocalPt.cancel,
            busy
                ? null
                : () => setState(() {
                    pin.clear();
                    note = null;
                    selected = null;
                  }),
          ),
        ],
      ],
    );
  }
}
