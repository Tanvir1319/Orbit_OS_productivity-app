import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../../../core/widgets/folder_customization_dialog.dart';
import '../../data/models/transaction_model.dart';
import '../cubit/money_cubit.dart';

/// Full functional Money Management screen matching the LifeOS Money Management design.
class MoneyManagementPage extends StatelessWidget {
  const MoneyManagementPage({super.key});

  static const _defaultTxTypes = [
    'Income',
    'Expense',
    'Loan Taken',
    'Loan Given',
  ];
  static const _defaultCategories = [
    'Income',
    'Housing',
    'Food & Dining',
    'Transport',
    'Shopping',
    'Utilities',
    'Loans Taken',
    'Loans Given',
    'Others',
  ];

  static const _defaultCurrencies = ['৳', '\$', '€', '£', '₹'];

  static String _fmtMoney(double v, {String symbol = '৳'}) {
    final abs = v.abs();
    final str = abs.toStringAsFixed(abs == abs.roundToDouble() ? 0 : 2);
    return '${v < 0 ? '-' : ''}$symbol$str';
  }

  Future<String?> _promptCustomText(BuildContext context, String title) async {
    final ctrl = TextEditingController();
    final val = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: 'Enter $title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (val != null && val.isNotEmpty) ? val : null;
  }

