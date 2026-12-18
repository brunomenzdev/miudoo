import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'family.dart';
import 'family_pt.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_book.dart';
import 'local_pt.dart';

class ReviewForm extends StatefulWidget {
  const ReviewForm({
    super.key,
    required this.family,
    required this.child,
    required this.local,
    required this.now,
    required this.submit,
    required this.back,
  });
  final Json family, child;
  final LocalBook local;
  final DateTime Function() now;
  final Future<void> Function(String, Json) submit;
  final VoidCallback back;
  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final selected = <String, Set<String>>{};
  bool confirming = false;
  String target(int n) =>
      FamilyPt.reviewTarget(widget.family['name'], widget.child['name'], n);
  Future<void> confirm(String action, int n, String route, Json fields) async {
    if (confirming) return;
    confirming = true;
    try {
      final ok = await confirmAction(
        context,
        '${target(n)}\n${FamilyPt.reviewHint}',
        action,
      );
      if (ok && mounted) {
        await widget.submit(route, {...fields, 'confirmed': true});
      }
    } finally {
      confirming = false;
    }
  }

  List<Widget> request(Json row) {
    final selection = selected.putIfAbsent(row['id'], () => {});
    final action = selection.isEmpty
        ? FamilyPt.reject
        : FamilyPt.acceptSelected;
    return [
      gap,
      line(),
      gap,
      heading(FamilyPt.from(row['author']), 22),
      if (!widget.family['admin'])
        label(FamilyPt.waitingReview)
      else ...[
        const Text(FamilyPt.selectReview),
        for (final e in row.list('events'))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${LocalPt.date(DateTime.parse(e["day"]))} · ${e["title"]}',
            ),
            subtitle: e['possible'] ? label(FamilyPt.possible) : null,
            value: selection.contains(e['intent']),
            onChanged: (v) => setState(() {
              if (v == true) {
                selection.add(e['intent']);
              } else {
                selection.remove(e['intent']);
              }
            }),
          ),
        control(
          action,
          () => confirm(action, selection.length, 'decide', {
            'request': row['id'],
            'revision': widget.family['revision'],
            'include': selection.toList(),
          }),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final requests = widget.family
        .list('requests')
        .where((p) => p['child'] == widget.child['id']);
    final known = widget.child.list('events').map((e) => e['intent']).toSet();
    final events = preview(
      widget.local,
      widget.now(),
    ).list('events').where((e) => !known.contains(e['intent'])).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(FamilyPt.combine, 24),
        label(widget.child['name']),
        gap,
        const Text(FamilyPt.reviewHint),
        for (final row in requests) ...request(row),
        if (widget.local.ready && !requests.any((p) => p['mine'])) ...[
          gap,
          line(),
          gap,
          if (events.isEmpty)
            label(FamilyPt.nothingNew)
          else ...[
            label(target(events.length)),
            for (final e in widget.local.events.where(
              (e) => !known.contains(e.intent),
            ))
              Text('${LocalPt.date(e.day)} · ${e.title ?? e.journey}'),
            control(
              FamilyPt.requestReview,
              () => confirm(FamilyPt.requestReview, events.length, 'propose', {
                'events': events,
              }),
              primary: true,
            ),
          ],
          control(FamilyPt.keepLocal, widget.back),
        ],
      ],
    );
  }
}
