import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';

class ClosingArchiveScreen extends StatelessWidget {
  const ClosingArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          'أرشيف تقفيلات الورديات',
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal.shade800,
        elevation: 2,
        foregroundColor: Colors.white,
      ),
      body: canteenData.savedClosings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.archive_outlined, size: 70, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    'لا توجد تقفيلات محفوظة في الأرشيف بعد',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: canteenData.savedClosings.length,
              itemBuilder: (context, index) {
                final closing = canteenData.savedClosings[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ExpansionTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.teal,
                      child: Icon(Icons.lock_clock, color: Colors.white),
                    ),
                    title: Text(
                      closing.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      'التاريخ: ${closing.date}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children: [
                            const Divider(),
                            _buildInfoRow('إجمالي الموجودات:', '${closing.totalExisting} جنيه', Colors.blue.shade800),
                            _buildInfoRow('إجمالي المطلوب:', '${closing.totalRequired} جنيه', Colors.indigo.shade800),
                            _buildInfoRow('الفرق (عجز / زيادة):', '${closing.difference} جنيه', closing.difference >= 0 ? Colors.green : Colors.red),
                            _buildInfoRow('صافي الربح:', '${closing.netProfit} جنيه', Colors.teal.shade800),
                            const SizedBox(height: 10),
                            // زر لحذف تقفيلة قديمة لو احتجت
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                onPressed: () {
                                  canteenData.deleteSavedClosing(closing.id);
                                },
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('حذف من الأرشيف'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}