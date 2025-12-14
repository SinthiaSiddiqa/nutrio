import 'package:flutter/material.dart';
import '../Login_and_Register/Login.dart';   // NutrioSnack + showNutrioSnackBar
import '../ChatBot/ChatBot.dart';           // ChatBotPage
import '../Settings/Settings.dart';         // SettingsPage
import '../Profile/Profile.dart';           // ProfilePage
import 'HealthStatus.dart';                // HealthStatusPage
import 'Care.dart';                        // CarePage

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrio Home'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfilePage(),
                ),
              );
            },
            icon: const Icon(Icons.account_circle_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ===== TOP BANNER CAROUSEL =====
              const _HomeBannerCarousel(),
              const SizedBox(height: 16),

              // ===== FULL-WIDTH CHECK HEALTH CARD =====
              _CheckHealthFullCard(colorScheme: cs),
              const SizedBox(height: 16),

              // ===== GRID CARDS (STATS) =====
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: const [
                  _HomeStatCard(
                    title: 'Calories',
                    value: '1,280 kcal',
                    icon: Icons.local_fire_department_rounded,
                  ),
                  _HomeStatCard(
                    title: 'Meals',
                    value: '3 / 4',
                    icon: Icons.restaurant_menu_rounded,
                  ),
                  _HomeStatCard(
                    title: 'Water',
                    value: '6 glasses',
                    icon: Icons.water_drop_rounded,
                  ),
                  _HomeStatCard(
                    title: 'Steps',
                    value: '7,540',
                    icon: Icons.directions_walk_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      /// bottom navigation with 4 items:
      /// Home, Health Status, Care, Settings
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 0) return; // already on Home

          if (index == 1) {
            // Health Status / Insights
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const HealthStatusPage(),
              ),
            );
          } else if (index == 2) {
            // Care – doctor / psychologist suggestion
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CarePage(),
              ),
            );
          } else if (index == 3) {
            // Settings
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsPage(),
              ),
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            label: 'Status',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_rounded),
            label: 'Care',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// ======= BANNER CAROUSEL WIDGET =======

class _HomeBannerCarousel extends StatefulWidget {
  const _HomeBannerCarousel();

  @override
  State<_HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<_HomeBannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  final List<String> _imageUrls = const [
    'https://plus.unsplash.com/premium_photo-1675808577247-2281dc17147a?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    'https://plus.unsplash.com/premium_photo-1672292536170-8de3ec091ced?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    'https://plus.unsplash.com/premium_photo-1702599121253-5dafd9f61adc?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 190,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _imageUrls.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final url = _imageUrls[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceVariant,
                        image: DecorationImage(
                          image: NetworkImage(url),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_imageUrls.length, (index) {
              final bool isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 7,
                width: isActive ? 18 : 7,
                decoration: BoxDecoration(
                  color: isActive
                      ? cs.primary
                      : cs.primary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// ======= FULL-WIDTH CHECK HEALTH CARD =======

class _CheckHealthFullCard extends StatelessWidget {
  const _CheckHealthFullCard({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.favorite_rounded,
                size: 30,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Check your health',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quick chat-based assessment using your habits.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChatBotPage(),
                  ),
                );
              },
              child: const Text('Check now'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ======= EXISTING CARDS BELOW =======

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          showNutrioSnackBar(
            context,
            message: '$title details coming soon',
            type: NutrioSnack.info,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 32, color: cs.primary),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
