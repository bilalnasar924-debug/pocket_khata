
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/category_model.dart';
import 'package:pocket_khata/models/repayment_model.dart';
import 'package:pocket_khata/models/transaction_model.dart';
import 'package:pocket_khata/models/udhaar_model.dart';
import 'package:pocket_khata/models/settings_model.dart';

class DatabaseTestRunner {
  static final db = DatabaseHelper.instance;

  static void check(bool condition, String message) {
    if (!condition) {
      throw Exception('TEST FAILED: $message');
    }
    print('PASS: $message');
  }

  static Future<void> runAllTests() async {
    print('\n========== DATABASE TESTS STARTED ==========\n');

    try {
      await testSettings();
      await testCategories();
      await testTransactions();
      await testUdhaarAndRepayments();

      print('\n========== ALL DATABASE TESTS PASSED ==========\n');
    } catch (e) {
      print('\n========== DATABASE TEST FAILED ==========');
      print(e);
    }
  }

  // 1. SETTINGS TESTS
  static Future<void> testSettings() async {
    print('\n--- SETTINGS TESTS ---');

    final original = await db.getSettings();

    try {
      // Retrieve settings
      final settings = await db.getSettings();

      check(
        settings.id == 1,
        'Retrieve settings with ID 1',
      );

      // Update settings
      final updatedSettings = SettingsModel(
        id: 1,
        openingBalance: 1000000,
        currency: 'PKR',
      );

      final rowsUpdated = await db.updateSettings(updatedSettings);

      check(
        rowsUpdated == 1,
        'Update existing settings',
      );

      // Verify update
      final result = await db.getSettings();

      check(
        result.openingBalance == 1000000,
        'Verify opening balance update',
      );

      check(
        result.currency == 'PKR',
        'Verify currency',
      );
    } finally {
      // Restore original settings
      await db.updateSettings(original);
    }

    print('Settings tests completed.');
  }

  // 2. CATEGORY TESTS
  static Future<void> testCategories() async {
    print('\n--- CATEGORY TESTS ---');

    // Insert category
    final category = CategoryModel(
      name: 'Test Category',
      type: 'expense',
    );

    final categoryId = await db.insertCategory(category);

    check(
      categoryId > 0,
      'Insert category',
    );

    // Retrieve categories
    final categories = await db.getCategories(type: 'expense');

    check(
      categories.any((e) => e.id == categoryId),
      'Retrieve inserted category',
    );

    // Update category
    final updatedCategory = CategoryModel(
      id: categoryId,
      name: 'Updated Test Category',
      type: 'expense',
    );

    final updatedRows = await db.updateCategory(updatedCategory);

    check(
      updatedRows == 1,
      'Update category',
    );

    final updatedCategories = await db.getCategories(type: 'expense');

    check(
      updatedCategories.any(
        (e) => e.id == categoryId &&
            e.name == 'Updated Test Category',
      ),
      'Verify category update',
    );

    // Soft delete
    final deletedRows = await db.deleteCategory(categoryId);

    check(
      deletedRows == 1,
      'Soft delete category',
    );

    final remainingCategories = await db.getCategories(type: 'expense');

    check(
      !remainingCategories.any((e) => e.id == categoryId),
      'Deleted category excluded from category list',
    );

    print('Category tests completed.');
  }

  // 3. TRANSACTION TESTS
  static Future<void> testTransactions() async {
    print('\n--- TRANSACTION TESTS ---');

    // Create a category for this transaction
    final categoryId = await db.insertCategory(
      CategoryModel(
        name: 'Transaction Test Category',
        type: 'expense',
      ),
    );

    // Insert transaction
    final transaction = TransactionModel(
      type: 'expense',
      categoryId: categoryId,
      amount: 50000,
      description: 'Test transaction',
      date: DateTime.now().toIso8601String(),
    );

    final transactionId = await db.insertTransaction(transaction);

    check(
      transactionId > 0,
      'Insert transaction',
    );

    // Retrieve by type and category
    final transactions = await db.getTransactions(
      type: 'expense',
      categoryId: categoryId,
    );

    check(
      transactions.any((e) => e.id == transactionId),
      'Retrieve transaction using filters',
    );

    // Update transaction
    final updatedTransaction = TransactionModel(
      id: transactionId,
      type: 'expense',
      categoryId: categoryId,
      amount: 60000,
      description: 'Updated test transaction',
      date: transaction.date,
    );

    final updatedRows = await db.updateTransaction(updatedTransaction);

    check(
      updatedRows == 1,
      'Update transaction',
    );

    final updatedTransactions = await db.getTransactions(
      categoryId: categoryId,
    );

    check(
      updatedTransactions.any(
        (e) => e.id == transactionId && e.amount == 60000,
      ),
      'Verify transaction update',
    );

    // Delete transaction
    final deletedRows = await db.deleteTransaction(transactionId);

    check(
      deletedRows == 1,
      'Delete transaction',
    );

    final remainingTransactions = await db.getTransactions(
      categoryId: categoryId,
    );

    check(
      !remainingTransactions.any((e) => e.id == transactionId),
      'Verify transaction deletion',
    );

    // Clean up test category
    await db.deleteCategory(categoryId);

    print('Transaction tests completed.');
  }

