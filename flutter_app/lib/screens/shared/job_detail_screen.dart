import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';

// Full job detail screen — shown after booking or tapping a job card
// Employer sees: rating button (after completion)
// Worker sees: accept/complete buttons
class JobDetailScreen extends ConsumerStatefulWidget {
  final int jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  Job? _job;
  bool _isLoading = true;
  double _rating = 5.0;
  final _feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    // We load job list and find by ID — a dedicated GET /jobs/{id} can be added later
    try {
      final auth = ref.read(authProvider);
      List<Job> jobs;
      if (auth.role == 'WORKER') {
        jobs = await ApiService().getWorkerJobs();
      } else {
        jobs = await ApiService().getEmployerJobs();
      }
      final job = jobs.firstWhere((j) => j.id == widget.jobId,
        orElse: () => throw Exception('Job not found'));
      setState(() => _job = job);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitRating() async {
    if (_job == null) return;
    try {
      await ApiService().rateJob(
        _job!.id, _rating.round(), _feedbackController.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✓ Rating submitted! Payment released.'),
          backgroundColor: AppColors.success));
      _loadJob();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'COMPLETED': return AppColors.success;
      case 'ACCEPTED':
      case 'IN_PROGRESS': return AppColors.primary;
      case 'PENDING': return AppColors.warning;
      default: return AppColors.textHint;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isEmployer = auth.role == 'EMPLOYER';

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _job == null
          ? const Center(child: Text('Job not found'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ---- Status banner ----
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _statusColor(_job!.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _statusColor(_job!.status).withOpacity(0.4)),
                  ),
                  child: Row(children: [
                    Icon(Icons.circle, color: _statusColor(_job!.status), size: 12),
                    const SizedBox(width: 8),
                    Text('Job Status: ${_job!.status}',
                      style: AppTextStyles.body.copyWith(
                        color: _statusColor(_job!.status),
                        fontWeight: FontWeight.bold)),
                  ]),
                ),
                const SizedBox(height: 20),

                // ---- Job details ----
                _Section(title: 'Job Info', children: [
                  _DetailRow(label: 'Skill', value: _job!.skillRequired.replaceAll('_', ' ')),
                  _DetailRow(label: 'Worker', value: _job!.workerName ?? 'Not assigned'),
                  _DetailRow(label: 'Employer', value: _job!.employerName),
                  _DetailRow(label: 'Address', value: _job!.siteAddress),
                  if (_job!.description != null)
                    _DetailRow(label: 'Description', value: _job!.description!),
                  _DetailRow(label: 'Est. Hours', value: '${_job!.estimatedHours ?? 0} hours'),
                ]),
                const SizedBox(height: 16),

                // ---- Payment breakdown ----
                _Section(title: 'Payment', children: [
                  _DetailRow(label: 'Total', value: '₹${_job!.totalAmount?.toStringAsFixed(0) ?? '---'}'),
                  _DetailRow(label: 'Platform Fee', value: '₹${_job!.platformFee?.toStringAsFixed(0) ?? '---'}'),
                  _DetailRow(label: 'Worker Earns', value: '₹${_job!.workerEarnings.toStringAsFixed(0)}'),
                  _DetailRow(label: 'Payment', value: _job!.paymentStatus),
                ]),
                const SizedBox(height: 16),

                // ---- Rating section (employer, after completion) ----
                if (isEmployer && _job!.isCompleted && _job!.workerRating == null) ...[
                  _Section(title: 'Rate the Worker', children: [
                    const SizedBox(height: 8),
                    Center(
                      child: RatingBar.builder(
                        initialRating: _rating,
                        minRating: 1,
                        itemCount: 5,
                        itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                        itemBuilder: (ctx, _) => const Icon(
                          Icons.star, color: AppColors.warning),
                        onRatingUpdate: (r) => setState(() => _rating = r),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _feedbackController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Share your experience with this worker...'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _submitRating,
                      child: const Text('Submit Rating & Release Payment'),
                    ),
                  ]),
                ]

                // Show submitted rating
                else if (_job!.workerRating != null) ...[
                  _Section(title: 'Rating Given', children: [
                    Row(children: [
                      ...List.generate(_job!.workerRating!, (_) =>
                        const Icon(Icons.star, color: AppColors.warning, size: 20)),
                    ]),
                    if (_job!.workerFeedback != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_job!.workerFeedback!, style: AppTextStyles.bodySecondary),
                      ),
                  ]),
                ],
              ],
            ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTextStyles.headline3),
      const SizedBox(height: 12),
      ...children,
    ]),
  );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 100,
        child: Text(label, style: AppTextStyles.bodySecondary)),
      Expanded(child: Text(value, style: AppTextStyles.body)),
    ]),
  );
}
