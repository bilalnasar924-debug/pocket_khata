import 'package:pocket_khata/models/category_model.dart';
import 'package:pocket_khata/models/dashboard_model.dart';
import 'package:pocket_khata/models/repayment_model.dart';
import 'package:pocket_khata/models/settings_model.dart';
import 'package:pocket_khata/models/transaction_model.dart';
import 'package:pocket_khata/models/udhaar_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final String directory = await getDatabasesPath();
    final String path = join(directory, 'pocket_khata.db');

    _database = await openDatabase(
      path,
      version: 2,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
            is_default INTEGER NOT NULL DEFAULT 1,
            is_deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
            category_id INTEGER NOT NULL,
            amount INTEGER NOT NULL CHECK (amount > 0),
            description TEXT,
            date TEXT NOT NULL,
            FOREIGN KEY(category_id)
              REFERENCES categories(id) ON DELETE RESTRICT
          )
        ''');

        await db.execute('''
          CREATE TABLE udhaar(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            person_name TEXT NOT NULL,
            type TEXT NOT NULL CHECK (type IN ('lent', 'borrowed')),
            amount INTEGER NOT NULL CHECK (amount > 0),
            date TEXT NOT NULL,
            description TEXT,
            is_settled INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE repayments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            udhaar_id INTEGER NOT NULL,
            amount INTEGER NOT NULL CHECK (amount > 0),
            date TEXT NOT NULL,
            description TEXT,
            FOREIGN KEY(udhaar_id)
              REFERENCES udhaar(id) ON DELETE RESTRICT
          )
        ''');

        await db.execute('''
          CREATE TABLE settings(
            id INTEGER PRIMARY KEY CHECK (id = 1),
            opening_balance INTEGER NOT NULL DEFAULT 0,
            currency TEXT NOT NULL DEFAULT 'PKR'
          )
        ''');

        await insertDefaultCategories(db);
      },

      // Runs when upgrading an existing database.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final count =
              Sqflite.firstIntValue(
                await db.rawQuery('SELECT COUNT(*) FROM categories'),
              ) ??
              0;

          if (count == 0) {
            await insertDefaultCategories(db);
          }
        }
      },
    );

    return _database!;
  }

  // INSERT DEFAULT CATEGORIES
  Future<void> insertDefaultCategories(Database db) async {
    final List<CategoryModel> defaultCategories = [
      CategoryModel(name: 'Food', type: 'expense'),
      CategoryModel(name: 'Transport', type: 'expense'),
      CategoryModel(name: 'Groceries', type: 'expense'),
      CategoryModel(name: 'Rent', type: 'expense'),
      CategoryModel(name: 'Shopping', type: 'expense'),
      CategoryModel(name: 'Health', type: 'expense'),
      CategoryModel(name: 'Education', type: 'expense'),
      CategoryModel(name: 'Bills', type: 'expense'),
      CategoryModel(name: 'Salary', type: 'income'),
      CategoryModel(name: 'Freelancing', type: 'income'),
      CategoryModel(name: 'Business', type: 'income'),
      CategoryModel(name: 'Investment', type: 'income'),
      CategoryModel(name: 'Gift', type: 'income'),
      CategoryModel(name: 'Others', type: 'income'),
      CategoryModel(name: 'Others', type: 'expense'),
    ];

    for (final category in defaultCategories) {
      await db.insert('categories', {
        'name': category.name,
        'type': category.type,
      });
    }
  }

  // CATEGORY METHODS

  Future<List<CategoryModel>> getCategories({String? type}) async {
    final db = await database;

    final result = await db.query(
      'categories',
      where: type != null ? 'type = ? AND is_deleted = 0' : 'is_deleted = 0',
      whereArgs: type != null ? [type] : null,
    );

    return result.map((e) => CategoryModel.fromMap(e)).toList();
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;

    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;

    return await db.update(
      'categories',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // TRANSACTION METHODS

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<TransactionModel>> getTransactions({
    String? type,
    int? categoryId,
  }) async {
    final db = await database;

    List<String> conditions = [];
    List<dynamic> values = [];

    if (type != null) {
      conditions.add('type = ?');
      values.add(type);
    }

    if (categoryId != null) {
      conditions.add('category_id = ?');
      values.add(categoryId);
    }

    final result = await db.query(
      'transactions',
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: values.isNotEmpty ? values : null,
    );

    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await database;

    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;

    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // UDHAAR METHODS

  Future<int> insertUdhaar(UdhaarModel udhaar) async {
    final db = await database;
    return await db.insert('udhaar', udhaar.toMap());
  }

  Future<List<UdhaarModel>> getUdhaars({String? type}) async {
    final db = await database;

    final result = await db.query(
      'udhaar',
      where: type != null ? 'type = ?' : null,
      whereArgs: type != null ? [type] : null,
    );

    return result.map((e) => UdhaarModel.fromMap(e)).toList();
  }

  Future<int> updateUdhaar(UdhaarModel udhaar) async {
    final db = await database;

    return await db.update(
      'udhaar',
      udhaar.toMap(),
      where: 'id = ?',
      whereArgs: [udhaar.id],
    );
  }

  Future<UdhaarModel?> getUdhaarById(int id) async {
    final db = await database;

    final result = await db.query('udhaar', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) {
      return null;
    }

    return UdhaarModel.fromMap(result.first);
  }

  // GET ALL UDHAAR REMAINING BALANCES
  Future<Map<int, int>> getAllUdhaarRemainingAmounts() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT
      u.id,
      u.amount - COALESCE(SUM(r.amount), 0) AS remaining
    FROM udhaar u
    LEFT JOIN repayments r ON u.id = r.udhaar_id
    GROUP BY u.id, u.amount
  ''');

    final Map<int, int> balances = {};

    for (final row in result) {
      final id = (row['id'] as num).toInt();
      final remaining = (row['remaining'] as num).toInt();

      balances[id] = remaining < 0 ? 0 : remaining;
    }

    return balances;
  }

  // REPAYMENT METHODS

  Future<int> insertRepayment(RepaymentModel repayment) async {
    final db = await database;
    return await db.insert('repayments', repayment.toMap());
  }

  Future<List<RepaymentModel>> getRepaymentsByUdhaarId(int udhaarId) async {
    final db = await database;

    final result = await db.query(
      'repayments',
      where: 'udhaar_id = ?',
      whereArgs: [udhaarId],
    );

    return result.map((e) => RepaymentModel.fromMap(e)).toList();
  }

  Future<int> getTotalRepayments(int udhaarId) async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM repayments WHERE udhaar_id = ?',
      [udhaarId],
    );

    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as int;
    }

    return 0;
  }

  Future<int> getRemainingUdhaar(int udhaarId) async {
    final udhaar = await getUdhaarById(udhaarId);

    if (udhaar == null) {
      throw Exception('Udhaar not found');
    }

    final totalRepayments = await getTotalRepayments(udhaarId);

    return udhaar.amount - totalRepayments;
  }

  Future<bool> canAddRepayment(int udhaarId, int repaymentAmount) async {
    if (repaymentAmount <= 0) {
      return false;
    }

    final remainingUdhaar = await getRemainingUdhaar(udhaarId);

    return repaymentAmount <= remainingUdhaar;
  }

  Future<void> addRepayment(RepaymentModel repayment) async {
    final db = await database;

    await db.transaction((txn) async {
      if (repayment.amount <= 0) {
        throw Exception('Repayment amount must be greater than zero');
      }

      final udhaarResult = await txn.query(
        'udhaar',
        where: 'id = ?',
        whereArgs: [repayment.udhaarId],
      );

      if (udhaarResult.isEmpty) {
        throw Exception('Udhaar not found');
      }

      final udhaar = UdhaarModel.fromMap(udhaarResult.first);

      if (udhaar.isSettled) {
        throw Exception('This Udhaar is already settled');
      }

      final repaymentResult = await txn.rawQuery(
        '''
        SELECT COALESCE(SUM(amount), 0) AS total
        FROM repayments
        WHERE udhaar_id = ?
        ''',
        [repayment.udhaarId],
      );

      final int totalRepayments = repaymentResult.first['total'] as int;

      final int remainingUdhaar = udhaar.amount - totalRepayments;

      if (repayment.amount > remainingUdhaar) {
        throw Exception('Repayment amount exceeds remaining Udhaar amount');
      }

      await txn.insert('repayments', repayment.toMap());

      final int updatedRemaining = remainingUdhaar - repayment.amount;

      if (updatedRemaining == 0) {
        await txn.update(
          'udhaar',
          {'is_settled': 1},
          where: 'id = ?',
          whereArgs: [repayment.udhaarId],
        );
      }
    });
  }

  // MONTHLY REPORT METHODS

  Future<Map<String, dynamic>> getMonthlyReport(DateTime month) async {
    final db = await database;

    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 1);

    String formatDate(DateTime date) {
      return '${date.year}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    }

    final start = formatDate(startDate);
    final end = formatDate(endDate);

    // Income and expense totals for the selected month.
    final totalsResult = await db.rawQuery(
      '''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE date >= ? AND date < ?
      GROUP BY type
      ''',
      [start, end],
    );

    int totalIncome = 0;
    int totalExpenses = 0;

    for (final row in totalsResult) {
      final total = (row['total'] as num).toInt();

      if (row['type'] == 'income') {
        totalIncome = total;
      } else if (row['type'] == 'expense') {
        totalExpenses = total;
      }
    }

    // Expense totals grouped by category.
    final categoryResult = await db.rawQuery(
      '''
      SELECT
        COALESCE(c.name, 'Deleted category') AS category_name,
        COALESCE(SUM(t.amount), 0) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      WHERE t.type = 'expense'
        AND t.date >= ?
        AND t.date < ?
      GROUP BY t.category_id, c.name
      ORDER BY total DESC
      ''',
      [start, end],
    );

    final expenseCategories = categoryResult.map((row) {
      return {
        'category': row['category_name'] as String,
        'amount': (row['total'] as num).toInt(),
      };
    }).toList();

    return {
      'income': totalIncome,
      'expenses': totalExpenses,
      'savings': totalIncome - totalExpenses,
      'expenseCategories': expenseCategories,
    };
  }

  // SETTINGS METHODS

  Future<SettingsModel> getSettings() async {
    final db = await database;

    final result = await db.query('settings', where: 'id = ?', whereArgs: [1]);

    if (result.isNotEmpty) {
      return SettingsModel.fromMap(result.first);
    }

    final defaultSettings = SettingsModel(
      id: 1,
      openingBalance: 0,
      currency: 'PKR',
    );

    await db.insert('settings', {'id': 1, ...defaultSettings.toMap()});

    return defaultSettings;
  }

  Future<int> updateSettings(SettingsModel settings) async {
    final db = await database;

    return await db.update(
      'settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // DASHBOARD SUMMARY

  Future<DashboardModel> getDashboardSummary() async {
    final db = await database;

    // 1. Get income and expense totals.
    final transactionResult = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      GROUP BY type
    ''');

    int totalIncome = 0;
    int totalExpenses = 0;

    for (final row in transactionResult) {
      final int total = (row['total'] as num).toInt();

      if (row['type'] == 'income') {
        totalIncome = total;
      } else if (row['type'] == 'expense') {
        totalExpenses = total;
      }
    }

    // 2. Get total money lent and borrowed.
    final udhaarResult = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM udhaar
      GROUP BY type
    ''');

    int totalLent = 0;
    int totalBorrowed = 0;

    for (final row in udhaarResult) {
      final int total = (row['total'] as num).toInt();

      if (row['type'] == 'lent') {
        totalLent = total;
      } else if (row['type'] == 'borrowed') {
        totalBorrowed = total;
      }
    }

    // 3. Get repayments grouped by Udhaar type.
    final repaymentResult = await db.rawQuery('''
      SELECT u.type, COALESCE(SUM(r.amount), 0) AS total
      FROM repayments r
      INNER JOIN udhaar u ON u.id = r.udhaar_id
      GROUP BY u.type
    ''');

    int repaymentsReceived = 0;
    int repaymentsPaid = 0;

    for (final row in repaymentResult) {
      final int total = (row['total'] as num).toInt();

      if (row['type'] == 'lent') {
        repaymentsReceived = total;
      } else if (row['type'] == 'borrowed') {
        repaymentsPaid = total;
      }
    }

    // 4. Get opening balance.
    final settings = await getSettings();

    // 5. Calculate current balance.
    final int currentBalance =
        settings.openingBalance +
        totalIncome -
        totalExpenses -
        totalLent +
        repaymentsReceived +
        totalBorrowed -
        repaymentsPaid;

    // 6. Get the three most recent transactions.
    final recentResult = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
      limit: 3,
    );

    final recentTransactions = recentResult
        .map((row) => TransactionModel.fromMap(row))
        .toList();

    return DashboardModel(
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      openingBalance: settings.openingBalance,
      totalLent: totalLent,
      totalBorrowed: totalBorrowed,
      repaymentsReceived: repaymentsReceived,
      repaymentsPaid: repaymentsPaid,
      currentBalance: currentBalance,
      recentTransactions: recentTransactions,
    );
  }
}