  Future<void> _showAddTransactionDialog(
    BuildContext context,
    MoneyState state,
  ) async {
    final cubit = context.read<MoneyCubit>();
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final txTypes = List<String>.from(_defaultTxTypes);
    final categories = List<String>.from(_defaultCategories);
    final currencies = List<String>.from(_defaultCurrencies);
    String selectedType = 'Expense';
    String selectedCategory = 'Food & Dining';
    String selectedCurrency = state.displayCurrency;
    if (!currencies.contains(selectedCurrency)) {
      currencies.add(selectedCurrency);
    }
    DateTime selectedDate = DateTime.now();
    int selectedColor = FolderVisuals.colors.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Transaction'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Type / Tag',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...txTypes.map((t) {
                        final active = selectedType == t;
                        return ChoiceChip(
                          label: Text(t, style: const TextStyle(fontSize: 12)),
                          selected: active,
                          selectedColor: AppColors.primarySoftTint,
                          onSelected: (_) {
                            setState(() {
                              selectedType = t;
                              if (t == 'Income') selectedCategory = 'Income';
                              if (t == 'Loan Taken') {
                                selectedCategory = 'Loans Taken';
                              }
                              if (t == 'Loan Given') {
                                selectedCategory = 'Loans Given';
                              }
                            });
                          },
                        );
                      }),
                      ActionChip(
                        avatar: const Icon(Icons.add_rounded, size: 15),
                        label: const Text('Custom Tag',
                            style: TextStyle(fontSize: 12)),
                        onPressed: () async {
                          final custom =
                              await _promptCustomText(ctx, 'Custom Tag');
                          if (custom != null) {
                            setState(() {
                              if (!txTypes.contains(custom)) {
                                txTypes.add(custom);
                              }
                              selectedType = custom;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Description *',
                      hintText: 'e.g. Salary Credit, Rent Payment, Groceries',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      SizedBox(
                        width: 112,
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedCurrency,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Currency'),
                          items: [
                            ...currencies.map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ),
                            ),
                            const DropdownMenuItem(
                              value: '__custom_curr__',
                              child: Text(
                                '+ Custom',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) async {
                            if (v == '__custom_curr__') {
                              final custom = await _promptCustomText(
                                ctx,
                                'Currency Symbol (e.g. AED, ¥)',
                              );
                              if (custom != null) {
                                setState(() {
                                  if (!currencies.contains(custom)) {
                                    currencies.add(custom);
                                  }
                                  selectedCurrency = custom;
                                });
                              }
                            } else if (v != null) {
                              setState(() => selectedCurrency = v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Amount *',
                            prefixText: '$selectedCurrency ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                          items: [
                            ...categories.map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(
                                  c,
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const DropdownMenuItem(
                              value: '__custom_cat__',
                              child: Text(
                                '+ Custom Category...',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) async {
                            if (v == '__custom_cat__') {
                              final custom = await _promptCustomText(
                                ctx,
                                'Custom Category',
                              );
                              if (custom != null) {
                                setState(() {
                                  if (!categories.contains(custom)) {
                                    categories.add(custom);
                                  }
                                  selectedCategory = custom;
                                });
                              }
                            } else if (v != null) {
                              setState(() => selectedCategory = v);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) setState(() => selectedDate = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon:
                            Icon(Icons.calendar_today_outlined, size: 16),
                      ),
                      child: Text(DateFormatters.mediumDate(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Chart & Category Color',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FolderVisuals.colors.map((c) {
                      final active = selectedColor == c;
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => selectedColor = c),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(
                                    color: AppColors.textPrimaryLight,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: active
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 14,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text.trim());
                if (descCtrl.text.trim().isEmpty ||
                    amount == null ||
                    amount <= 0) {
                  return;
                }
                await cubit.addTransaction(
                  TransactionModel(
                    id: const Uuid().v4(),
                    description: descCtrl.text.trim(),
                    amount: amount,
                    type: selectedType,
                    category: selectedCategory,
                    date: selectedDate,
                    colorValue: selectedColor,
                    currencySymbol: selectedCurrency,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save Transaction'),
            ),
          ],
        ),
      ),
    );
    descCtrl.dispose();
    amountCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MoneyCubit, MoneyState>(
      builder: (context, state) {
        final cubit = context.read<MoneyCubit>();
        return BaseFeatureScaffold(
          title: 'Money Management',
          subtitle: 'Track income, expenses, savings, loans and balances.',
          primaryActionLabel: 'Add Transaction',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: () => _showAddTransactionDialog(context, state),
          headerExtras: [
            // Display Currency Switcher (Taka / Dollar / Euro / Pound / Rupee / Custom)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _defaultCurrencies.contains(state.displayCurrency)
                      ? state.displayCurrency
                      : _defaultCurrencies.first,
                  items: _defaultCurrencies
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(
                            c == '৳'
                                ? '৳ Taka'
                                : c == '\$'
                                    ? '\$ USD'
                                    : c,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) cubit.setDisplayCurrency(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Monthly | Weekly Period Mode Toggle
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['Monthly', 'Weekly'].map((mode) {
                  final active = state.periodMode == mode;
                  return InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => cubit.setPeriodMode(mode),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primarySoftTint
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        mode,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w500,
                          color: active
                              ? AppColors.primary
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => cubit.shiftPeriod(-1),
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                  ),
                  Text(
                    state.periodMode == 'Weekly'
                        ? DateFormatters.weekRange(state.selectedDate)
                        : DateFormatters.monthYear(state.selectedDate),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => cubit.shiftPeriod(1),
                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ],
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    MoneyState state,
    MoneyCubit cubit,
  ) {
    final sym = state.displayCurrency;
    final kpis = [
      _MoneyKpiCard(
        label: 'Total Income',
        value: _fmtMoney(state.totalIncome, symbol: sym),
        icon: Icons.south_west_rounded,
        color: AppColors.primary,
      ),
      _MoneyKpiCard(
        label: 'Total Expenses',
        value: _fmtMoney(state.totalExpenses, symbol: sym),
        icon: Icons.north_east_rounded,
        color: AppColors.error,
      ),
      _MoneyKpiCard(
        label: 'Savings',
        value: _fmtMoney(state.savings, symbol: sym),
        icon: Icons.savings_outlined,
        color: AppColors.info,
      ),
      _MoneyKpiCard(
        label: 'Loans Taken',
        value: _fmtMoney(state.loansTaken, symbol: sym),
        icon: Icons.add_circle_outline_rounded,
        color: AppColors.purple,
      ),
      _MoneyKpiCard(
        label: 'Loans Given',
        value: _fmtMoney(state.loansGiven, symbol: sym),
        icon: Icons.volunteer_activism_outlined,
        color: AppColors.warning,
      ),
      _MoneyKpiCard(
        label: 'Outstanding Balance',
        value: _fmtMoney(state.outstandingBalance, symbol: sym),
        icon: Icons.account_balance_outlined,
        color: AppColors.textPrimaryLight,
      ),
    ];

    final kpiCols = context.isDesktop
        ? 6
        : context.isTablet
            ? 3
            : 2;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 6-Card KPI Strip
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kpis.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: kpiCols,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 98,
            ),
            itemBuilder: (_, i) => kpis[i],
          ),
          const SizedBox(height: 16),

          // Charts Row: Income vs Expenses | Expenses by Category
          if (context.isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: _IncomeVsExpenseChart(state: state),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 5,
                  child: _ExpensesByCategoryCard(state: state),
                ),
              ],
            )
          else
            Column(
              children: [
                _IncomeVsExpenseChart(state: state),
                const SizedBox(height: 14),
                _ExpensesByCategoryCard(state: state),
              ],
            ),
          const SizedBox(height: 16),

          // Filter Chips + Recent Transactions Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        children: state.availableTypes.map((t) {
                          final active = state.typeFilter == t;
                          return ChoiceChip(
                            label: Text(t, style: const TextStyle(fontSize: 11.5)),
                            selected: active,
                            selectedColor: AppColors.primarySoftTint,
                            onSelected: (_) => cubit.setTypeFilter(t),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  if (state.filteredTransactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Text(
                          'No transactions recorded for this period yet. Click "+ Add Transaction" to begin.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    if (!context.isMobile)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 96,
                              child: Text(
                                'Date',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(
                                'Category',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 82,
                              child: Text(
                                'Type',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: Text(
                                'Amount',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            SizedBox(width: 40),
                          ],
                        ),
                      ),
                    if (!context.isMobile) const Divider(height: 1),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.filteredTransactions.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final tx = state.filteredTransactions[index];
                        final isPositive =
                            tx.type == 'Income' || tx.type == 'Loan Taken';
                        final amtColor = Color(tx.colorValue);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              if (!context.isMobile)
                                SizedBox(
                                  width: 96,
                                  child: Text(
                                    DateFormatters.mediumDate(tx.date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  tx.description,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (!context.isMobile) ...[
                                SizedBox(
                                  width: 110,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: amtColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        tx.category,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: amtColor,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 82,
                                  child: Text(
                                    tx.type,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              SizedBox(
                                width: 90,
                                child: Text(
                                  '${isPositive ? '+' : '-'}${_fmtMoney(tx.amount, symbol: tx.currencySymbol)}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: amtColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete transaction',
                                onPressed: () => cubit.deleteTransaction(tx.id),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _MoneyKpiCard extends StatelessWidget {
  const _MoneyKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomeVsExpenseChart extends StatelessWidget {
  const _IncomeVsExpenseChart({required this.state});

  final MoneyState state;

  @override
  Widget build(BuildContext context) {
    final anchor = state.selectedDate;
    final months = List.generate(
      6,
      (i) => DateTime(anchor.year, anchor.month - 5 + i, 1),
    );
    double maxVal = 100;
    final groups = <BarChartGroupData>[];
    for (int i = 0; i < months.length; i++) {
      final m = months[i];
      final inc = state.allTransactions
          .where((t) =>
              t.type == 'Income' &&
              t.date.year == m.year &&
              t.date.month == m.month)
          .fold<double>(0, (s, t) => s + t.amount);
      final exp = state.allTransactions
          .where((t) =>
              t.type == 'Expense' &&
              t.date.year == m.year &&
              t.date.month == m.month)
          .fold<double>(0, (s, t) => s + t.amount);
      if (inc > maxVal) maxVal = inc;
      if (exp > maxVal) maxVal = exp;
      groups.add(
        BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: [
            BarChartRodData(
              toY: inc,
              color: AppColors.primary,
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
            BarChartRodData(
              toY: exp,
              color: AppColors.error,
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Income vs Expenses',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  maxY: maxVal * 1.2,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          final idx = val.toInt();
                          if (idx < 0 || idx >= months.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              DateFormatters.shortMonthYear(months[idx])
                                  .split(' ')
                                  .first,
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: groups,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.circle, size: 8, color: AppColors.primary),
                SizedBox(width: 5),
                Text('Income', style: TextStyle(fontSize: 11.5)),
                SizedBox(width: 16),
                Icon(Icons.circle, size: 8, color: AppColors.error),
                SizedBox(width: 5),
                Text('Expenses', style: TextStyle(fontSize: 11.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpensesByCategoryCard extends StatelessWidget {
  const _ExpensesByCategoryCard({required this.state});

  final MoneyState state;

  @override
  Widget build(BuildContext context) {
    final byCat = state.expensesByCategory.entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));
    final total = state.totalExpenses;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expenses by Category',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: byCat.isEmpty
                  ? const Center(
                      child: Text(
                        'No expenses in this period',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PieChart(
                                PieChartData(
                                  centerSpaceRadius: 44,
                                  sectionsSpace: 2,
                                  sections: [
                                    for (int i = 0; i < byCat.length; i++)
                                      PieChartSectionData(
                                        value: byCat[i].value.total,
                                        color: Color(byCat[i].value.colorValue),
                                        radius: 26,
                                        showTitle: false,
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Total Expenses',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                  Text(
                                    '${state.displayCurrency}${total.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (int i = 0;
                                  i < byCat.length && i < 6;
                                  i++)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: Color(
                                              byCat[i].value.colorValue),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          byCat[i].key,
                                          style: const TextStyle(fontSize: 11.5),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        '${total == 0 ? 0 : ((byCat[i].value.total / total) * 100).round()}%',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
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
}
