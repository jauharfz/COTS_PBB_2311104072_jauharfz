import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import '../config/api_config.dart';

class RecipeService {
  static const String _recipesEndpoint = '/rest/v1/recipes';

  // GET all recipes
  Future<List<Recipe>> getAllRecipes() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}$_recipesEndpoint?select=*'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      throw Exception('Error fetching recipes: $e');
    }
  }

  // GET recipes by category
  Future<List<Recipe>> getRecipesByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}$_recipesEndpoint?select=*&category=eq.$category',
        ),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recipes by category');
      }
    } catch (e) {
      throw Exception('Error fetching recipes by category: $e');
    }
  }

  // POST add new recipe
  Future<Recipe> addRecipe(Recipe recipe) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}$_recipesEndpoint'),
        headers: {...ApiConfig.headers, 'Prefer': 'return=representation'},
        body: json.encode(recipe.toJson()),
      );

      if (response.statusCode == 201) {
        final List<dynamic> data = json.decode(response.body);
        return Recipe.fromJson(data.first);
      } else {
        throw Exception('Failed to add recipe');
      }
    } catch (e) {
      throw Exception('Error adding recipe: $e');
    }
  }

  // PATCH update recipe note
  Future<Recipe> updateRecipeNote(int id, String note) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}$_recipesEndpoint?id=eq.$id'),
        headers: {...ApiConfig.headers, 'Prefer': 'return=representation'},
        body: json.encode({'note': note}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return Recipe.fromJson(data.first);
      } else {
        throw Exception('Failed to update recipe');
      }
    } catch (e) {
      throw Exception('Error updating recipe: $e');
    }
  }
}
