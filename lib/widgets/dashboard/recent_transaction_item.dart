import 'package:flutter/material.dart';
import 'package:pocket_khata/core/constants/app_color.dart';

class RecentTransactionItem extends StatelessWidget {
  final String title;
  final String date;
  final int amount;
  final String currency;
  final IconData icon;
  final bool isIncome;

  const RecentTransactionItem({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    this.currency = 'PKR',
    required this.icon,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final Color amountColor = isIncome ? AppColors.income : AppColors.expense;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: isIncome
                ? AppColors.incomeLight
                : AppColors.expenseLight,
            child: Icon(icon, color: amountColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '-'} $currency ${(amount / 100).toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }
}
