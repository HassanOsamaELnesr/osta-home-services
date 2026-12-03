import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../data/scheduling.dart';
import '../../state/providers.dart';
import '../widgets/domain.dart';
import '../widgets/primitives.dart';
import 'booking_success_screen.dart';
import 'common.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.pro, this.initialService});

  final Pro pro;
  final ProService? initialService;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  late ProService _service = widget.initialService ?? widget.pro.services.first;
  late DateTime _day;
  String? _slot;
  String? _address;
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    // Start on the first day that still has an open slot.
    final days = upcomingDays(now);
    _day = days.firstWhere(
      (d) => kDailySlots.any((s) =>
          isSlotAvailable(proId: widget.pro.id, day: d, slot: s, now: now)),
      orElse: () => days[1],
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final user = ref.read(currentUserProvider);
    final t = L10n.of(context);
    if (user == null || _slot == null || _address == null) return;
    setState(() => _busy = true);
    try {
      final booking = await ref.read(repositoryProvider).createBooking(
            user.uid,
            BookingRequest(
              pro: widget.pro,
              service: _service,
              day: _day,
              slot: _slot!,
              address: _address!,
              notes: _notes.text.trim(),
            ),
          );
      HapticFeedback.heavyImpact();
      ref.invalidate(takenSlotsProvider(widget.pro.id));
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookingSuccessScreen(booking: booking),
        ),
      );
    } on StateError catch (e) {
      if (!mounted) return;
      showOstaSnack(
        context,
        e.message == 'slot-taken' ? t.slotTakenError : t.authError('unknown'),
        icon: Icons.error_outline_rounded,
      );
      setState(() => _slot = null);
      ref.invalidate(takenSlotsProvider(widget.pro.id));
    } catch (_) {
      if (mounted) showOstaSnack(context, t.authError('unknown'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addAddress() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddressSheet(),
    );
    if (result == null || !mounted) return;
    final a = await ref
        .read(repositoryProvider)
        .addAddress(user.uid, result.$1, result.$2);
    if (!mounted) return;
    ref.invalidate(addressesProvider);
    setState(() => _address = a.line);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final now = ref.watch(clockProvider)();
    final taken = ref.watch(takenSlotsProvider(widget.pro.id)).valueOrNull ??
        const <String>{};
    final addresses = ref.watch(addressesProvider);
    final quote = quoteFor(_service);
    final days = upcomingDays(now);
    bool available(String s) => isSlotAvailable(
        proId: widget.pro.id, day: _day, slot: s, now: now, taken: taken);

    // Default to the first saved address once they load.
    final saved = addresses.valueOrNull ?? const <SavedAddress>[];
    if (_address == null && saved.isNotEmpty) _address = saved.first.line;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Column(
            children: [
              ScreenHeader(title: t.bookVisit),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.only(bottom: Space.xxl),
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: Row(
                        children: [
                          ProAvatar(pro: widget.pro, size: 44),
                          const SizedBox(width: Space.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.pro.localName(t.ar),
                                    style: context.text.titleMedium),
                                RatingLine(pro: widget.pro),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Step(number: 1, title: t.stepService),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: Column(
                        children: [
                          for (final s in widget.pro.services)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                  bottom: Space.sm),
                              child: _ServiceOption(
                                service: s,
                                selected: s.id == _service.id,
                                onTap: () => setState(() => _service = s),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _Step(number: 2, title: t.stepWhen),
                    DayStrip(
                      days: days,
                      selected: _day,
                      now: now,
                      onSelect: (d) => setState(() {
                        _day = d;
                        _slot = null;
                      }),
                    ),
                    const SizedBox(height: Space.md),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: SlotGrid(
                        slots: kDailySlots,
                        isAvailable: available,
                        selected: _slot,
                        onSelect: (s) => setState(() => _slot = s),
                      ),
                    ),
                    _Step(number: 3, title: t.stepWhere),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (saved.isEmpty && !addresses.isLoading)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                  bottom: Space.sm),
                              child: Text(t.noAddresses,
                                  style: context.text.bodySmall),
                            ),
                          for (final a in saved)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                  bottom: Space.sm),
                              child: _AddressOption(
                                title: t.addressName(a),
                                line: a.line,
                                selected: _address == a.line,
                                onTap: () => setState(() => _address = a.line),
                              ),
                            ),
                          OstaButton(
                            label: t.addAddress,
                            icon: Icons.add_rounded,
                            kind: OstaButtonKind.ghost,
                            expand: false,
                            dense: true,
                            onPressed: _addAddress,
                          ),
                          const SizedBox(height: Space.md),
                          TextField(
                            controller: _notes,
                            minLines: 2,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: ostaInput(context,
                                label: t.notesLabel, hint: t.notesHint),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.section),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: _QuoteCard(quote: quote),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  Space.gutter, Space.md, Space.gutter, Space.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _slot == null
                              ? t.pickSlot
                              : '${t.relativeDay(_day, now)} · ${t.slotRange(_slot!)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall,
                        ),
                        Text(t.money(quote.total),
                            style: context.text.titleLarge),
                      ],
                    ),
                  ),
                  OstaButton(
                    key: const Key('booking.confirm'),
                    label: t.confirmBooking,
                    expand: false,
                    loading: _busy,
                    onPressed:
                        _slot != null && _address != null ? _confirm : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.gutter, Space.section, Space.gutter, Space.md),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
            child: Text('$number',
                style: context.text.labelMedium!
                    .copyWith(color: c.canvas, height: 1)),
          ),
          const SizedBox(width: Space.sm + 2),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return AnimatedContainer(
      duration: Motion.of(context, Motion.short),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: selected ? c.brand : c.line, width: selected ? 7 : 2),
      ),
    );
  }
}

