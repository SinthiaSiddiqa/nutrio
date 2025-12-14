import 'package:flutter/material.dart';

class HealthStatusPage extends StatelessWidget {
  const HealthStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // These are dummy values for now – later you can pass in
    // the ML model outputs and replace them.
    const int healthScore = 78; // /100
    const double physicalRisk = 0.3; // 0–1
    const double mentalRisk = 0.45;  // 0–1

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Status'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overall score card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's health score",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$healthScore',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '/100',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: healthScore / 100,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    healthScore >= 80
                        ? 'Looking great today. Keep this routine!'
                        : healthScore >= 60
                        ? 'You\'re doing okay. A few areas need attention.'
                        : 'Your habits show some risks. Try to focus on rest and nutrition.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Risk chips
          Row(
            children: [
              Expanded(
                child: _RiskChip(
                  label: 'Physical risk',
                  value: physicalRisk,
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RiskChip(
                  label: 'Mental risk',
                  value: mentalRisk,
                  color: cs.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Physical section
          Text(
            'Physical health',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const [
                _StatusTile(
                  icon: Icons.bedtime_rounded,
                  title: 'Sleep',
                  subtitle: '7–8 hours on average',
                  status: 'Good',
                ),
                Divider(height: 0),
                _StatusTile(
                  icon: Icons.local_drink_rounded,
                  title: 'Hydration',
                  subtitle: 'Around 5–6 glasses per day',
                  status: 'Needs a bit more',
                ),
                Divider(height: 0),
                _StatusTile(
                  icon: Icons.fitness_center_rounded,
                  title: 'Activity',
                  subtitle: '3 active days this week',
                  status: 'On track',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Mental / lifestyle section
          Text(
            'Mind & lifestyle',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const [
                _StatusTile(
                  icon: Icons.mood_rounded,
                  title: 'Mood',
                  subtitle: 'Mostly stable with some stress',
                  status: 'Moderate',
                ),
                Divider(height: 0),
                _StatusTile(
                  icon: Icons.work_outline_rounded,
                  title: 'Stress load',
                  subtitle: 'Workload slightly high this week',
                  status: 'Watch closely',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Doctor / psychologist summary (high-level)
          Text(
            'Who do we suggest today?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.medical_services_rounded),
                  title: const Text('Doctor'),
                  subtitle: const Text(
                    'No urgent medical risk detected from patterns today.',
                  ),
                  trailing: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Not required',
                      style: TextStyle(
                        color: cs.onPrimaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.psychology_rounded),
                  title: const Text('Psychologist / counselor'),
                  subtitle: const Text(
                    'Mild stress signals – consider talking if it continues.',
                  ),
                  trailing: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.tertiaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Optional',
                      style: TextStyle(
                        color: cs.onTertiaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _RiskChip extends StatelessWidget {
  const _RiskChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  String get _text {
    if (value < 0.33) return 'Low';
    if (value < 0.66) return 'Moderate';
    return 'High';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.insights_rounded,
                size: 20,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.primaryContainer,
        child: Icon(icon, color: cs.onPrimaryContainer),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(
        status,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
