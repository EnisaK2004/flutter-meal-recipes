
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> getData(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to load data');
  }

  // Сите категории
  Future<List<Category>> getCategories() async {
    final data = await getData('categories.php');

    final List items = data['categories'] ?? [];

    return items
        .map((item) => Category.fromJson(item))
        .toList();
  }

  // Јадења од избрана категорија
  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await getData(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );

    final List items = data['meals'] ?? [];

    return items
        .map((item) => Meal.fromJson(item))
        .toList();
  }

  // Пребарување јадења
  Future<List<Meal>> searchMeals(
    String query,
    String category,
  ) async {
    final data = await getData(
      'search.php?s=${Uri.encodeQueryComponent(query)}',
    );

    final List items = data['meals'] ?? [];

    return items
        .map((item) => Meal.fromJson(item))
        .where((meal) =>
            meal.category.toLowerCase() ==
            category.toLowerCase())
        .toList();
  }

  // Детален рецепт според ID
  Future<Meal> getMealDetails(String id) async {
    final data = await getData(
      'lookup.php?i=${Uri.encodeQueryComponent(id)}',
    );

    final List items = data['meals'] ?? [];

    if (items.isEmpty) {
      throw Exception('Recipe not found');
    }

    return Meal.fromJson(items.first);
  }

  // Рандом рецепт
  Future<Meal> getRandomMeal() async {
    final data = await getData('random.php');

    final List items = data['meals'] ?? [];

    if (items.isEmpty) {
      throw Exception('Recipe not found');
    }

    return Meal.fromJson(items.first);
  }
}
