import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';
import 'package:want2dance/features/ktt/state/ktt_providers.dart';

const Color _paidAccentColor = Color.fromARGB(255, 74, 222, 128);

class KttScreen extends ConsumerStatefulWidget {
  const KttScreen({super.key});

  @override
  ConsumerState<KttScreen> createState() => _KttScreenState();
}

class _KttScreenState extends ConsumerState<KttScreen> {
  String? _ensuringYearMonth;
  String? _ensuredYearMonth;
  Object? _ensureError;
  bool _isMutating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ensureCurrentMonth(ref.read(kttCurrentYearMonthProvider));
    });
  }

  Future<void> _ensureCurrentMonth(String yearMonth) async {
    if (_ensuringYearMonth == yearMonth) return;

    setState(() {
      _ensuringYearMonth = yearMonth;
      _ensureError = null;
    });

    try {
      await ref.read(kttControllerProvider).ensureCurrentMonth();
      if (!mounted) return;
      setState(() {
        _ensuringYearMonth = null;
        _ensuredYearMonth = yearMonth;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _ensuringYearMonth = null;
        _ensureError = error;
      });
    }
  }

  Future<void> _runMutation(
    Future<void> Function(KttController controller) action, {
    String? successMessage,
  }) async {
    if (_isMutating) return;
    setState(() => _isMutating = true);
    try {
      await action(ref.read(kttControllerProvider));
      if (!mounted) return;
      if (successMessage != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(successMessage)));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Nie udało się zapisać zmian: $error')),
        );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _editBasePrice(KttMonth month) async {
    if (month.isPaid) return;

    final newPrice = await showDialog<int>(
      context: context,
      builder: (_) => _BasePriceDialog(initialPrice: month.basePricePln),
    );
    if (newPrice == null || !mounted || newPrice == month.basePricePln) return;

    await _runMutation(
      (controller) =>
          controller.updateBasePrice(monthId: month.id, basePricePln: newPrice),
      successMessage: 'Zaktualizowano cenę bazową na $newPrice zł',
    );
  }

  Future<void> _togglePaidStatus(KttMonth month) async {
    final label = formatKttMonthLabel(month.yearMonth);
    if (month.isPaid) {
      final confirmed = await showConfirmDialog(
        context: context,
        title: 'Cofnąć opłacenie?',
        message:
            'Czy na pewno chcesz cofnąć oznaczenie miesiąca $label jako opłacony? Edycja wejść i ceny bazowej zostanie odblokowana.',
        confirmLabel: 'Cofnij',
        destructive: false,
      );
      if (!confirmed || !mounted) return;

      await _runMutation(
        (controller) =>
            controller.setPaidStatus(monthId: month.id, isPaid: false),
        successMessage: 'Cofnięto opłacenie dla: $label',
      );
      return;
    }

    await _runMutation(
      (controller) => controller.setPaidStatus(monthId: month.id, isPaid: true),
      successMessage: 'Oznaczono jako opłacone: $label',
    );
  }

  Future<void> _showMonthDetailsSheet(
    KttMonth month,
    String currentYearMonth,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _MonthDetailSheet(
        month: month,
        isCurrentMonth: month.yearMonth == currentYearMonth,
        onTogglePaid: () {
          Navigator.of(sheetContext).pop();
          _togglePaidStatus(month);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentYearMonth = ref.watch(kttCurrentYearMonthProvider);
    final monthsAsync = ref.watch(kttMonthsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KTT'),
        actions: [
          IconButton(
            tooltip: 'Kopia zapasowa',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: monthsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Nie udało się wczytać rozliczeń KTT',
          message: '$error',
          action: FilledButton.icon(
            onPressed: () {
              ref.invalidate(kttMonthsProvider);
              _ensureCurrentMonth(currentYearMonth);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Spróbuj ponownie'),
          ),
        ),
        data: (months) {
          final currentMonth = _findByYearMonth(months, currentYearMonth);
          if (currentMonth == null) {
            if (_ensureError != null) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Nie udało się utworzyć bieżącego miesiąca',
                message: '$_ensureError',
                action: FilledButton.icon(
                  onPressed: () => _ensureCurrentMonth(currentYearMonth),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Spróbuj ponownie'),
                ),
              );
            }
            if (_ensuringYearMonth != currentYearMonth &&
                _ensuredYearMonth != currentYearMonth) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _ensureCurrentMonth(currentYearMonth);
              });
            }
            return const Center(child: CircularProgressIndicator());
          }

          final amountPayable = KttRepository.calculateAmountPayable(
            basePricePln: currentMonth.basePricePln,
            checkIns: currentMonth.checkIns,
          );

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _CurrentMonthHeaderCard(
                      month: currentMonth,
                      amountPayable: amountPayable,
                    ),
                    const SizedBox(height: 12),
                    _BasePriceCard(
                      month: currentMonth,
                      isBusy: _isMutating,
                      onEdit: () => _editBasePrice(currentMonth),
                    ),
                    const SizedBox(height: 12),
                    _CheckInsCounterCard(
                      month: currentMonth,
                      isBusy: _isMutating,
                      onIncrement: () => _runMutation(
                        (controller) => controller.increment(currentMonth.id),
                      ),
                      onDecrement: () => _runMutation(
                        (controller) => controller.decrement(currentMonth.id),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PaidToggleButton(
                      isPaid: currentMonth.isPaid,
                      isBusy: _isMutating,
                      onPressed: () => _togglePaidStatus(currentMonth),
                    ),
                    const SizedBox(height: 28),
                    _HistorySectionHeader(count: months.length),
                    const SizedBox(height: 10),
                    if (months.isEmpty)
                      const EmptyState(
                        icon: Icons.calendar_month_outlined,
                        title: 'Brak historii miesięcy',
                        message:
                            'Kolejne miesiące będą pojawiać się tutaj automatycznie.',
                      )
                    else
                      ...months.map(
                        (month) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _HistoryMonthTile(
                            month: month,
                            isCurrentMonth: month.yearMonth == currentYearMonth,
                            onTap: () =>
                                _showMonthDetailsSheet(month, currentYearMonth),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _SummaryBottomBar(
                month: currentMonth,
                amountPayable: amountPayable,
              ),
            ],
          );
        },
      ),
    );
  }
}

