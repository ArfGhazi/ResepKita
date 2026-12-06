import 'package:dio/dio.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';

class MealApiProvider {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1/';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  Future<List<MealModel>> getMealsByCategory(String category) async {
    try {
      final response = await _dio.get(
        'filter.php',
        queryParameters: {'c': category},
      );

      final data = response.data as Map<String, dynamic>;
      final meals = data['meals'] as List<dynamic>? ?? [];

      return meals
          .map((meal) => MealModel.fromJson(meal as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw Exception(error.message ?? 'Gagal mengambil data resep.');
    } catch (_) {
      throw Exception('Terjadi kesalahan saat memproses data resep.');
    }
  }

  Future<List<MealModel>> searchMeals(String query) async {
    try {
      final response = await _dio.get(
        'search.php',
        queryParameters: {'s': query},
      );

      final data = response.data as Map<String, dynamic>;
      final meals = data['meals'] as List<dynamic>? ?? [];

      return meals
          .map((meal) => MealModel.fromJson(meal as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw Exception(error.message ?? 'Gagal mencari resep.');
    } catch (_) {
      throw Exception('Terjadi kesalahan saat mencari resep.');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('categories.php');

      final data = response.data as Map<String, dynamic>;
      final categories = data['categories'] as List<dynamic>? ?? [];

      return categories
          .map(
            (category) =>
                (category as Map<String, dynamic>)['strCategory'].toString(),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(error.message ?? 'Gagal mengambil kategori.');
    } catch (_) {
      throw Exception('Terjadi kesalahan saat mengambil kategori.');
    }
  }

  Future<MealModel?> getMealById(String mealId) async {
    try {
      final response = await _dio.get(
        'lookup.php',
        queryParameters: {'i': mealId},
      );

      final data = response.data as Map<String, dynamic>;
      final meals = data['meals'] as List<dynamic>? ?? [];

      if (meals.isEmpty) {
        return null;
      }

      return MealModel.fromJson(meals.first as Map<String, dynamic>);
    } on DioException catch (error) {
      throw Exception(error.message ?? 'Gagal mengambil detail resep.');
    } catch (_) {
      throw Exception('Terjadi kesalahan saat memproses detail resep.');
    }
  }
}