class _ServiceOption extends StatelessWidget {
  const _ServiceOption(
      {required this.service, required this.selected, required this.onTap});

  final ProService service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: OstaCard(
        onTap: onTap,
        semanticLabel:
            '${service.localTitle(t.ar)}, ${t.fromPrice(service.fromPrice)}',
        color: selected
            ? c.brandSoft.withValues(alpha: c.isDark ? 0.6 : 0.5)
            : null,
        borderColor: selected ? c.brand : null,
        padding: const EdgeInsetsDirectional.all(Space.md + 2),
        child: Row(
          children: [
            _Radio(selected: selected),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.localTitle(t.ar),
                      style: context.text.titleSmall),
                  Text(t.durationLabel(service.durationMin),
                      style: context.text.bodySmall),
                ],
              ),
            ),
            Text(t.fromPrice(service.fromPrice),
                style: context.text.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _AddressOption extends StatelessWidget {
  const _AddressOption({
    required this.title,
    required this.line,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String line;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: OstaCard(
        onTap: onTap,
        semanticLabel: '$title, $line',
        borderColor: selected ? c.brand : null,
        color: selected
            ? c.brandSoft.withValues(alpha: c.isDark ? 0.6 : 0.5)
            : null,
        padding: const EdgeInsetsDirectional.all(Space.md + 2),
        child: Row(
          children: [
            _Radio(selected: selected),
            const SizedBox(width: Space.md),
            Icon(Icons.location_on_rounded, color: c.accent, size: 20),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  Text(line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    Widget line(String label, int value, {bool strong = false}) => Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: strong
                        ? context.text.titleSmall
                        : context.text.bodyMedium!.copyWith(color: c.inkMuted)),
              ),
              Text(t.money(value),
                  style: strong
                      ? context.text.titleMedium
                      : context.text.bodyMedium),
            ],
          ),
        );
    return OstaCard(
      color: c.sunken.withValues(alpha: c.isDark ? 1 : 0.6),
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: c.ink, size: 20),
              const SizedBox(width: Space.sm),
              Text(t.estimate, style: context.text.titleMedium),
            ],
          ),
          const SizedBox(height: Space.md),
          line(t.serviceLine, quote.service),
          line(t.visitFee, quote.visitFee),
          line(t.serviceFee, quote.serviceFee),
          const Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: Space.sm),
            child: _Dashed(),
          ),
          line(t.total, quote.total, strong: true),
          const SizedBox(height: Space.sm),
          Text(t.payAfter, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

/// Dashed rule, like a tear-off receipt.
class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) {
    final color = context.osta.inkMuted.withValues(alpha: 0.5);
    return LayoutBuilder(builder: (context, box) {
      final n = (box.maxWidth / 8).floor();
      return Row(
        children: List.generate(
          n,
          (_) => Expanded(
            child: Container(
              height: 1,
              margin: const EdgeInsetsDirectional.only(end: 4),
              color: color,
            ),
          ),
        ),
      );
    });
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet();

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _label = TextEditingController();
  final _line = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _label.dispose();
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(Space.gutter, 0, Space.gutter,
          MediaQuery.viewInsetsOf(context).bottom + Space.xl),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.addAddress, style: context.text.titleLarge),
            const SizedBox(height: Space.lg),
            TextFormField(
              controller: _label,
              autofocus: true,
              decoration: ostaInput(context, label: t.addressLabel),
              validator: (v) => (v ?? '').trim().isEmpty ? t.errRequired : null,
            ),
            const SizedBox(height: Space.md),
            TextFormField(
              controller: _line,
              decoration: ostaInput(context,
                  label: t.addressLine, icon: Icons.location_on_rounded),
              validator: (v) => (v ?? '').trim().isEmpty ? t.errRequired : null,
            ),
            const SizedBox(height: Space.xl),
            OstaButton(
              label: t.save,
              onPressed: () {
                if (_form.currentState?.validate() ?? false) {
                  Navigator.of(context)
                      .pop((_label.text.trim(), _line.text.trim()));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
