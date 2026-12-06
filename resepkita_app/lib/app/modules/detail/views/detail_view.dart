import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/modules/detail/controllers/detail_controller.dart';
import 'package:resepkita_app/app/modules/notes/controllers/notes_controller.dart';

class DetailView extends StatefulWidget {
  const DetailView({super.key});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  late DetailController controller;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    final arguments = ModalRoute.of(context)?.settings.arguments;

    String mealId = '';

    if (arguments is Map) {
      mealId = (arguments['idMeal'] ?? arguments['id'] ?? '').toString();
    }

    controller = Get.put(DetailController(mealId: mealId));

    _initialized = true;
  }

  @override
  void dispose() {
    if (_initialized && Get.isRegistered<DetailController>()) {
      Get.delete<DetailController>();
    }

    super.dispose();
  }

  Future<void> _saveRecipe(MealModel meal) async {
    final notesController = Get.isRegistered<NotesController>()
        ? Get.find<NotesController>()
        : Get.put(NotesController());

    final result = await notesController.saveRecipe(meal);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result
              ? '${meal.name} berhasil disimpan!'
              : 'Resep ini sudah tersimpan.',
        ),
        backgroundColor: const Color(0xFF2E7D32),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Resep',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return _buildErrorState();
        }

        final meal = controller.meal.value;

        if (meal == null) {
          return const Center(child: Text('Detail resep tidak ditemukan.'));
        }

        return _buildRecipeDetail(meal);
      }),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat detail resep',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.fetchMealDetail,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeDetail(MealModel meal) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRecipeImage(meal),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (meal.category.isNotEmpty)
                      _buildInfoChip(Icons.category_outlined, meal.category),
                    if (meal.area.isNotEmpty)
                      _buildInfoChip(Icons.public, meal.area),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _saveRecipe(meal),
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Simpan ke My Notes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _buildSectionTitle('Bahan-bahan'),
                const SizedBox(height: 12),
                if (meal.ingredients.isEmpty)
                  const Text(
                    'Informasi bahan belum tersedia.',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ...meal.ingredients.map(_buildIngredientItem),
                const SizedBox(height: 28),
                _buildSectionTitle('Cara Memasak'),
                const SizedBox(height: 12),
                Text(
                  meal.instructions.isNotEmpty
                      ? meal.instructions
                      : 'Instruksi memasak belum tersedia.',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.7,
                    color: Color(0xFF444444),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeImage(MealModel meal) {
    return SizedBox(
      width: double.infinity,
      height: 260,
      child: Image.network(
        meal.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            alignment: Alignment.center,
            child: const Icon(Icons.restaurant, size: 64, color: Colors.grey),
          );
        },
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildIngredientItem(MealIngredient ingredient) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF2E7D32),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(ingredient.name, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Text(
            ingredient.measure.isNotEmpty ? ingredient.measure : '-',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
