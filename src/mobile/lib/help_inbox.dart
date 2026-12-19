import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'journal.dart';
import 'local_pt.dart';
import 'test_service.dart';

class HelpInbox {
  HelpInbox(this.storage, this.service);
  final Storage storage;
  final TestService service;
  String? raw;
  List<Json> tickets = [];
  Future<void> load() async {
    raw = await storage.read();
    tickets = raw == null ? [] : (jsonDecode(raw!) as List).cast<Json>();
    for (final row in tickets) {
      if (!LocalPt.helpStatus.containsKey(row['state']) ||
          !LocalPt.helpCategory.containsKey(row['category'])) {
        throw const FormatException('Invalid receipt');
      }
    }
  }

  Future<void> _save(List<Json> rows) async {
    final next = jsonEncode(rows);
    try {
      await storage.replace(raw, next);
    } catch (_) {
      // Reconcile after a lost response.
    }
    await load();
    if (raw != next) throw StateError('Conflict saving receipt');
  }

  Future<void> create(String category, Entry? item) async {
    final random = Random.secure();
    final receipt = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _save([
      ...tickets,
      {
        'category': category,
        'receipt': receipt,
        'activity': ?item?.id,
        'version': ?item?.version,
        'state': 'queued',
      },
    ]);
  }

  Future<void> sync() async {
    for (var i = 0; i < tickets.length; i++) {
      final ticket = tickets[i];
      if (!['queued', 'received'].contains(ticket['state'])) continue;
      final request = {...ticket}..remove('state');
      final result = await service.post('/v1/help', request);
      final state = result['state'];
      if (!LocalPt.helpStatus.containsKey(state) || state == 'queued') {
        throw const FormatException('Invalid response');
      }
      if (state == ticket['state']) continue;
      final next = [...tickets];
      next[i] = {...ticket, 'state': state};
      await _save(next);
    }
  }
}

class HelpPage extends StatefulWidget {
  const HelpPage({super.key, required this.inbox, this.item});
  final HelpInbox inbox;
  final Entry? item;
  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  bool busy = false, failed = false, offline = false;
  @override
  void initState() {
    super.initState();
    run();
  }

  Future<void> run({String? category, bool sync = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      offline = failed = false;
    });
    try {
      await widget.inbox.load();
      if (category != null) {
        await widget.inbox.create(
          category,
          category == 'content' ? widget.item : null,
        );
      }
      if (sync || category != null) {
        try {
          await widget.inbox.sync();
        } on ServiceFailure {
          offline = true;
        } catch (_) {
          offline = true;
        }
      }
    } catch (_) {
      failed = true;
    }
    if (mounted) {
      setState(() {
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(LocalPt.help),
            gap,
            const Text(LocalPt.helpHint),
            space,
            if (busy)
              const Center(child: CircularProgressIndicator())
            else if (failed) ...[
              live(LocalPt.error),
              control(LocalPt.retry, run),
            ] else ...[
              if (widget.item case final item?)
                label(LocalPt.reportVersion(item.id, item.version)),
              for (final category in LocalPt.helpCategory.entries)
                if (widget.item != null || category.key != 'content')
                  control(category.value, () => run(category: category.key)),
              if (widget.inbox.tickets.isNotEmpty) ...[
                line(),
                gap,
                heading(LocalPt.helpReceipt, 24),
                if (offline) live(LocalPt.helpOffline),
                control(LocalPt.syncHelp, () => run(sync: true)),
                for (final (i, ticket)
                    in widget.inbox.tickets.indexed.toList().reversed) ...[
                  gap,
                  Text(
                    '#${i + 1} · ${LocalPt.helpCategory[ticket["category"]]}',
                  ),
                  if (ticket['activity'] != null)
                    Text(
                      LocalPt.reportVersion(
                        ticket['activity'],
                        ticket['version'],
                      ),
                    ),
                  label(LocalPt.helpStatus[ticket['state']]!),
                  gap,
                  line(),
                ],
              ],
            ],
            control(LocalPt.back, () => Navigator.pop(context)),
          ],
        ),
      ),
    ),
  );
}
