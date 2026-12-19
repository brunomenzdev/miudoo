import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'billing_pt.dart';
import 'catalog.dart';
import 'family.dart';
import 'field.dart';
import 'history_view.dart';
import 'help_inbox.dart';
import 'local_pt.dart';
import 'test_service.dart';

class PlanPage extends StatefulWidget {
  const PlanPage(this.client, {this.payments = false, super.key});
  final FamilyClient client;
  final bool payments;
  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> with WidgetsBindingObserver {
  FamilyClient get client => widget.client;
  Json? offer;
  List<Json>? orders;
  bool busy = false, visible = true;
  String scenario = 'approve';
  String? error;
  late Timer timer;
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    run(load);
    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (busy || !visible) return;
      if (!widget.payments && client.snapshot == null) {
        setState(() => offer = null);
        return;
      }
      if (offer?['state'] == 'pending' ||
          offer?['active'] == true && !client.entitled) {
        run(load);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => visible = state == AppLifecycleState.resumed);
    if (visible && !busy) run(load);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scroll.dispose();
    timer.cancel();
    super.dispose();
  }

  Future<void> load({bool restore = false}) async {
    if (widget.payments) {
      orders = (await client.call('payments', {})).list('payments');
    } else {
      offer = await client.plan(restore: restore);
    }
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (e) {
      offer = null;
      orders = null;
      error = e is ServiceFailure && (e.status == 401 || e.status == 403)
          ? BillingPt.denied
          : BillingPt.unknown;
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (error != null && scroll.hasClients) scroll.jumpTo(0);
      }
    }
  }

  Widget button(
    String text,
    Future<void> Function() action, {
    bool primary = false,
  }) => control(text, busy ? null : () => run(action), primary: primary);
  String date(String iso) {
    final value = DateTime.parse(iso).toLocal();
    return '${LocalPt.date(value)} · ${value.hour.toString().padLeft(2, "0")}h${value.minute.toString().padLeft(2, "0")}';
  }

  Future<void> buy(Json plan) async {
    final family = client.snapshot;
    if (family == null) return;
    if (!await confirmAction(
      context,
      '${family["name"]}\n${BillingPt.price(plan["cents"])}\n${BillingPt.period}',
      BillingPt.confirm,
    )) {
      return;
    }
    offer = await client.purchase(plan, scenario);
    if (mounted && scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> command(Json order, String action) async {
    if (!await confirmAction(
      context,
      BillingPt.channel,
      BillingPt.commands[action]!,
    )) {
      return;
    }
    await client.simulate(order, action);
    await load();
    if (mounted && scroll.hasClients) scroll.jumpTo(0);
  }

  List<Widget> details(Json order) {
    final String state = order['state'];
    final bool mine = widget.payments || order['mine'];
    return [
      label(BillingPt.states[state] ?? BillingPt.unknown),
      if (order['until'] != null) Text(BillingPt.until(date(order['until']))),
      if (order['payer'] != null) Text(BillingPt.payer(order['payer'])),
      if (mine) ...[
        const Text(BillingPt.holder),
        for (final action in [
          if (state == 'active') 'cancel',
          if (!widget.payments &&
              (state == 'pending' || state == 'unknown')) ...[
            'approve',
            'fail',
          ],
          if (!widget.payments && state == 'active') ...['renew', 'decline'],
          if (['active', 'cancelled', 'renewalFailed'].contains(state)) ...[
            'refund',
            'expire',
          ],
        ])
          button(BillingPt.commands[action]!, () => command(order, action)),
      ] else if (state != 'free')
        const Text(BillingPt.another),
      gap,
    ];
  }

  List<Widget> family(Json plan, Json family) => [
    heading(family['name'], 26),
    gap,
    ...details(plan),
    Text(BillingPt.price(plan['cents'])),
    gap,
    const Text(BillingPt.coverage),
    gap,
    const Text(BillingPt.period),
    gap,
    const Text(BillingPt.restoreHint),
    gap,
    if (!plan['ready']) label(BillingPt.blocked),
    if (plan['canBuy'] && !client.checkingPurchase) ...[
      heading(BillingPt.exercise, 22),
      for (final e in BillingPt.scenarios.entries)
        control(
          e.value,
          busy ? null : () => setState(() => scenario = e.key),
          selected: e.key == scenario,
        ),
      gap,
      button(BillingPt.buy, () => buy(plan), primary: true),
    ],
  ];
  @override
  Widget build(BuildContext context) {
    final current = client.snapshot;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label(BillingPt.channel),
              gap,
              heading(widget.payments ? BillingPt.manage : BillingPt.title),
              gap,
              if (visible) ...[
                if (error != null) live(error!),
                button(BillingPt.verify, load),
                if (!widget.payments)
                  button(BillingPt.restore, () => load(restore: true)),
                if (widget.payments) ...[
                  const Text(BillingPt.outside),
                  gap,
                  if (orders?.isEmpty == true) label(BillingPt.noOrders),
                  for (final order in orders ?? <Json>[]) ...[
                    heading(BillingPt.order(date(order['started'])), 22),
                    Text(BillingPt.price(order['cents'])),
                    ...details(order),
                    line(),
                    gap,
                  ],
                ] else if (offer != null && current != null)
                  ...family(offer!, current),
                button(LocalPt.help, () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => HelpPage(
                        inbox: HelpInbox(
                          AccountHelpStorage(client),
                          client.service,
                        ),
                      ),
                    ),
                  );
                  if (mounted) await load();
                }),
                control(LocalPt.back, () => Navigator.pop(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
