import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCategories({String? type}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _categories = await _db.getCategories(type: type);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load categories: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      await _db.insertCategory(category);
      await loadCategories();
    } catch (e) {
      _errorMessage = 'Failed to add category: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _db.updateCategory(category);
      await loadCategories();
    } catch (e) {
      _errorMessage = 'Failed to update category: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _db.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      _errorMessage = 'Failed to delete category: $e';
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
