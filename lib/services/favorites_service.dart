
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String id) {
    return _favorites.any((meal) => meal.id == id);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('favorites') ?? [];

    _favorites.clear();

    for (final item in saved) {
      _favorites.add(Meal.fromJson(jsonDecode(item)));
    }

    notifyListeners();
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((item) => item.id == meal.id);
    } else {
      _favorites.add(meal);
    }

    notifyListeners();
    await saveFavorites();
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = _favorites.map((meal) {
      return jsonEncode({
        'idMeal': meal.id,
        'strMeal': meal.name,
        'strMealThumb': meal.image,
        'strCategory': meal.category,
      });
    }).toList();

    await prefs.setStringList('favorites', saved);
  }
}
