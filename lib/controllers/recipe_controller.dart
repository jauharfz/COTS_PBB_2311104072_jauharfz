import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

class RecipeController with ChangeNotifier {
  final RecipeService _recipeService = RecipeService();

  List<Recipe> _recipes = [];
  bool _isLoading = false;
  String? _error;

  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get recipes count by category
  int getRecipeCountByCategory(String category) {
    return _recipes.where((recipe) => recipe.category == category).length;
  }

  // Get total recipes count
  int get totalRecipesCount => _recipes.length;

  // Get latest recipes (limit 3)
  List<Recipe> get latestRecipes {
    final sortedRecipes = List<Recipe>.from(_recipes);
    sortedRecipes.sort(
      (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
        a.createdAt ?? DateTime.now(),
      ),
    );
    return sortedRecipes.take(3).toList();
  }

  // Load all recipes
  Future<void> loadRecipes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _recipeService.getAllRecipes();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load recipes by category
  Future<void> loadRecipesByCategory(String category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _recipeService.getRecipesByCategory(category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new recipe
  Future<bool> addRecipe(Recipe recipe) async {
    try {
      final newRecipe = await _recipeService.addRecipe(recipe);
      _recipes.insert(0, newRecipe);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update recipe note
  Future<bool> updateRecipeNote(int id, String note) async {
    try {
      final updatedRecipe = await _recipeService.updateRecipeNote(id, note);
      final index = _recipes.indexWhere((recipe) => recipe.id == id);
      if (index != -1) {
        _recipes[index] = updatedRecipe;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
