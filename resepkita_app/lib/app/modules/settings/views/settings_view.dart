import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/theme_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tampilan',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Obx(
              () => SwitchListTile(
                secondary: Icon(
                  controller.isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: const Text('Dark Mode'),
                subtitle: Text(
                  controller.isDarkMode
                      ? 'Mode gelap sedang aktif'
                      : 'Mode terang sedang aktif',
                ),
                value: controller.isDarkMode,
                onChanged: controller.changeTheme,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Tentang Aplikasi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.restaurant_menu),
              title: Text('ResepKita'),
              subtitle: Text('Versi 1.0.0'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Tentang ResepKita'),
              subtitle: Text(
                'Temukan inspirasi resep dan simpan resep favoritmu.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
