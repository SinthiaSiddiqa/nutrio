import "package:flutter/material.dart";

import "../Login_and_Register/Login.dart"; // showNutrioSnackBar, NutrioSnack
import "../../storage/auth_storage.dart";
import "../../models/user_model.dart";

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthStorage _storage = AuthStorage();

  bool _loading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final u = await _storage.getUser();
      if (!mounted) return;
      setState(() {
        _user = u;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    // ✅ Clear token + saved user
    await _storage.clearAll();

    if (!mounted) return;

    // ✅ Clear navigation stack and go to login
    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final name = (_user?.name ?? "").trim();
    final email = (_user?.email ?? "").trim();
    final role = (_user?.role ?? "user").trim();

    final displayName = name.isNotEmpty ? name : "User";
    final displayEmail = email.isNotEmpty ? email : "Not available";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _loadUser,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: cs.primaryContainer,
                  child: Icon(
                    Icons.person_rounded,
                    size: 42,
                    color: cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  displayEmail,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            "Profile details",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_rounded),
                  title: const Text("Name"),
                  subtitle: Text(displayName),
                  trailing: const Icon(Icons.edit_rounded),
                  onTap: () {
                    showNutrioSnackBar(
                      context,
                      message:
                      "Editing profile is not implemented yet.",
                      type: NutrioSnack.info,
                    );
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.email_rounded),
                  title: const Text("Email"),
                  subtitle: Text(displayEmail),
                  trailing: const Icon(Icons.edit_rounded),
                  onTap: () {
                    showNutrioSnackBar(
                      context,
                      message:
                      "Editing email is not implemented yet.",
                      type: NutrioSnack.info,
                    );
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.security_rounded),
                  title: const Text("Role"),
                  subtitle: Text(role),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text(
            "Health preferences",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.flag_rounded),
                  title: const Text("Goal"),
                  subtitle: const Text("Stay healthy and active"),
                  onTap: () {
                    showNutrioSnackBar(
                      context,
                      message:
                      "Goals customization will come later.",
                      type: NutrioSnack.info,
                    );
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.cake_rounded),
                  title: const Text("Age"),
                  subtitle: const Text("Not set"),
                  onTap: () {
                    showNutrioSnackBar(
                      context,
                      message:
                      "Age entry not implemented in this demo.",
                      type: NutrioSnack.info,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.error,
                foregroundColor: cs.onError,
              ),
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text("Log out"),
            ),
          ),
        ],
      ),
    );
  }
}
