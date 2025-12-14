import "package:flutter/material.dart";

import "../../storage/auth_storage.dart";
import "../../api/api_client.dart";
import "../../services/providers_service.dart";
import "../../models/provider_model.dart";

class CarePage extends StatefulWidget {
  const CarePage({
    super.key,
    this.initialTab = 0, // 0=Doctor, 1=Counselor
  });

  final int initialTab;

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  late int _selectedTab;

  // API
  final AuthStorage _storage = AuthStorage();
  late final ApiClient _api = ApiClient(storage: _storage);
  late final ProvidersService _providersService = ProvidersService(_api);

  bool _loading = true;
  String? _error;

  // This list is already filtered by API using `type`
  List<ProviderModel> _list = [];

  // Search
  final TextEditingController _searchCtrl = TextEditingController();
  String _search = "";

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 1);
    _loadProviders();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProviders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final type = _selectedTab == 0 ? "doctor" : "counselor";

      final list = await _providersService.getProviders(
        type: type,
        search: _search,
      );

      if (!mounted) return;
      setState(() {
        _list = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _switchTab(int tab) {
    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);

    // optional: clear search when switching tabs
    // _searchCtrl.clear();
    // _search = "";

    _loadProviders();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Care"),
      ),
      body: Container(
        color: cs.surface,
        child: RefreshIndicator(
          onRefresh: _loadProviders,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ===== TOP BANNER =====
              ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                        "https://images.pexels.com/photos/8376267/pexels-photo-8376267.jpeg",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.55),
                          Colors.black.withOpacity(0.25),
                        ],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.health_and_safety_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Smart care for you",
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Based on your lifestyle pattern we suggest the right expert.",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "This is guidance only – not a medical diagnosis.",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ===== SEGMENTED TABS =====
              Container(
                decoration: BoxDecoration(
                  color: cs.surfaceVariant.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _CareTabChip(
                      label: "Doctor",
                      icon: Icons.medical_services_rounded,
                      selected: _selectedTab == 0,
                      onTap: () => _switchTab(0),
                    ),
                    _CareTabChip(
                      label: "Counselor",
                      icon: Icons.psychology_rounded,
                      selected: _selectedTab == 1,
                      onTap: () => _switchTab(1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ===== SEARCH =====
              TextField(
                controller: _searchCtrl,
                onChanged: (v) {
                  _search = v.trim();
                  _loadProviders();
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "Search by name, specialist, or location",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.trim().isEmpty
                      ? null
                      : IconButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      _search = "";
                      _loadProviders();
                      FocusScope.of(context).unfocus();
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                  filled: true,
                  fillColor: cs.surfaceVariant.withOpacity(0.25),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ===== CONTENT STATES =====
              if (_loading) ...[
                const SizedBox(height: 8),
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    "Loading consultants…",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: 24),
              ] else if (_error != null) ...[
                _ErrorCard(
                  message: "Couldn’t load providers.\n$_error",
                  onRetry: _loadProviders,
                ),
                const SizedBox(height: 24),
              ] else if (_list.isEmpty) ...[
                _EmptyCard(
                  title: _selectedTab == 0
                      ? "No doctors available"
                      : "No counselors available",
                  subtitle: _search.isEmpty
                      ? "Please try again later or refresh."
                      : "No results found for “$_search”.",
                  onRefresh: _loadProviders,
                ),
                const SizedBox(height: 24),
              ] else ...[
                Text(
                  _selectedTab == 0
                      ? "Recommended doctors"
                      : "Recommended counselors",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final p in _list) ...[
                  _ProviderCard(provider: p),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== TAB CHIP =====================

class _CareTabChip extends StatelessWidget {
  const _CareTabChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? cs.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
              BoxShadow(
                color: cs.shadow.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== PROVIDER CARD (WEB SAFE) =====================

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({required this.provider});
  final ProviderModel provider;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final isDoctor = provider.type.toLowerCase().trim() == "doctor";
    final accent = isDoctor ? cs.primary : cs.tertiary;

    final img = provider.imageUrl.toString().trim();
    final hasImg = img.isNotEmpty && img != "null" && img != "undefined";

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Consultation flow will be added soon."),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: accent.withOpacity(0.12),
                    backgroundImage: hasImg ? NetworkImage(img) : null,
                    child: !hasImg
                        ? Icon(Icons.person_rounded, color: accent, size: 30)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          provider.specialist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          provider.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Consultation flow will be added soon."),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text("View"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== STATES =====================

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded, color: cs.error, size: 36),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              child: const Text("Retry"),
            )
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.title,
    required this.subtitle,
    required this.onRefresh,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded,
                color: cs.onSurfaceVariant, size: 36),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onRefresh,
              child: const Text("Refresh"),
            ),
          ],
        ),
      ),
    );
  }
}
