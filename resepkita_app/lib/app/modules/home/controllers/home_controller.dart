import 'package:get/get.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/providers/meal_api_provider.dart';

class HomeController extends GetxController {
  final MealApiProvider _apiProvider = MealApiProvider();

  final RxList<MealModel> meals = <MealModel>[].obs;
  final RxList<String> categories = <String>[].obs;

  final RxString selectedCategory = 'Beef'.obs;
  final RxString errorMessage = ''.obs;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    await fetchCategories();
    await fetchMealsByCategory(selectedCategory.value);
  }

  Future<void> fetchCategories() async {
    try {
      final result = await _apiProvider.getCategories();
      categories.assignAll(result);
    } catch (error) {
      errorMessage.value = error.toString();
    }
  }

  Future<void> fetchMealsByCategory(String category) async {
    selectedCategory.value = category;
    errorMessage.value = '';
    isLoading.value = true;

    try {
      final result = await _apiProvider.getMealsByCategory(category);
      meals.assignAll(result);
    } catch (error) {
      meals.clear();
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchMeals(String query) async {
    if (query.trim().isEmpty) {
      await fetchMealsByCategory(selectedCategory.value);
      return;
    }

    errorMessage.value = '';
    isLoading.value = true;

    try {
      final result = await _apiProvider.searchMeals(query.trim());
      meals.assignAll(result);
    } catch (error) {
      meals.clear();
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
