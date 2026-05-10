import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

// Employer fills: site address, description, estimated hours
// Shows price breakdown before confirming the booking
class BookingConfirmScreen extends StatefulWidget {
  final Map<String, dynamic> workerData;
  const BookingConfirmScreen({super.key, required this.workerData});

  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  int _estimatedHours = 4; // Default to 4 hours
  bool _isLoading = false;

  // Compute pricing in real-time as hours slider changes
  double get _dailyRate => (widget.workerData['dailyRate'] ?? 0).toDouble();
  double get _totalAmount => (_dailyRate * _estimatedHours) / 8;
  double get _platformFee => _totalAmount * AppConstants.platformFeePercent;
  double get _workerEarns => _totalAmount - _platformFee;

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final job = await ApiService().createJob({
        'workerId': widget.workerData['id'],
        'skillRequired': widget.workerData['skill'],
        'siteAddress': _addressController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'estimatedHours': _estimatedHours,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Booking sent! Worker will confirm shortly.'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/job-detail/${job.id}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Opens the UPI deep link — Android/iOS routes it to GPay, PhonePe, Paytm etc.
  // This is the standard way to trigger UPI without any package dependency.
  // Format: upi://pay?pa=<VPA>&pn=<Name>&am=<Amount>&tn=<Note>&cu=INR
  Future<void> _payViaUpi() async {
    final amount = _totalAmount.toStringAsFixed(2);
    // In production: replace with your platform's UPI VPA (e.g., shramiklink@ybl)
    final upiUrl = Uri.parse(
      'upi://pay?pa=shramiklink@ybl&pn=ShramikLink&am=$amount&tn=Job+Booking&cu=INR'
    );

    if (await canLaunchUrl(upiUrl)) {
      await launchUrl(upiUrl);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No UPI app found. Install GPay or PhonePe.'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ---- Worker summary ----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  child: Text(
                    (widget.workerData['name'] ?? 'W')[0].toUpperCase(),
                    style: AppTextStyles.headline3.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.workerData['name'] ?? '', style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.bold)),
                  Text((widget.workerData['skill'] ?? '').toString().replaceAll('_', ' '),
                    style: AppTextStyles.bodySecondary),
                ])),
                Text('₹${_dailyRate.toStringAsFixed(0)}/day',
                  style: AppTextStyles.body.copyWith(color: AppColors.primary,
                    fontWeight: FontWeight.bold)),
              ]),
            ),
            const SizedBox(height: 24),

            // ---- Job details form ----
            _Label('Site Address'),
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Flat 3B, Sector 14, Ghaziabad',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(top: 12, left: 12),
                  child: Icon(Icons.location_on_outlined, color: AppColors.primary),
                ),
              ),
              validator: (v) => v!.isEmpty ? 'Address is required' : null,
            ),
            const SizedBox(height: 16),

            _Label('Pincode'),
            TextFormField(
              controller: _pincodeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: '201001', counterText: ''),
              validator: (v) => v!.length != 6 ? 'Enter valid pincode' : null,
            ),
            const SizedBox(height: 16),

            _Label('Describe the Problem (optional)'),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g., Water pipe leaking in kitchen, needs urgent repair'),
            ),
            const SizedBox(height: 20),

            // ---- Hours slider ----
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _Label('Estimated Hours'),
              Text('$_estimatedHours hrs', style: AppTextStyles.body.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.bold)),
            ]),
            Slider(
              value: _estimatedHours.toDouble(),
              min: 1, max: 16, divisions: 15,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.surface,
              onChanged: (v) => setState(() => _estimatedHours = v.round()),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('1 hr', style: AppTextStyles.caption),
              Text('8 hrs (Full day)', style: AppTextStyles.caption),
              Text('16 hrs', style: AppTextStyles.caption),
            ]),

            const SizedBox(height: 24),

            // ---- Price breakdown ----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(children: [
                _PriceLine(label: 'Worker rate (${_estimatedHours}h)',
                  value: '₹${_totalAmount.toStringAsFixed(0)}'),
                const Divider(color: AppColors.divider, height: 20),
                _PriceLine(label: 'Platform fee (5%)',
                  value: '₹${_platformFee.toStringAsFixed(0)}'),
                const Divider(color: AppColors.divider, height: 20),
                _PriceLine(
                  label: 'Total to Pay',
                  value: '₹${_totalAmount.toStringAsFixed(0)}',
                  isBold: true,
                ),
                const SizedBox(height: 8),
                // UPI payment info badge
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(children: [
                    const Icon(Icons.shield_outlined, color: AppColors.success, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                      'Pay via GPay / PhonePe / Paytm after worker confirms',
                      style: AppTextStyles.caption.copyWith(color: AppColors.success)),
                    ),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 24),

            // Step 1: Book — sends the request to the worker
            ElevatedButton(
              onPressed: _isLoading ? null : _confirmBooking,
              child: _isLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Confirm & Notify Worker →'),
            ),

            const SizedBox(height: 12),

            // Step 2: Pay via UPI (available after booking is confirmed)
            // This opens any installed UPI app with pre-filled amount
            OutlinedButton.icon(
              onPressed: _payViaUpi,
              icon: const Text('₹', style: TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.bold)),
              label: const Text('Pay via UPI (GPay / PhonePe / Paytm)',
                style: TextStyle(color: AppColors.primary)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
  );
}

class _PriceLine extends StatelessWidget {
  final String label, value;
  final bool isBold;

  const _PriceLine({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: isBold ? AppTextStyles.body.copyWith(fontWeight: FontWeight.bold)
        : AppTextStyles.bodySecondary),
      Text(value, style: isBold
        ? AppTextStyles.price
        : AppTextStyles.body),
    ],
  );
}
