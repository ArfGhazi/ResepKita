import 'package:get/get.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/repositories/saved_recipe_repository.dart';

class NotesController extends GetxController {
  final SavedRecipeRepository _repository = SavedRecipeRepository();

  final RxList<Map<String, dynamic>> savedRecipes =
      <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedRecipes();
  }

  Future<void> loadSavedRecipes() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final recipes = await _repository.getSavedRecipes();
      savedRecipes.assignAll(recipes);
    } catch (e) {
      errorMessage.value = 'Gagal mengambil resep: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveRecipe(MealModel meal) async {
    errorMessage.value = '';

    try {
      final result = await _repository.saveRecipe(meal);

      if (result) {
        await loadSavedRecipes();
      }

      return result;
    } catch (e) {
      errorMessage.value = 'Gagal menyimpan resep: $e';
      return false;
    }
  }

  Future<void> updateNote(String mealId, String note) async {
    errorMessage.value = '';

    try {
      await _repository.updateNote(mealId, note);
      await loadSavedRecipes();
    } catch (e) {
      errorMessage.value = 'Gagal memperbarui catatan: $e';
    }
  }

  Future<void> deleteRecipe(String mealId) async {
    errorMessage.value = '';

    try {
      await _repository.deleteRecipe(mealId);
      await loadSavedRecipes();
    } catch (e) {
      errorMessage.value = 'Gagal menghapus resep: $e';
    }
  }

  bool isSaved(String mealId) {
    return savedRecipes.any((recipe) => recipe['idMeal']?.toString() == mealId);
  }
}
