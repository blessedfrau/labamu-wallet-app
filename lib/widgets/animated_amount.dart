import 'package:flutter/material.dart';
import 'package:labamu_test/helper/app_colors.dart';


class AnimatedAmount extends StatefulWidget {
  final double amount;
  final Color color;
  final double fontSize;
  final bool bold;

  const AnimatedAmount({
    super.key,
    required this.amount,
    this.color = AppColors.textPrimary,
    required this.fontSize,
    this.bold = false,
  });

  @override
  State<AnimatedAmount> createState() => _AnimatedAmountState();
}

class _AnimatedAmountState extends State<AnimatedAmount>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  double _prev = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _anim = Tween<double>(begin: 0, end: widget.amount).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedAmount old) {
    super.didUpdateWidget(old);
    if (old.amount != widget.amount) {
      _prev = old.amount;
      _anim = Tween<double>(begin: _prev, end: widget.amount).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
      );
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Text(
        '\$${_anim.value.toStringAsFixed(2)}',
        style: TextStyle(
          color: widget.color,
          fontSize: widget.fontSize,
          fontWeight: widget.bold ? FontWeight.w700 : FontWeight.w500,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}