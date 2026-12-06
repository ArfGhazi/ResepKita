import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  final GetStorage _storage = GetStorage();

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  static const String _themeKey = 'isDarkMode';

  @override
  void onInit() {
    super.onInit();

    final isDarkMode = _storage.read<bool>(_themeKey) ?? false;

    themeMode.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  Future<void> changeTheme(bool isDark) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;

    await _storage.write(_themeKey, isDark);
  }
}
