import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:resepkita_app/app/routes/app_routes.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  User? user = FirebaseAuth.instance.currentUser;
  bool isUpdating = false;

  Future<void> _editName() async {
    final nameController = TextEditingController(text: user?.displayName ?? '');

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Nama'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Nama pengguna',
              hintText: 'Masukkan nama baru',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, nameController.text.trim());
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nameController.dispose();

    if (newName == null || newName.isEmpty) return;

    try {
      setState(() => isUpdating = true);

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        setState(() => isUpdating = false);
        return;
      }

      await currentUser.updateDisplayName(newName);
      await currentUser.reload();

      if (!mounted) return;

      setState(() {
        user = FirebaseAuth.instance.currentUser;
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama berhasil diperbarui!')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isUpdating = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memperbarui nama: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : 'Pengguna ResepKita';

    final email = user?.email ?? '-';
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              CircleAvatar(
                radius: 55,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  displayName[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                email,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.person_outline, color: primaryColor),
                      title: const Text('Nama Pengguna'),
                      subtitle: Text(displayName),
                      trailing: IconButton(
                        onPressed: isUpdating ? null : _editName,
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit nama',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.email_outlined, color: primaryColor),
                      title: const Text('Email'),
                      subtitle: Text(email),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.settings_outlined, color: primaryColor),
                  title: const Text('Pengaturan'),
                  subtitle: const Text('Tema dan informasi aplikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.settings);
                  },
                ),
              ),
              const SizedBox(height: 24),
              if (isUpdating) CircularProgressIndicator(color: primaryColor),
            ],
          ),
        ),
      ),
    );
  }
}
