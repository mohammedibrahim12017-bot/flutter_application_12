import 'package:flutter/material.dart';

class CanteenSummaryCard extends StatelessWidget {
  final double totalExisting;
  final double totalRequired;
  final double difference;
  final double totalProfitInvoices;
  final double totalDeductions;
  final double netProfitAfterDeductions;

  const CanteenSummaryCard({
    super.key,
    required this.totalExisting,
    required this.totalRequired,
    required this.difference,
    required this.totalProfitInvoices,
    required this.totalDeductions,
    required this.netProfitAfterDeductions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ملخص التقفيل والحسابات:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const Divider(thickness: 1.5),
          _buildResultRow('إجمالي الموجود:', totalExisting, Colors.black),
          _buildResultRow('إجمالي المطلوب:', totalRequired, Colors.black),
          const Divider(),
          _buildResultRow(
            difference >= 0 ? 'الزيادة (فائض):' : 'العجز:',
            difference.abs(),
            difference >= 0 ? Colors.green : Colors.red,
          ),
          const Divider(),
          _buildResultRow('إجمالي أرباح الفواتير:', totalProfitInvoices, Colors.green.shade800),
          _buildResultRow('إجمالي الخصومات:', totalDeductions, Colors.orange.shade800),
          const Divider(thickness: 1.5),
          _buildResultRow(
            'صافي الربح النهائي:',
            netProfitAfterDeductions,
            netProfitAfterDeductions >= 0 ? Colors.blue.shade800 : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String title, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          Text(
            '${amount.toStringAsFixed(2)} جنيه',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}