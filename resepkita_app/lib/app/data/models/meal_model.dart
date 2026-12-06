class MealIngredient {
  final String name;
  final String measure;

  const MealIngredient({required this.name, required this.measure});

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    return MealIngredient(
      name: json['name']?.toString() ?? '',
      measure: json['measure']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'measure': measure};
  }
}

class MealModel {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<MealIngredient> ingredients;

  const MealModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    final ingredients = <MealIngredient>[];

    // Mendukung data bahan dari API TheMealDB.
    for (var i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i']?.toString().trim() ?? '';
      final measure = json['strMeasure$i']?.toString().trim() ?? '';

      if (ingredient.isNotEmpty) {
        ingredients.add(MealIngredient(name: ingredient, measure: measure));
      }
    }

    // Mendukung data bahan dari penyimpanan JSON aplikasi.
    if (ingredients.isEmpty && json['ingredients'] is List) {
      for (final item in json['ingredients'] as List) {
        if (item is Map) {
          ingredients.add(
            MealIngredient.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return MealModel(
      id: json['idMeal']?.toString() ?? json['id']?.toString() ?? '',
      name:
          json['strMeal']?.toString() ??
          json['name']?.toString() ??
          'Unknown Recipe',
      imageUrl:
          json['strMealThumb']?.toString() ??
          json['imageUrl']?.toString() ??
          '',
      category:
          json['strCategory']?.toString() ?? json['category']?.toString() ?? '',
      area: json['strArea']?.toString() ?? json['area']?.toString() ?? '',
      instructions:
          json['strInstructions']?.toString() ??
          json['instructions']?.toString() ??
          '',
      ingredients: ingredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': imageUrl,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'ingredients': ingredients
          .map((ingredient) => ingredient.toJson())
          .toList(),
    };
  }
}
