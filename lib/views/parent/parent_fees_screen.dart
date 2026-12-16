import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class StaticFeeRecordItem {
  final String studentId;
  final String monthLabel;
  final double amount;
  final String status;
  final String? receiptRef;

  const StaticFeeRecordItem({
    required this.studentId,
    required this.monthLabel,
    required this.amount,
    required this.status,
    this.receiptRef,
  });
}

class ParentFeesScreen extends StatefulWidget {
  final String? studentId;
  final String childName;
  final double feeDue;
  final String paymentPortalUrl;

  const ParentFeesScreen({
    super.key,
    this.studentId = 'S-01',
    this.childName = 'Student Name',
    this.feeDue = 2500.0,
    this.paymentPortalUrl = 'https://mot.rangzza.in/pay',
  });

  @override
  State<ParentFeesScreen> createState() => _ParentFeesScreenState();
}

class _ParentFeesScreenState extends State<ParentFeesScreen> {
  final List<StaticFeeRecordItem> _fees = const [
    StaticFeeRecordItem(
      studentId: 'S-01',
      monthLabel: 'December 2026 Tuition Fee',
      amount: 2500,
      status: 'Due',
    ),
    StaticFeeRecordItem(
      studentId: 'S-01',
      monthLabel: 'November 2026 Tuition Fee',
      amount: 2500,
      status: 'Paid',
      receiptRef: 'RCPT-2026-1104',
    ),
    StaticFeeRecordItem(
      studentId: 'S-01',
      monthLabel: 'October 2026 Tuition Fee',
      amount: 2500,
      status: 'Paid',
      receiptRef: 'RCPT-2026-1019',
    ),
  ];

  List<StaticFeeRecordItem> get _filteredFees {
    if (widget.studentId == null || widget.studentId!.isEmpty) {
      return _fees;
    }
    final matching =
    _fees.where((item) => item.studentId == widget.studentId).toList();
    return matching.isNotEmpty ? matching : _fees;
  }

  Future<void> _openPaymentPortal() async {
    final String separator = widget.paymentPortalUrl.contains('?') ? '&' : '?';
    final String studentParam =
    (widget.studentId != null && widget.studentId!.isNotEmpty)
        ? '${separator}student_id=${Uri.encodeComponent(widget.studentId!)}'
        : '';
    final Uri uri = Uri.parse('${widget.paymentPortalUrl}$studentParam');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fees = _filteredFees;
    final bool hasBalanceDue = widget.feeDue > 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: hasBalanceDue ? Colors.orange.shade50 : Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fee Summary (${widget.childName})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Current Balance Due: ₹${widget.feeDue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (hasBalanceDue)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Pay Now (Opens Official Payment Portal)'),
                    onPressed: _openPaymentPortal,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Billing & Payment History',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...fees.map(
              (f) => Card(
            child: ListTile(
              title: Text(f.monthLabel),
              subtitle: Text(
                f.receiptRef != null
                    ? 'Receipt: ${f.receiptRef}'
                    : 'Awaiting Payment',
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${f.amount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    f.status,
                    style: TextStyle(
                      color: f.status == 'Paid' ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}