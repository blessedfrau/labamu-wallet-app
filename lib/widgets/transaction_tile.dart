import 'package:flutter/material.dart';
import 'package:labamu_test/helper/app_colors.dart';
import 'package:labamu_test/models/transactions.dart';


class TransactionTile extends StatefulWidget {
  final Transaction tx;
  final int index;

  const TransactionTile({
    super.key,
    required this.tx,
    required this.index,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  static const _iconMap = <String, IconData>{
    'salary':   Icons.account_balance_wallet_rounded,
    'freelance': Icons.laptop_mac_rounded,
    'grocery':  Icons.shopping_bag_rounded,
    'netflix':  Icons.play_circle_rounded,
    'bill':     Icons.bolt_rounded,
    'gig':      Icons.handyman_rounded,
  };

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + widget.index * 40),
    )..forward();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  IconData _resolveIcon() {
    final lower = widget.tx.title.toLowerCase();
    for (final entry in _iconMap.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return widget.tx.type == TxType.income
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h    = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m    = d.minute.toString().padLeft(2, '0');
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '${months[d.month - 1]} ${d.day} · $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.tx.type == TxType.income;
    final color    = isIncome ? AppColors.income : AppColors.expense;

    return FadeTransition(
      opacity: _anim,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(_anim),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_resolveIcon(), color: color, size: 20),
              ),
              const SizedBox(width: 14),

              // Title + date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.tx.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatDate(widget.tx.date),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Amount
              Text(
                '${isIncome ? '+' : '-'}\$${widget.tx.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}