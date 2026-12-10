import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';

class InvoiceSearchScreen extends StatelessWidget {
  const InvoiceSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canteenProvider = Provider.of<CanteenProvider>(context);
    final savedInvoices = canteenProvider.savedInvoices;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الفواتير المحفوظة'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: savedInvoices.isEmpty
          ? const Center(
              child: Text(
                'لا توجد فواتير محفوظة حتى الآن!',
                style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            )
          : ListView.builder(
              itemCount: savedInvoices.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (ctx, index) {
                final invoice = savedInvoices[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    // عند الضغط على الكارت، يتم فتح تفاصيل الفاتورة
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => FullInvoiceDetailsScreen(invoice: invoice),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // اسم الفاتورة والـ ID
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                invoice.title, // اسم الفاتورة من فوق
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ID: ${invoice.id}', // رقم الـ ID تحته
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          
                          // الأزرار بجانب بعضها (نسخ + حذف)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // زر النسخ
                              IconButton(
                                icon: const Icon(Icons.copy, color: Colors.teal),
                                tooltip: 'نسخ الـ ID',
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: invoice.id));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('تم نسخ الـ ID: ${invoice.id}')),
                                  );
                                },
                              ),
                              // زر الحذف مع رسالة تأكيد
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                tooltip: 'حذف الفاتورة',
                                onPressed: () {
                                  _showDeleteDialog(context, canteenProvider, invoice.id, invoice.title);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // نافذة تأكيد الحذف
  void _showDeleteDialog(BuildContext context, CanteenProvider provider, String id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الفاتورة'),
        content: Text('هل أنت متأكد من حذف فاتورة "$title" من الأرشيف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              provider.deleteSavedInvoice(id); // سيتم إضافة هذه الدالة في الـ Provider
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف الفاتورة بنجاح')),
              );
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

// --- شاشة عرض تفاصيل الفاتورة كاملة عند الضغط عليها ---
class FullInvoiceDetailsScreen extends StatelessWidget {
  final SavedInvoice invoice;

  const FullInvoiceDetailsScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.title),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس التفاصيل (الـ ID والتاريخ)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ID: ${invoice.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.teal),
                ),
                Text(
                  invoice.date,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            const Divider(thickness: 1.5, height: 20),

            // شريط الإجماليات (الشراء، البيع، الربح)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الشراء: ${invoice.totalBuy.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('البيع: ${invoice.totalSell.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('الربح: ${invoice.totalProfit.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            const Divider(thickness: 1.5, height: 20),

            const Text(
              'الأصناف المسجلة في هذه الفاتورة:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
            ),
            const SizedBox(height: 10),

            // جدول أو قائمة الأصناف داخل الفاتورة
            Expanded(
              child: ListView.builder(
                itemCount: invoice.items.length,
                itemBuilder: (ctx, i) {
                  final item = invoice.items[i];
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('الكمية: ${item.quantity} | سعر البيع: ${item.sellPricePerUnit}'),
                      trailing: Text(
                        'الربح: ${item.profit.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}