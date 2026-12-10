import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';

class SoldItemsReportScreen extends StatelessWidget {
  const SoldItemsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);
    final savedInvoices = canteenData.savedInvoices;

    
   // خريطة دقيقة لتجميع المبيعات الفعلية لكل صنف بدون أي زيادة وهمية
 final Map<String, Map<String, dynamic>> consolidatedItems = {};

for (var invoice in savedInvoices) {
  for (var item in invoice.items) {
    String key = item.name.trim(); // المفتاح بالاسم التنظيف

    if (consolidatedItems.containsKey(key)) {
      consolidatedItems[key]!['quantity'] += item.quantity;
      consolidatedItems[key]!['totalProfit'] += item.profit;
    } else {
      consolidatedItems[key] = {
        'name': item.name,
        'quantity': item.quantity,
        'price': item.sellPricePerUnit,
        'totalProfit': item.profit,
      };
    }
  }
}
final reportList = consolidatedItems.values.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          'تقرير الأصناف المباعة',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.shade800,
        centerTitle: true,
        elevation: 2,
        foregroundColor: Colors.white,
      ),
      body: reportList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart_rounded, size: 70, color: Colors.teal.shade200),
                  const SizedBox(height: 12),
                  const Text(
                    'لا توجد مبيعات مؤرشفة حتى الآن!',
                    style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // كارت ترحيبي يوضح إجمالي عدد الأصناف المختلفة المباعة
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.teal.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.analytics_outlined, color: Colors.teal, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          'إجمالي الأصناف المختلفة المباعة: ${reportList.length}',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.teal.shade900),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // جدول حصر الأصناف
                  Expanded(
                    child: Container(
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
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ListView.separated(
                          itemCount: reportList.length,
                          separatorBuilder: (ctx, i) => const Divider(height: 1, color: Colors.black12),
                          itemBuilder: (ctx, index) {
                            final row = reportList[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.teal.shade100,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(color: Colors.teal.shade900, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                row['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text(
                                'الكمية الإجمالية المباعة: ${row['quantity']} قطعة',
                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'الربح: ${row['totalProfit'].toStringAsFixed(2)} ج',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}