  // 4. UDHAAR AND REPAYMENT TESTS
  static Future<void> testUdhaarAndRepayments() async {
    print('\n--- UDHAAR AND REPAYMENT TESTS ---');

    // Insert Udhaar
    final udhaar = UdhaarModel(
      personName: 'Test Person',
      type: 'lent',
      amount: 500000,
      date: DateTime.now().toIso8601String(),
      description: 'Test Udhaar',
    );

    final udhaarId = await db.insertUdhaar(udhaar);

    check(
      udhaarId > 0,
      'Insert Udhaar',
    );

    // Retrieve Udhaar by ID
    final retrievedUdhaar = await db.getUdhaarById(udhaarId);

    check(
      retrievedUdhaar != null &&
          retrievedUdhaar.personName == 'Test Person',
      'Retrieve Udhaar by ID',
    );

    // Retrieve Udhaar by type
    final udhaars = await db.getUdhaars(type: 'lent');

    check(
      udhaars.any((e) => e.id == udhaarId),
      'Retrieve Udhaar by type',
    );

    // Update Udhaar
    final updatedUdhaar = UdhaarModel(
      id: udhaarId,
      personName: 'Updated Test Person',
      type: 'lent',
      amount: 500000,
      date: udhaar.date,
      description: 'Updated description',
    );

    final updatedRows = await db.updateUdhaar(updatedUdhaar);

    check(
      updatedRows == 1,
      'Update Udhaar',
    );

    // Add partial repayment: Rs. 2,000
    await db.addRepayment(
      RepaymentModel(
        udhaarId: udhaarId,
        amount: 200000,
        date: DateTime.now().toIso8601String(),
        description: 'Partial repayment',
      ),
    );

    final remainingAfterFirst = await db.getRemainingUdhaar(udhaarId);

    check(
      remainingAfterFirst == 300000,
      'Calculate remaining Udhaar after partial repayment',
    );

    // Check total repayments
    final totalAfterFirst = await db.getTotalRepayments(udhaarId);

    check(
      totalAfterFirst == 200000,
      'Calculate total repayments',
    );

    // Check repayment history
    final repaymentHistory = await db.getRepaymentsByUdhaarId(udhaarId);

    check(
      repaymentHistory.length == 1,
      'Retrieve repayment history',
    );

    // Check whether another repayment can be added
    final canRepay = await db.canAddRepayment(udhaarId, 300000);

    check(
      canRepay,
      'Allow valid repayment amount',
    );

    // Complete remaining repayment: Rs. 3,000
    await db.addRepayment(
      RepaymentModel(
        udhaarId: udhaarId,
        amount: 300000,
        date: DateTime.now().toIso8601String(),
        description: 'Final repayment',
      ),
    );

    final remainingAfterFull = await db.getRemainingUdhaar(udhaarId);

    check(
      remainingAfterFull == 0,
      'Remaining Udhaar becomes zero',
    );

    // Verify settled status
    final settledUdhaar = await db.getUdhaarById(udhaarId);

    check(
      settledUdhaar != null && settledUdhaar.isSettled,
      'Mark Udhaar as settled',
    );

    // Verify repayment history
    final allRepayments = await db.getRepaymentsByUdhaarId(udhaarId);

    check(
      allRepayments.length == 2,
      'Store both repayments in history',
    );

    final finalTotal = await db.getTotalRepayments(udhaarId);

    check(
      finalTotal == 500000,
      'Verify total repayment amount',
    );

    // Test overpayment rejection on another Udhaar
    final secondUdhaarId = await db.insertUdhaar(
      UdhaarModel(
        personName: 'Overpayment Test',
        type: 'borrowed',
        amount: 100000,
        date: DateTime.now().toIso8601String(),
      ),
    );

    bool overpaymentRejected = false;

    try {
      await db.addRepayment(
        RepaymentModel(
          udhaarId: secondUdhaarId,
          amount: 100001,
          date: DateTime.now().toIso8601String(),
        ),
      );
    } catch (e) {
      overpaymentRejected = true;
    }

    check(
      overpaymentRejected,
      'Reject repayment greater than remaining Udhaar',
    );

    final rejectedRepayments =
        await db.getRepaymentsByUdhaarId(secondUdhaarId);

    check(
      rejectedRepayments.isEmpty,
      'Do not insert rejected repayment',
    );

    print('Udhaar and repayment tests completed.');
  }
}
