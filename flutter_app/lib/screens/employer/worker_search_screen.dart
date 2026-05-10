import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

// Employer searches for workers by skill + pincode
// Shows a list of available workers with ratings and daily rate
class WorkerSearchScreen extends StatefulWidget {
  final String skill;
  const WorkerSearchScreen({super.key, required this.skill});

  @override
  State<WorkerSearchScreen> createState() => _WorkerSearchScreenState();
}

class _WorkerSearchScreenState extends State<WorkerSearchScreen> {
  final _pincodeController = TextEditingController();
  List<Worker> _workers = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  String get _skillLabel => widget.skill.replaceAll('_', ' ')
    .split(' ').map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');

  Future<void> _search() async {
    final pincode = _pincodeController.text.trim();
    if (pincode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 6-digit pincode')));
      return;
    }

    setState(() { _isLoading = true; _hasSearched = true; });
    try {
      final workers = await ApiService().searchWorkers(widget.skill, pincode);
      setState(() => _workers = workers);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Find $_skillLabel')),
      body: Column(
        children: [
          // Pincode search bar
          Container(
            padding: const EdgeInsets.all(20),
            color: AppColors.surface,
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: 'Enter pincode (e.g. 201001)',
                    prefixIcon: Icon(Icons.location_on_outlined,
                      color: AppColors.primary),
                    counterText: '',
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _search,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(56, 56),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.search, color: Colors.black),
              ),
            ]),
          ),

          // Results
          Expanded(
            child: !_hasSearched
              ? _SearchPrompt(skillLabel: _skillLabel)
              : _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _workers.isEmpty
                  ? _NoResults(pincode: _pincodeController.text)
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _workers.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _WorkerCard(
                          worker: _workers[i],
                          onTap: () => context.push('/worker-detail/${_workers[i].id}'),
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}

class _SearchPrompt extends StatelessWidget {
  final String skillLabel;
  const _SearchPrompt({required this.skillLabel});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('📍', style: TextStyle(fontSize: 64)),
      const SizedBox(height: 16),
      Text('Find $skillLabel Near You', style: AppTextStyles.headline3,
        textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text('Enter your pincode to see\navailable workers in your area',
        style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
    ]),
  );
}

class _NoResults extends StatelessWidget {
  final String pincode;
  const _NoResults({required this.pincode});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('😔', style: TextStyle(fontSize: 64)),
      const SizedBox(height: 16),
      Text('No workers found in $pincode', style: AppTextStyles.headline3,
        textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text('Try a nearby pincode or check back later',
        style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
    ]),
  );
}

// Worker list card shown in search results
class _WorkerCard extends StatelessWidget {
  final Worker worker;
  final VoidCallback onTap;

  const _WorkerCard({required this.worker, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          // Avatar / photo
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withOpacity(0.2),
            backgroundImage: worker.profilePhotoUrl != null
              ? NetworkImage(worker.profilePhotoUrl!) : null,
            child: worker.profilePhotoUrl == null
              ? Text(worker.name[0].toUpperCase(),
                  style: AppTextStyles.headline3.copyWith(color: AppColors.primary))
              : null,
          ),
          const SizedBox(width: 14),

          // Name, rating, location
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(worker.name, style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold)),
              if (worker.isVerified) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: AppColors.primary, size: 14),
              ],
            ]),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.star, color: AppColors.warning, size: 14),
              const SizedBox(width: 2),
              Text('${worker.avgRating.toStringAsFixed(1)} · ${worker.totalJobs} jobs',
                style: AppTextStyles.caption),
            ]),
            const SizedBox(height: 2),
            Text(worker.city, style: AppTextStyles.caption,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),

          // Rate + availability
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(worker.rateDisplay, style: AppTextStyles.body.copyWith(
              color: AppColors.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Available Now', style: AppTextStyles.caption.copyWith(
                color: AppColors.success, fontSize: 10)),
            ),
          ]),
        ]),
      ),
    );
  }
}
