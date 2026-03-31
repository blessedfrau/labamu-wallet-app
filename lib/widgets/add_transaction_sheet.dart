import 'package:flutter/material.dart';
import 'package:labamu_test/helper/app_colors.dart';
import 'package:labamu_test/models/transactions.dart';

class AddTransactionSheet extends StatefulWidget {
  final void Function(String title, double amount, TxType type) onAdd;

  const AddTransactionSheet({super.key, required this.onAdd});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _titleCtrl  = TextEditingController();
  final _amountCtrl = TextEditingController();
  TxType _type      = TxType.income;
  String? _titleError;
  String? _amountError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    bool ok = true;
    setState(() {
      _titleError  = null;
      _amountError = null;

      if (_titleCtrl.text.trim().isEmpty) {
        _titleError = 'Title is required';
        ok = false;
      } else if (_titleCtrl.text.trim().length < 2) {
        _titleError = 'Title is too short';
        ok = false;
      }

      final parsed = double.tryParse(_amountCtrl.text.trim());
      if (_amountCtrl.text.trim().isEmpty) {
        _amountError = 'Amount is required';
        ok = false;
      } else if (parsed == null || parsed <= 0) {
        _amountError = 'Enter a valid positive amount';
        ok = false;
      }
    });
    return ok;
  }

  void _submit() {
    if (!_validate()) return;
    widget.onAdd(
      _titleCtrl.text.trim(),
      double.parse(_amountCtrl.text.trim()),
      _type,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DragHandle(),
          const Text(
            'New Transaction',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 20),
          _TypeSelector(
            selected: _type,
            onChanged: (t) => setState(() => _type = t),
          ),
          const SizedBox(height: 16),
          _InputField(
            controller: _titleCtrl,
            label: 'Title',
            hint: 'e.g. Freelance Project',
            error: _titleError,
            onChanged: (_) => setState(() => _titleError = null),
          ),
          const SizedBox(height: 12),
          _InputField(
            controller: _amountCtrl,
            label: 'Amount',
            hint: '0.00',
            error: _amountError,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            prefix: const Text(
              '\$ ',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            onChanged: (_) => setState(() => _amountError = null),
          ),
          const SizedBox(height: 24),
          _SubmitButton(type: _type, onTap: _submit),
        ],
      ),
    );
  }
}

// ── Sub-widgets (sheet-private) ───────────────────────────────────────────────

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 20),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.cardBorder,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final TxType selected;
  final ValueChanged<TxType> onChanged;

  const _TypeSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _TypeTab(
            label: 'Income',
            type: TxType.income,
            selected: selected == TxType.income,
            color: AppColors.income,
            onTap: () => onChanged(TxType.income),
          ),
          _TypeTab(
            label: 'Expense',
            type: TxType.expense,
            selected: selected == TxType.expense,
            color: AppColors.expense,
            onTap: () => onChanged(TxType.expense),
          ),
        ],
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final TxType type;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.type,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: selected ? Border.all(color: color.withOpacity(0.4)) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? color : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? error;
  final TextInputType? keyboardType;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.error,
    this.keyboardType,
    this.prefix,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppColors.textSecondary, fontSize: 16),
            prefix: prefix,
            filled: true,
            fillColor: AppColors.inputFill,
            errorText: error,
            errorStyle:
                const TextStyle(color: AppColors.expense, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.accent.withOpacity(0.5),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.expense, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.expense, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final TxType type;
  final VoidCallback onTap;

  const _SubmitButton({required this.type, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = type == TxType.income ? AppColors.income : AppColors.expense;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Text(
          'Add ${type == TxType.income ? 'Income' : 'Expense'}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}