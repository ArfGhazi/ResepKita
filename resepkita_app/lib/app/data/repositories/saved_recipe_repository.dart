import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';

class SavedRecipeRepository {
  SavedRecipeRepository();

  static const String _storageKey = 'saved_recipes';
  static const String _migrationKey = 'saved_recipes_migrated_v1';

  final GetStorage _storage = GetStorage();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User get _currentUser {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return user;
  }

  CollectionReference<Map<String, dynamic>> get _recipesCollection {
    return _firestore
        .collection('users')
        .doc(_currentUser.uid)
        .collection('saved_recipes');
  }

  // Mengambil data lokal lama dari GetStorage.
  List<Map<String, dynamic>> _getLegacyRecipes() {
    final data = _storage.read<List<dynamic>>(_storageKey) ?? [];

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  // Memindahkan data GetStorage ke Firestore satu kali.
  Future<void> _migrateLegacyRecipes() async {
    final alreadyMigrated = _storage.read<bool>(_migrationKey) ?? false;

    if (alreadyMigrated) return;

    final legacyRecipes = _getLegacyRecipes();

    for (final recipe in legacyRecipes) {
      final mealId = recipe['idMeal']?.toString();

      if (mealId == null || mealId.isEmpty) continue;

      final document = _recipesCollection.doc(mealId);
      final existingRecipe = await document.get();

      if (!existingRecipe.exists) {
        await document.set({
          ...recipe,
          'personalNote': recipe['personalNote'] ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    // Penanda hanya ditulis setelah proses migrasi berhasil.
    await _storage.write(_migrationKey, true);
  }

  Future<List<Map<String, dynamic>>> getSavedRecipes() async {
    final user = _currentUser;

    await _migrateLegacyRecipes();

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('saved_recipes')
        .get();

    final recipes = snapshot.docs.map((document) {
      return {...document.data(), 'idMeal': document.id};
    }).toList();

    recipes.sort((a, b) {
      final aDate = a['createdAt'];
      final bDate = b['createdAt'];

      if (aDate is Timestamp && bDate is Timestamp) {
        return bDate.compareTo(aDate);
      }

      return 0;
    });

    return recipes;
  }

  Future<bool> saveRecipe(MealModel meal) async {
    final document = _recipesCollection.doc(meal.id);
    final existingRecipe = await document.get();

    if (existingRecipe.exists) {
      return false;
    }

    await document.set({
      ...meal.toJson(),
      'personalNote': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return true;
  }

  Future<void> updateNote(String mealId, String note) async {
    await _recipesCollection.doc(mealId).update({
      'personalNote': note,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteRecipe(String mealId) async {
    await _recipesCollection.doc(mealId).delete();
  }
}
