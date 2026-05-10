import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

// Employer views worker's full profile: bio, rating, experience, rate
// Then taps "Book Now" to proceed to booking confirmation
class WorkerDetailScreen extends StatefulWidget {
  final int workerId;
  const WorkerDetailScreen({super.key, required this.workerId});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen> {
  Worker? _worker;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWorker();
  }

  Future<void> _loadWorker() async {
    try {
      final worker = await ApiService().getWorkerProfile(widget.workerId);
      setState(() => _worker = worker);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _worker == null
          ? const Center(child: Text('Worker not found'))
          : _WorkerDetailBody(worker: _worker!),
    );
  }
}

class _WorkerDetailBody extends StatelessWidget {
  final Worker worker;
  const _WorkerDetailBody({required this.worker});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ---- Hero header with profile photo ----
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary.withOpacity(0.6), AppColors.background],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.surface,
                    backgroundImage: worker.profilePhotoUrl != null
                      ? NetworkImage(worker.profilePhotoUrl!) : null,
                    child: worker.profilePhotoUrl == null
                      ? Text(worker.name[0].toUpperCase(),
                          style: AppTextStyles.headline1.copyWith(color: AppColors.primary))
                      : null,
                  ),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(worker.name, style: AppTextStyles.headline3),
                    if (worker.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, color: AppColors.primary, size: 18),
                    ],
                  ]),
                ],
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ---- Quick stats row ----
              Row(children: [
                _InfoChip(icon: Icons.star, label: '${worker.avgRating.toStringAsFixed(1)} ⭐',
                  color: AppColors.warning),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.work_outline,
                  label: '${worker.totalJobs} jobs', color: AppColors.primary),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.location_on_outlined,
                  label: worker.city, color: AppColors.textSecondary),
              ]),
              const SizedBox(height: 20),

              // ---- Skill + Rate card ----
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Skill', style: AppTextStyles.caption),
                      Text(worker.skillDisplay, style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold)),
                    ]),
                    Container(width: 1, height: 40, color: AppColors.divider),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('Daily Rate', style: AppTextStyles.caption),
                      Text(worker.rateDisplay, style: AppTextStyles.price),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---- Bio ----
              if (worker.bio != null && worker.bio!.isNotEmpty) ...[
                Text('About', style: AppTextStyles.headline3),
                const SizedBox(height: 8),
                Text(worker.bio!, style: AppTextStyles.body),
                const SizedBox(height: 20),
              ],

              // ---- Verification status ----
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: worker.isVerified
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: worker.isVerified
                      ? AppColors.success.withOpacity(0.3)
                      : AppColors.warning.withOpacity(0.3)),
                ),
                child: Row(children: [
                  Icon(
                    worker.isVerified ? Icons.verified_user : Icons.info_outline,
                    color: worker.isVerified ? AppColors.success : AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    worker.isVerified
                      ? 'Aadhaar verified by ShramikLink'
                      : 'Aadhaar verification in progress',
                    style: AppTextStyles.body.copyWith(
                      color: worker.isVerified ? AppColors.success : AppColors.warning,
                    ),
                  )),
                ]),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Text(label, style: AppTextStyles.caption.copyWith(color: color)),
    ]),
  );
}
