import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';

// Worker's main screen after login.
// Shows: availability toggle, active job, nearby job requests, earnings summary
class WorkerDashboard extends ConsumerStatefulWidget {
  const WorkerDashboard({super.key});

  @override
  ConsumerState<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends ConsumerState<WorkerDashboard> {
  final _api = ApiService();
  String _availability = 'OFFLINE';
  List<Job> _myJobs = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  final List<String> _availabilityOptions = [
    'AVAILABLE_NOW',
    'AVAILABLE_TOMORROW',
    'OFFLINE',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final jobs = await _api.getWorkerJobs();
      setState(() {
        _myJobs = jobs;
        // Derive availability from active job status
        final hasActiveJob = jobs.any((j) => j.isActive);
        if (hasActiveJob && _availability == 'AVAILABLE_NOW') {
          _availability = 'BUSY';
        }
      });
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setAvailability(String status) async {
    try {
      await _api.updateAvailability(status);
      setState(() => _availability = status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_availabilityLabel(status)),
          backgroundColor: _availabilityColor(status),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _updateJobStatus(int jobId, String status) async {
    try {
      await _api.updateJobStatus(jobId, status);
      _loadData();
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  String _availabilityLabel(String s) {
    switch (s) {
      case 'AVAILABLE_NOW': return '🟢 You are now Available';
      case 'AVAILABLE_TOMORROW': return '🟡 Set to Available Tomorrow';
      default: return '⭕ You are Offline';
    }
  }

  Color _availabilityColor(String s) {
    switch (s) {
      case 'AVAILABLE_NOW': return AppColors.success;
      case 'AVAILABLE_TOMORROW': return AppColors.warning;
      default: return AppColors.textHint;
    }
  }

  // Total earnings from completed jobs
  double get _totalEarnings => _myJobs
      .where((j) => j.isCompleted)
      .fold(0.0, (sum, j) => sum + j.workerEarnings);

  List<Job> get _pendingJobs => _myJobs.where((j) => j.isPending).toList();
  List<Job> get _activeJobs => _myJobs.where((j) => j.isActive).toList();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // ---- Top Bar ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Namaste! 👋', style: AppTextStyles.bodySecondary),
                        Text(auth.name ?? 'Worker', style: AppTextStyles.headline2),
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

              // ---- Availability Toggle Card ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary.withOpacity(0.2), AppColors.surface],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _availabilityColor(_availability),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Your Status', style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 12),
                        // 3-option toggle
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: _availabilityOptions.map((opt) {
                              final isSelected = _availability == opt;
                              String label = opt == 'AVAILABLE_NOW'
                                ? 'Now' : opt == 'AVAILABLE_TOMORROW'
                                ? 'Tomorrow' : 'Offline';
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => _setAvailability(opt),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.all(4),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                        ? _availabilityColor(opt)
                                        : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.caption.copyWith(
                                        color: isSelected
                                          ? Colors.black
                                          : AppColors.textSecondary,
                                        fontWeight: isSelected
                                          ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // ---- Stats Row ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    _StatCard(
                      label: 'Total Earned',
                      value: '₹${_totalEarnings.toStringAsFixed(0)}',
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Jobs Done',
                      value: '${_myJobs.where((j) => j.isCompleted).length}',
                      icon: Icons.check_circle_outline,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Pending',
                      value: '${_pendingJobs.length}',
                      icon: Icons.pending_outlined,
                      color: AppColors.warning,
                    ),
                  ]),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ---- Active Jobs ----
              if (_activeJobs.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Active Job 🔥', style: AppTextStyles.headline3),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: _ActiveJobCard(
                        job: _activeJobs[i],
                        onComplete: () => _updateJobStatus(_activeJobs[i].id, 'COMPLETED'),
                      ),
                    ),
                    childCount: _activeJobs.length,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],

              // ---- Pending Job Requests ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Job Requests', style: AppTextStyles.headline3),
                ),
              ),

              if (_isLoading)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  ),
                )
              else if (_pendingJobs.isEmpty)
                SliverToBoxAdapter(
                  child: _EmptyState(
                    message: _availability == 'OFFLINE'
                      ? 'Go online to receive job requests'
                      : 'No job requests right now.\nCheck back soon!',
                    icon: _availability == 'OFFLINE'
                      ? Icons.wifi_off_outlined : Icons.work_outline,
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: _JobRequestCard(
                        job: _pendingJobs[i],
                        onAccept: () => _updateJobStatus(_pendingJobs[i].id, 'ACCEPTED'),
                        onReject: () => _updateJobStatus(_pendingJobs[i].id, 'CANCELLED'),
                      ),
                    ),
                    childCount: _pendingJobs.length,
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

// Small stat card widget
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value,
    required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.headline3.copyWith(color: color)),
          Text(label, style: AppTextStyles.caption),
        ]),
      ),
    );
  }
}

// Incoming job request card with Accept/Reject
class _JobRequestCard extends StatelessWidget {
  final Job job;
  final VoidCallback onAccept, onReject;

  const _JobRequestCard({required this.job, required this.onAccept, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              job.skillRequired.replaceAll('_', ' '),
              style: AppTextStyles.caption.copyWith(color: AppColors.warning),
            ),
          ),
          Text('₹${job.totalAmount?.toStringAsFixed(0) ?? '---'}',
            style: AppTextStyles.price),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 16),
          const SizedBox(width: 4),
          Expanded(child: Text(job.siteAddress, style: AppTextStyles.bodySecondary,
            maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        if (job.description != null) ...[
          const SizedBox(height: 4),
          Text(job.description!, style: AppTextStyles.caption,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
        const SizedBox(height: 6),
        Text('~${job.estimatedHours ?? 0} hours · by ${job.employerName}',
          style: AppTextStyles.caption),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: onAccept,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Accept'),
            ),
          ),
        ]),
      ]),
    );
  }
}

// Active (accepted) job card with Mark Complete button
class _ActiveJobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onComplete;

  const _ActiveJobCard({required this.job, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Active Job', style: AppTextStyles.body.copyWith(
            color: AppColors.success, fontWeight: FontWeight.bold)),
          Text('₹${job.workerEarnings.toStringAsFixed(0)} to earn',
            style: AppTextStyles.body.copyWith(color: AppColors.success)),
        ]),
        const SizedBox(height: 8),
        Text(job.siteAddress, style: AppTextStyles.body),
        Text('Client: ${job.employerName}', style: AppTextStyles.bodySecondary),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: onComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            minimumSize: const Size(double.infinity, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Mark as Complete ✓', style: TextStyle(color: Colors.white)),
        ),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(children: [
        Icon(icon, size: 64, color: AppColors.textHint),
        const SizedBox(height: 16),
        Text(message, style: AppTextStyles.bodySecondary,
          textAlign: TextAlign.center),
      ]),
    );
  }
}
