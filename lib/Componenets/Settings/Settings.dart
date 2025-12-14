import "package:flutter/material.dart";

import "../Login_and_Register/Login.dart"; // showNutrioSnackBar & NutrioSnack
import "../Profile/Profile.dart"; // ProfilePage
import "PrivacySecurity.dart"; // PrivacySecurityPage
import "../../Layout.dart"; // themeModeNotifier

import "../../storage/auth_storage.dart";
import "../../models/user_model.dart";

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _reminders = true;
  late bool _darkMode;

  final AuthStorage _storage = AuthStorage();
  bool _userLoading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _darkMode = themeModeNotifier.value == ThemeMode.dark;
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final u = await _storage.getUser();
      if (!mounted) return;
      setState(() {
        _user = u;
        _userLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _userLoading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await _storage.clearAll();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final name = (_user?.name ?? "").trim();
    final email = (_user?.email ?? "").trim();

    final displayName = name.isNotEmpty ? name : "Your profile";
    final displayEmail = email.isNotEmpty ? email : "Tap to view account";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _loadUser,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          // ===== PREMIUM HEADER CARD =====
          _PremiumHeaderCard(
            cs: cs,
            loading: _userLoading,
            name: displayName,
            email: displayEmail,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),

          const SizedBox(height: 18),

          _SectionTitle("Notifications"),
          const SizedBox(height: 10),
          _PremiumCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  title: const Text("Push notifications"),
                  subtitle: const Text("Updates, tips and important alerts"),
                  value: _notifications,
                  secondary: const Icon(Icons.notifications_rounded),
                  onChanged: (v) {
                    setState(() => _notifications = v);
                    showNutrioSnackBar(
                      context,
                      message: v
                          ? "Notifications enabled"
                          : "Notifications disabled",
                      type: NutrioSnack.info,
                    );
                  },
                ),
                const Divider(height: 0),
                SwitchListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  title: const Text("Daily reminders"),
                  subtitle: const Text("Drink water, move, and check in"),
                  value: _reminders,
                  secondary: const Icon(Icons.alarm_rounded),
                  onChanged: (v) {
                    setState(() => _reminders = v);
                    showNutrioSnackBar(
                      context,
                      message: v
                          ? "Daily reminders enabled"
                          : "Daily reminders disabled",
                      type: NutrioSnack.info,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          _SectionTitle("Appearance"),
          const SizedBox(height: 10),
          _PremiumCard(
            child: SwitchListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              title: const Text("Dark mode"),
              subtitle: const Text("Switch between light and dark theme"),
              value: _darkMode,
              secondary: const Icon(Icons.dark_mode_rounded),
              onChanged: (v) {
                setState(() => _darkMode = v);
                themeModeNotifier.value = v ? ThemeMode.dark : ThemeMode.light;

                showNutrioSnackBar(
                  context,
                  message: v ? "Dark mode enabled" : "Dark mode disabled",
                  type: NutrioSnack.info,
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          _SectionTitle("Other"),
          const SizedBox(height: 10),
          _PremiumCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  leading: const Icon(Icons.lock_rounded),
                  title: const Text("Privacy & security"),
                  subtitle: const Text("How your data is handled"),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacySecurityPage(),
                    ),
                  ),
                ),
                const Divider(height: 0),
                ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text("About"),
                  subtitle: const Text("App information & version"),
                  onTap: () {
                    showNutrioSnackBar(
                      context,
                      message: "Nutrio app settings and preferences.",
                      type: NutrioSnack.info,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ===== LOG OUT =====
          _DangerButton(
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}

// ==================== PREMIUM UI WIDGETS =====================

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.55)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: child,
      ),
    );
  }
}

class _PremiumHeaderCard extends StatelessWidget {
  const _PremiumHeaderCard({
    required this.cs,
    required this.loading,
    required this.name,
    required this.email,
    required this.onTap,
  });

  final ColorScheme cs;
  final bool loading;
  final String name;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: [
              cs.primaryContainer,
              cs.secondaryContainer.withOpacity(0.65),
            ],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: cs.surface.withOpacity(0.55),
              child: Icon(Icons.person_rounded, color: cs.primary, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loading ? "Loading..." : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    loading ? "Please wait" : email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.error,
          foregroundColor: cs.onError,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.logout_rounded),
        label: const Text("Log out"),
      ),
    );
  }
}
