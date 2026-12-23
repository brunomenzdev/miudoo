import 'package:material_ui/material_ui.dart';

import 'distribution.dart';
import 'family_pt.dart';
import 'field.dart';
import 'journal.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'privacy_pt.dart';
import 'profile_draft.dart';
import 'profile_form.dart';
import 'profile_print.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.book,
    required this.feed,
    required this.changes,
    required this.save,
    required this.edited,
    required this.family,
    required this.dismiss,
    required this.privacy,
    required this.reminders,
    required this.help,
    required this.legacy,
    required this.back,
    required this.clear,
  });
  final LocalBook book;
  final Distribution feed;
  final Listenable changes;
  final Future<Outcome> Function(String, String, Preferences) save;
  final VoidCallback edited,
      family,
      dismiss,
      privacy,
      reminders,
      help,
      back,
      clear;
  final Widget legacy;
  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final nodes = {for (final topic in ProfileTopic.values) topic: FocusNode()};
  final management = FocusNode();
  bool editing = false;
  final illustration = GlobalKey();
  @override
  void dispose() {
    management.dispose();
    for (final node in nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> edit(ProfileTopic topic) async {
    if (editing) return;
    editing = true;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final still = MediaQuery.disableAnimationsOf(context);
    Widget editor(BuildContext context) => ProfileForm(
      book: widget.book,
      feed: widget.feed,
      topic: topic,
      changes: widget.changes,
      save: widget.save,
    );
    final saved = await switch (topic) {
      ProfileTopic.english => showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        backgroundColor: paper,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        sheetAnimationStyle: still ? AnimationStyle.noAnimation : null,
        builder: editor,
      ),
      ProfileTopic.reset => showDialog<bool>(
        context: context,
        barrierDismissible: false,
        animationStyle: still ? AnimationStyle.noAnimation : null,
        builder: editor,
      ),
      _ => Navigator.push<bool>(
        context,
        PageRouteBuilder<bool>(
          transitionDuration: still
              ? Duration.zero
              : const Duration(milliseconds: 240),
          reverseTransitionDuration: still
              ? Duration.zero
              : const Duration(milliseconds: 240),
          pageBuilder: (context, _, _) => editor(context),
          transitionsBuilder: (context, animation, _, child) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            // Cover the previous page before revealing any editor text.
            final reveal = animation.drive(
              CurveTween(curve: const Interval(.4, 1, curve: Curves.easeOut)),
            );
            return FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: const Interval(0, .4)),
              ),
              child: ColoredBox(
                color: paper,
                child: FadeTransition(
                  opacity: reveal,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(.06, 0),
                      end: Offset.zero,
                    ).animate(reveal),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    };
    if (!mounted) return;
    editing = false;
    widget.edited();
    if (!widget.book.ready || widget.book.open != null) return;
    if (saved == true) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            elevation: 1,
            margin: EdgeInsets.fromLTRB(16, 8, 16, 12),
            backgroundColor: green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            content: Row(
              children: [
                Icon(Icons.check_circle_outline, color: paper, size: 22),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    LocalPt.profileSaved,
                    style: TextStyle(color: paper, fontSize: 16),
                  ),
                ),
              ],
            ),
            duration: Duration(seconds: 4),
          ),
          snackBarAnimationStyle: still ? AnimationStyle.noAnimation : null,
        );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final node =
          topic == ProfileTopic.paused &&
              widget.book.preferences.suspended.isEmpty
          ? management
          : nodes[topic]!;
      node.requestFocus();
      if (node.context != null) {
        Scrollable.ensureVisible(
          node.context!,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Widget identity(String phase) {
    final book = widget.book;
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(
          book.name,
          large ? (book.name.characters.length > 14 ? 26 : 30) : 36,
        ),
        const SizedBox(height: 4),
        Text(
          profileBand(phase, book.preferences.birth),
          style: const TextStyle(fontSize: 16, color: ink),
        ),
        control(
          LocalPt.editProfile,
          () => edit(ProfileTopic.child),
          focusNode: nodes[ProfileTopic.child],
          semantics: LocalPt.editValue(LocalPt.profile, book.name),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) {
        final stacked = large || book.name.characters.length > 14;
        final art = SizedBox(
          width: stacked ? 96 : box.maxWidth * .46,
          child: ProfileIllustration(key: illustration),
        );
        final title = Focus(
          autofocus: true,
          skipTraversal: true,
          child: Semantics(header: true, child: label(LocalPt.profile)),
        );
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: title),
                  art,
                ],
              ),
              info,
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 4), info],
              ),
            ),
            art,
          ],
        );
      },
    );
  }

  Widget preference(
    ProfileTopic topic,
    String title,
    String value, {
    String? spoken,
  }) {
    return control(
      title,
      () => edit(topic),
      focusNode: nodes[topic],
      content: Semantics(
        label: LocalPt.editValue(title, spoken ?? value),
        excludeSemantics: true,
        child: Row(
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: const Size.square(46),
                painter: PreferencePrint(topic),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: green,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget link(
    IconData icon,
    String text,
    VoidCallback open, {
    ProfileTopic? topic,
  }) => TextButton(
    focusNode: nodes[topic],
    onPressed: open,
    style:
        TextButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(vertical: 10),
          foregroundColor: green,
          textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 16),
          animationDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 140),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.focused)
                ? const BorderSide(color: ink, width: 2)
                : BorderSide.none,
          ),
        ),
    child: Row(
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
        const Icon(Icons.chevron_right, size: 22),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final p = book.preferences;
    final phase = book.phaseAt(widget.feed.now());
    final routines = widget.feed.entries
        .where((e) => e.phaseKey == phase)
        .map((e) => e.routine)
        .toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        identity(phase),
        const SizedBox(height: 8),
        line(true),
        gap,
        heading(LocalPt.experience, 24),
        const SizedBox(height: 4),
        preference(
          ProfileTopic.time,
          LocalPt.dailyTime,
          LocalPt.timePerDay(p.minutes),
        ),
        line(),
        preference(ProfileTopic.english, LocalPt.myEnglish, profileEnglish(p)),
        line(),
        preference(
          ProfileTopic.routines,
          LocalPt.routine,
          LocalPt.routinesSummary(p.routines),
          spoken: p.routines.isEmpty ? null : p.routines.join(', '),
        ),
        if (p.routines.any((r) => !routines.contains(r)))
          label(LocalPt.reviewRoutines),
        line(),
        preference(
          ProfileTopic.personalization,
          LocalPt.customization,
          p.reduced ? LocalPt.reducedMode : LocalPt.standardMode,
        ),
        space,
        heading(LocalPt.familyApp, 24),
        const SizedBox(height: 8),
        link(Icons.people_outline, FamilyPt.title, widget.family),
        if (book.offerAccount) ...[
          label(FamilyPt.accountOffer),
          const SizedBox(height: 4),
          const Text(FamilyPt.accountBenefit, style: TextStyle(fontSize: 15)),
          control(FamilyPt.localOnly, widget.dismiss),
          line(),
        ],
        if (book.events.isNotEmpty)
          link(Icons.alarm_outlined, LocalPt.reminders, widget.reminders),
        link(Icons.lock_outline, PrivacyPt.title, widget.privacy),
        link(Icons.help_outline, LocalPt.help, widget.help),
        widget.legacy,
        space,
        line(),
        space,
        Focus(
          focusNode: management,
          skipTraversal: true,
          child: heading(LocalPt.manageProfile, 24),
        ),
        gap,
        if (p.suspended.isNotEmpty)
          link(
            Icons.pause_circle_outline,
            LocalPt.pausedCount(p.suspended.length),
            () => edit(ProfileTopic.paused),
            topic: ProfileTopic.paused,
          ),
        link(
          Icons.restart_alt,
          LocalPt.reset,
          () => edit(ProfileTopic.reset),
          topic: ProfileTopic.reset,
        ),
        space,
        line(),
        gap,
        TextButton(
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: rust,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            textStyle: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () async {
            if (editing) return;
            editing = true;
            ScaffoldMessenger.of(context).removeCurrentSnackBar();
            final confirmed = await showDialog<bool>(
              context: context,
              animationStyle: MediaQuery.disableAnimationsOf(context)
                  ? AnimationStyle.noAnimation
                  : null,
              builder: (ctx) => ProfileConfirmation(
                title: LocalPt.clearTitle,
                description: LocalPt.clearWarning,
                consequence: LocalPt.irreversible,
                confirm: LocalPt.clear,
                destructive: true,
                accept: () => Navigator.pop(ctx, true),
                cancel: () => Navigator.pop(ctx, false),
              ),
            );
            editing = false;
            if (mounted && confirmed == true) widget.clear();
          },
          child: const Text(LocalPt.clear),
        ),
        control(LocalPt.back, widget.back),
      ],
    );
  }
}
