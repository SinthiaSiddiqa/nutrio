import "package:flutter/material.dart";

class PrivacySecurityPage extends StatelessWidget {
  const PrivacySecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy & Security"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_rounded, color: cs.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Your privacy matters to us. Nutrio is designed to keep your "
                          "data secure and use it only to improve your experience.",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text("Security", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.https_rounded),
                  title: Text("Secure authentication"),
                  subtitle: Text("Your account is protected using secure login."),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.key_rounded),
                  title: Text("Password protection"),
                  subtitle: Text("Passwords are stored securely."),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text("Privacy", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text("Personal data"),
                  subtitle: Text("We only collect required account information."),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.visibility_off_rounded),
                  title: Text("No data selling"),
                  subtitle: Text("We do not sell your personal data."),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text("Data usage", style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.storage_rounded),
                  title: Text("Local session storage"),
                  subtitle: Text("Login session is stored securely on device."),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded),
                  title: Text("Log out anytime"),
                  subtitle: Text("Logging out removes stored session data."),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              "Nutrio demo · Privacy information only",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
