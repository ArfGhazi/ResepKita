import 'package:get/get.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/providers/meal_api_provider.dart';

class DetailController extends GetxController {
  DetailController({required this.mealId});

  final String mealId;
  final MealApiProvider _apiProvider = MealApiProvider();

  final Rxn<MealModel> meal = Rxn<MealModel>();
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMealDetail();
  }

  Future<void> fetchMealDetail() async {
    if (mealId.isEmpty) {
      errorMessage.value = 'ID resep tidak ditemukan.';
      isLoading.value = false;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _apiProvider.getMealById(mealId);

      if (result == null) {
        errorMessage.value = 'Detail resep tidak ditemukan.';
      } else {
        meal.value = result;
      }
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}
