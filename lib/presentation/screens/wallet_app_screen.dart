import 'package:flutter/material.dart';
import 'package:labamu_test/helper/app_colors.dart';
import 'package:labamu_test/models/transactions.dart';
import 'package:labamu_test/widgets/add_transaction_sheet.dart';
import 'package:labamu_test/widgets/summary_card.dart';
import 'package:labamu_test/widgets/transaction_tile.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  //save dilocal dulu
  final List<Transaction> _transactions = [
    Transaction(title: 'Freelance Project', amount: 1200.00, type: TxType.income),
    Transaction(title: 'Grocery Shopping',  amount: 85.50,   type: TxType.expense),
    Transaction(title: 'Salary',            amount: 3500.00, type: TxType.income),
    Transaction(title: 'Netflix',           amount: 15.99,   type: TxType.expense),
    Transaction(title: 'Side Gig',          amount: 320.00,  type: TxType.income),
    Transaction(title: 'Electricity Bill',  amount: 92.40,   type: TxType.expense),
  ];

  late final AnimationController _summaryCtrl;
  late final Animation<double>   _summaryAnim;

  @override
  void initState() {
    super.initState();
    _summaryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _summaryAnim = CurvedAnimation(
      parent: _summaryCtrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _summaryCtrl.dispose();
    super.dispose();
  }

  // ── Computed ────────────────────────────────────────────────────────────────

  double get _totalIncome => _transactions
      .where((t) => t.type == TxType.income)
      .fold(0, (s, t) => s + t.amount);

  double get _totalExpense => _transactions
      .where((t) => t.type == TxType.expense)
      .fold(0, (s, t) => s + t.amount);

  double get _balance => _totalIncome - _totalExpense;

  // ── Actions ─────────────────────────────────────────────────────────────────

  void _addTransaction(String title, double amount, TxType type) {
    setState(() {
      _transactions.insert(0, Transaction(title: title, amount: amount, type: type));
    });
    _summaryCtrl.forward(from: 0);
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(onAdd: _addTransaction),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Header(count: _transactions.length),
            Expanded(
              child: _Body(
                summaryAnim: _summaryAnim,
                balance: _balance,
                income: _totalIncome,
                expense: _totalExpense,
                transactions: _transactions,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _AddButton(onTap: _openAddSheet),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ── Private sub-widgets ───────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int count;
  const _Header({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Wallet',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count transactions',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Icon(Icons.notifications_outlined,
                color: AppColors.textSecondary, size: 20),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final Animation<double> summaryAnim;
  final double balance, income, expense;
  final List<Transaction> transactions;

  const _Body({
    required this.summaryAnim,
    required this.balance,
    required this.income,
    required this.expense,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: summaryAnim,
            builder: (_, child) => Opacity(
              opacity: summaryAnim.value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - summaryAnim.value)),
                child: child,
              ),
            ),
            child: SummaryCard(
              balance: balance,
              income: income,
              expense: expense,
            ),
          ),
          const SizedBox(height: 28),
          const _SectionHeader(),
          const SizedBox(height: 12),
          ...transactions.asMap().entries.map(
                (e) => TransactionTile(tx: e.value, index: e.key),
              ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Transactions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        Text(
          'Recent',
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4F8EF7), Color(0xFF6B5CF7)],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              'Add Transaction',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}