
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';

import 'meals_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealService service = MealService();

  late Future<List<Category>> categoriesFuture;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    categoriesFuture = service.getCategories();
  }

  // Open random recipe
  void openRandomMeal() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const MealDetailScreen(random: true),
      ),
    );
  }

  // Open favorite recipes
  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoritesScreen(),
      ),
    );
  }

  // Enable Firebase notifications
  Future<void> enableNotifications() async {
    await NotificationService().initialize(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Recipes'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: openFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe',
            onPressed: openRandomMeal,
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: 'Enable notifications',
            onPressed: enableNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final categories = (snapshot.data ?? [])
                    .where(
                      (category) => category.name
                          .toLowerCase()
                          .contains(searchQuery.toLowerCase()),
                    )
                    .toList();

                if (categories.isEmpty) {
                  return const Center(
                    child: Text('No categories found'),
                  );
                }

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return CategoryCard(
                      category: category,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MealsScreen(
                              category: category.name,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
