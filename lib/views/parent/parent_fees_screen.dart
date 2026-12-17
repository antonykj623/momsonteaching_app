import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/model_datas/fee_collection_entity.dart';
import '../../data/model_datas/studentdata_entity.dart';
import '../../data/services/StudentServices.dart';
import '../utilities/utils.dart';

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
  StudentdataData? _selectedStudent;
  final List<StudentdataData> studentdata = [];
  final List<FeeCollectionData> feeList = [];

  bool _isLoaderShowing = false;

  void _showLoader() {
    if (!mounted || _isLoaderShowing) return;
    _isLoaderShowing = true;
    Utils().showLoaderDialog(context);
  }

  void _hideLoader() {
    if (!_isLoaderShowing) return;
    _isLoaderShowing = false;
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getParentChildren();
      }
    });
  }

  Future<void> getParentChildren() async {
    _showLoader();

    try {
      final StudentdataEntity studentdataEntity =
      await StudentService().getChildrenData();
      _hideLoader();

      if (!mounted) return;

      final List<StudentdataData> fetchedStudents =
          studentdataEntity.data ?? [];

      if (studentdataEntity.success && fetchedStudents.isNotEmpty) {
        setState(() {
          studentdata
            ..clear()
            ..addAll(fetchedStudents);
          _selectedStudent = studentdata.first;
        });

        await getFeeCollectionData();
      }
    } catch (e) {
      debugPrint('getParentChildren error: $e');
      _hideLoader();
    }
  }

  Future<void> getFeeCollectionData() async {
    final StudentdataData? student = _selectedStudent;
    if (student == null) return;

    final String studentId = student.id?.toString() ?? '';
    if (studentId.isEmpty) return;

    _showLoader();

    try {
      final FeeCollectionEntity feeEntity =
      await StudentService().getFeeCollectionByStudent(studentId);
      _hideLoader();

      if (!mounted) return;

      final List<FeeCollectionData> fetchedFees =
      (feeEntity.success && feeEntity.data != null) ? feeEntity.data! : [];

      setState(() {
        feeList
          ..clear()
          ..addAll(fetchedFees);
      });
    } catch (e) {
      debugPrint('getFeeCollectionData error: $e');
      _hideLoader();
    }
  }

  String _paymentStatusText(dynamic paidStatus) {
    return (paidStatus == 1 || paidStatus.toString() == '1')
        ? 'Paid'
        : 'Unpaid';
  }

  String _verifiedStatusText(dynamic verifiedStatus) {
    return (verifiedStatus == 1 || verifiedStatus.toString() == '1')
        ? 'Verified'
        : 'Pending Verification';
  }

  Future<void> openPaymentPortal(BuildContext context) async {
    final Uri? uri = Uri.tryParse(widget.paymentPortalUrl.trim());
    if (uri == null || !uri.hasScheme) return;

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open payment portal')),
        );
      }
    } catch (e) {
      debugPrint('openPaymentPortal error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open payment portal')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (studentdata.isNotEmpty)
          DropdownButtonFormField<StudentdataData>(
            value: _selectedStudent,
            decoration: const InputDecoration(
              labelText: 'Select Student',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            items: studentdata
                .map(
                  (student) => DropdownMenuItem<StudentdataData>(
                value: student,
                child: Text(student.name?.toString() ?? ''),
              ),
            )
                .toList(),
            onChanged: (StudentdataData? newValue) {
              if (newValue == null || newValue == _selectedStudent) return;
              setState(() {
                _selectedStudent = newValue;
              });
              getFeeCollectionData();
            },
          ),
        const SizedBox(height: 16),
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Fees & Payment History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (widget.paymentPortalUrl.trim().isNotEmpty)
              TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Pay Online'),
                onPressed: () => openPaymentPortal(context),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (feeList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No fee records found for this student.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: feeList.length,
            itemBuilder: (context, index) {
              final item = feeList[index];

              final DateTime? parsedCreated = item.createdAt != null
                  ? DateTime.tryParse(item.createdAt.toString())?.toLocal()
                  : null;
              final String formattedDate = parsedCreated != null
                  ? DateFormat('dd MMM yyyy, hh:mm a').format(parsedCreated)
                  : (item.createdAt?.toString() ?? '');

              final String studentName =
                  item.student?.name?.toString().trim() ??
                      _selectedStudent?.name?.toString().trim() ??
                      '';
              final String parentName =
                  item.parentUser?.name?.toString().trim() ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.name?.toString() ?? 'Fee Item',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(
                              _paymentStatusText(item.paidStatus),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Amount: ₹${item.amount ?? 0}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Status: ${_verifiedStatusText(item.verifiedStatus)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (item.description != null &&
                          item.description.toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(item.description.toString()),
                      ],
                      if (studentName.isNotEmpty || parentName.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          [
                            if (studentName.isNotEmpty) 'Student: $studentName',
                            if (parentName.isNotEmpty) 'Parent: $parentName',
                          ].join(' • '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                      if (item.remarks != null &&
                          item.remarks.toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Remarks: ${item.remarks}',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                      if (formattedDate.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          formattedDate,
                          style:
                          const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}