KttMonth? _findByYearMonth(List<KttMonth> months, String yearMonth) {
  for (final month in months) {
    if (month.yearMonth == yearMonth) return month;
  }
  return null;
}

class _CurrentMonthHeaderCard extends StatelessWidget {
  const _CurrentMonthHeaderCard({
    required this.month,
    required this.amountPayable,
  });

  final KttMonth month;
  final int amountPayable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final label = formatKttMonthLabel(month.yearMonth);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bieżący miesiąc',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _StatusBadge(
                  isPaid: month.isPaid,
                  isCovered: !month.isPaid && amountPayable == 0,
                ),
              ],
            ),
            if (month.isPaid) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _paidAccentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _paidAccentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: _paidAccentColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Miesiąc opłacony — edycja zablokowana',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _paidAccentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (month.paidAt case final paidAt?)
                            Text(
                              'Opłacono ${formatKttDate(paidAt)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isPaid, this.isCovered = false});

  final bool isPaid;
  final bool isCovered;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (background, foreground, icon, text) = isPaid
        ? (
            _paidAccentColor.withValues(alpha: 0.16),
            _paidAccentColor,
            Icons.check_circle_rounded,
            'Opłacone',
          )
        : isCovered
        ? (
            colorScheme.primaryContainer.withValues(alpha: 0.7),
            colorScheme.onPrimaryContainer,
            Icons.verified_outlined,
            'Pokryte',
          )
        : (
            colorScheme.surfaceContainerHighest,
            colorScheme.onSurfaceVariant,
            Icons.schedule_rounded,
            'Do opłacenia',
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BasePriceCard extends StatelessWidget {
  const _BasePriceCard({
    required this.month,
    required this.isBusy,
    required this.onEdit,
  });

  final KttMonth month;
  final bool isBusy;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canEdit = !month.isPaid && !isBusy;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cena bazowa',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${month.basePricePln} zł',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Przenosi się na kolejne miesiące',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: canEdit ? onEdit : null,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Zmień'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckInsCounterCard extends StatelessWidget {
  const _CheckInsCounterCard({
    required this.month,
    required this.isBusy,
    required this.onIncrement,
    required this.onDecrement,
  });

  final KttMonth month;
  final bool isBusy;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canDecrement = !month.isPaid && !isBusy && month.checkIns > 0;
    final canIncrement = !month.isPaid && !isBusy;
    final totalDiscount = KttRepository.calculateDiscount(
      basePricePln: month.basePricePln,
      checkIns: month.checkIns,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          children: [
            Row(
              children: [
                ImageIcon(
                  const AssetImage('assets/icons/multisport.png'),
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Wejścia MultiSport',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CounterButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Usuń wejście',
                  onPressed: canDecrement ? onDecrement : null,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${month.checkIns}',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        totalDiscount > 0
                            ? 'Rabat: -$totalDiscount zł'
                            : formatCheckInsCount(month.checkIns),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: totalDiscount > 0
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          fontWeight: totalDiscount > 0
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                _CounterButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Dodaj wejście',
                  onPressed: canIncrement ? onIncrement : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '-${KttRepository.discountPerCheckInPln} zł za każde wejście',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: onPressed,
        iconSize: 30,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: Icon(icon),
      ),
    );
  }
}

class _PaidToggleButton extends StatelessWidget {
  const _PaidToggleButton({
    required this.isPaid,
    required this.isBusy,
    required this.onPressed,
  });

  final bool isPaid;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isPaid) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          onPressed: isBusy ? null : onPressed,
          icon: const Icon(Icons.undo_rounded),
          label: const Text('Cofnij opłacenie'),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        onPressed: isBusy ? null : onPressed,
        icon: const Icon(Icons.check_circle_outline_rounded),
        label: const Text('Oznacz jako opłacone'),
      ),
    );
  }
}

class _HistorySectionHeader extends StatelessWidget {
  const _HistorySectionHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          'Historia miesięcy',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '($count)',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HistoryMonthTile extends StatelessWidget {
  const _HistoryMonthTile({
    required this.month,
    required this.isCurrentMonth,
    required this.onTap,
  });

  final KttMonth month;
  final bool isCurrentMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final amountPayable = KttRepository.calculateAmountPayable(
      basePricePln: month.basePricePln,
      checkIns: month.checkIns,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            formatKttMonthLabel(month.yearMonth),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrentMonth) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Bieżący',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Baza: ${month.basePricePln} zł • ${formatCheckInsCount(month.checkIns)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$amountPayable zł',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: month.isPaid
                          ? _paidAccentColor
                          : colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    month.isPaid ? 'Opłacone' : 'Nieopłacone',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: month.isPaid
                          ? _paidAccentColor
                          : colorScheme.onSurfaceVariant,
                      fontWeight: month.isPaid
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryBottomBar extends StatelessWidget {
  const _SummaryBottomBar({required this.month, required this.amountPayable});

  final KttMonth month;
  final int amountPayable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalDiscount = KttRepository.calculateDiscount(
      basePricePln: month.basePricePln,
      checkIns: month.checkIns,
    );
    final amountText = month.isPaid ? '0 zł (Opłacone)' : '$amountPayable zł';
    final amountColor = month.isPaid || amountPayable == 0
        ? _paidAccentColor
        : colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Do zapłaty:',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!month.isPaid && totalDiscount > 0)
                Text(
                  '${month.basePricePln} zł − $totalDiscount zł',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              amountText,
              textAlign: TextAlign.end,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: amountColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthDetailSheet extends StatelessWidget {
  const _MonthDetailSheet({
    required this.month,
    required this.isCurrentMonth,
    required this.onTogglePaid,
  });

  final KttMonth month;
  final bool isCurrentMonth;
  final VoidCallback onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final amountPayable = KttRepository.calculateAmountPayable(
      basePricePln: month.basePricePln,
      checkIns: month.checkIns,
    );
    final totalDiscount = KttRepository.calculateDiscount(
      basePricePln: month.basePricePln,
      checkIns: month.checkIns,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatKttMonthLabel(month.yearMonth),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StatusBadge(
                  isPaid: month.isPaid,
                  isCovered: !month.isPaid && amountPayable == 0,
                ),
              ],
            ),
            if (isCurrentMonth) ...[
              const SizedBox(height: 4),
              Text(
                'Bieżący miesiąc',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            _DetailRow(label: 'Cena bazowa', value: '${month.basePricePln} zł'),
            _DetailRow(
              label: 'Wejścia MultiSport',
              value: formatCheckInsCount(month.checkIns),
            ),
            _DetailRow(
              label: 'Zniżka',
              value: totalDiscount > 0 ? '-$totalDiscount zł' : '0 zł',
            ),
            const Divider(height: 24),
            _DetailRow(
              label: 'Wyliczona kwota',
              value: '$amountPayable zł',
              emphasize: true,
              valueColor: month.isPaid ? _paidAccentColor : null,
            ),
            if (month.paidAt case final paidAt?) ...[
              const SizedBox(height: 6),
              _DetailRow(label: 'Data opłacenia', value: formatKttDate(paidAt)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: month.isPaid
                  ? OutlinedButton.icon(
                      onPressed: onTogglePaid,
                      icon: const Icon(Icons.undo_rounded),
                      label: const Text('Cofnij opłacenie'),
                    )
                  : FilledButton.icon(
                      onPressed: onTogglePaid,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Oznacz jako opłacone'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: emphasize
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
          Text(
            value,
            style: emphasize
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
          ),
        ],
      ),
    );
  }
}

class _BasePriceDialog extends StatefulWidget {
  const _BasePriceDialog({required this.initialPrice});

  final int initialPrice;

  @override
  State<_BasePriceDialog> createState() => _BasePriceDialogState();
}

class _BasePriceDialogState extends State<_BasePriceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialPrice.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? raw) {
    final value = int.tryParse(raw?.trim() ?? '');
    if (value == null ||
        value < KttRepository.minBasePricePln ||
        value > KttRepository.maxBasePricePln) {
      return 'Wpisz kwotę od ${KttRepository.minBasePricePln} do ${KttRepository.maxBasePricePln} zł';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null) return;
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cena bazowa'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Kwota miesięczna (zł)',
            helperText:
                'Zakres: ${KttRepository.minBasePricePln}–${KttRepository.maxBasePricePln} zł',
            suffixText: 'zł',
          ),
          validator: _validate,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Zapisz')),
      ],
    );
  }
}
