import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

      if (currentUser == null) return;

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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: const Color(0xFF2E7D32),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              CircleAvatar(
                radius: 55,
                backgroundColor: const Color(0xFFE8F5E9),
                child: Text(
                  displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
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
                elevation: 1,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF2E7D32),
                      ),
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
                      leading: const Icon(
                        Icons.email_outlined,
                        color: Color(0xFF2E7D32),
                      ),
                      title: const Text('Email'),
                      subtitle: Text(email),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              if (isUpdating)
                const CircularProgressIndicator(color: Color(0xFF2E7D32)),
            ],
          ),
        ),
      ),
    );
  }
}
