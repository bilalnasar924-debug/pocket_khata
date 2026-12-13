import 'package:pocket_khata/models/transaction_model.dart';

class DashboardModel {
  final int totalIncome;
  final int totalExpenses;
  final int openingBalance;
  final int totalLent;
  final int totalBorrowed;
  final int repaymentsReceived;
  final int repaymentsPaid;
  final int currentBalance;
  final List<TransactionModel> recentTransactions;

  DashboardModel({
    required this.totalIncome,
    required this.totalExpenses,
    required this.openingBalance,
    required this.totalLent,
    required this.totalBorrowed,
    required this.repaymentsReceived,
    required this.repaymentsPaid,
    required this.currentBalance,
    required this.recentTransactions,
  });
}
