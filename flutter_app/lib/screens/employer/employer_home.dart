import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class EmployerHome extends ConsumerStatefulWidget {
  const EmployerHome({super.key});

  @override
  ConsumerState<EmployerHome> createState() => _EmployerHomeState();
}

class _EmployerHomeState extends ConsumerState<EmployerHome> {
  List<Job> _recentJobs = [];
  bool _isLoading = true;

  // Using Flutter Icons instead of emojis â€” emojis break on some emulators
  static const _skills = [
    {'skill': 'PLUMBER',      'label': 'Plumber',      'icon': Icons.water_drop,        'color': 0xFF1565C0},
    {'skill': 'ELECTRICIAN',  'label': 'Electrician',  'icon': Icons.electric_bolt,     'color': 0xFFF57F17},
    {'skill': 'CARPENTER',    'label': 'Carpenter',    'icon': Icons.handyman,           'color': 0xFF4E342E},
    {'skill': 'PAINTER',      'label': 'Painter',      'icon': Icons.format_paint,       'color': 0xFF6A1B9A},
    {'skill': 'MASON',        'label': 'Mason',        'icon': Icons.foundation,         'color': 0xFF37474F},
    {'skill': 'AC_TECHNICIAN','label': 'AC Repair',   'icon': Icons.ac_unit,            'color': 0xFF006064},
    {'skill': 'WELDER',       'label': 'Welder',       'icon': Icons.whatshot,           'color': 0xFFBF360C},
    {'skill': 'GENERAL_LABOR','label': 'General',     'icon': Icons.construction,       'color': 0xFF2E7D32},
  ];

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    try {
      final jobs = await ApiService().getEmployerJobs();
      if (mounted) setState(() { _recentJobs = jobs.take(5).toList(); });
    } catch (_) {}
    finally { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadJobs,
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Hello ðŸ‘‹', style: AppTextStyles.bodySecondary),
                        Text(auth.name ?? 'Employer', style: AppTextStyles.headline2),
                      ]),
                      GestureDetector(
                        onTap: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (mounted) context.go('/login');
                        },
                        child: const CircleAvatar(
                          backgroundColor: AppColors.surface,
                          child: Icon(Icons.person_outline, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00D1C1), Color(0xFF0088A8)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Find a Verified Worker',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 4),
                      const Text('in under 5 minutes Â· Pay via UPI',
                        style: TextStyle(color: Colors.black87)),
                      const SizedBox(height: 12),
                      Row(children: [
                        _TrustBadge(label: 'Aadhaar Verified'),
                        const SizedBox(width: 8),
                        _TrustBadge(label: 'Rated Workers'),
                      ]),
                    ]),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('What do you need?', style: AppTextStyles.headline3),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 12,
                    crossAxisSpacing: 12, childAspectRatio: 1.5,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final s = _skills[i];
                      return _SkillCard(
                        label: s['label'] as String,
                        icon: s['icon'] as IconData,
                        color: Color(s['color'] as int),
                        onTap: () => context.push('/worker-search?skill=${s['skill']}'),
                      );
                    },
                    childCount: _skills.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Recent Bookings', style: AppTextStyles.headline3),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              if (_isLoading)
                const SliverToBoxAdapter(child: Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: AppColors.primary),
                )))
              else if (_recentJobs.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Text('No bookings yet. Hire your first worker above!',
                      style: AppTextStyles.bodySecondary),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      child: _RecentJobTile(
                        job: _recentJobs[i],
                        onTap: () => context.push('/job-detail/${_recentJobs[i].id}'),
                      ),
                    ),
                    childCount: _recentJobs.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final String label;
  const _TrustBadge({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
  );
}

class _SkillCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SkillCard({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 10),
          Expanded(child: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
        ]),
      ),
    );
  }
}

class _RecentJobTile extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  const _RecentJobTile({required this.job, required this.onTap});

  Color _statusColor() {
    if (job.isCompleted) return AppColors.success;
    if (job.isActive) return AppColors.primary;
    if (job.isPending) return AppColors.warning;
    return AppColors.textHint;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _statusColor().withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.work_outline, color: _statusColor(), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(job.skillRequired.replaceAll('_', ' '),
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text(job.siteAddress, style: AppTextStyles.caption,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _statusColor().withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(job.status, style: TextStyle(color: _statusColor(), fontSize: 10)),
            ),
            const SizedBox(height: 4),
            Text('Rs.${job.totalAmount?.toStringAsFixed(0) ?? '---'}',
              style: AppTextStyles.caption),
          ]),
        ]),
      ),
    );
  }
}
