import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';
import '../screens/barcode_scanner_screen.dart';
import '../screens/sold_items_report_screen.dart'; // صفحة تقرير المبيعات

class SalesAndDiscountScreen extends StatefulWidget {
  const SalesAndDiscountScreen({super.key});

  @override
  State<SalesAndDiscountScreen> createState() => _SalesAndDiscountScreenState();
}

class _SalesAndDiscountScreenState extends State<SalesAndDiscountScreen> {
  final TextEditingController _manualBarcodeController = TextEditingController();

  // دالة معالجة إضافة الصنف بالباركود (سواء كاميرا أو يدوي)
  void _processBarcode(String barcode, CanteenProvider canteenData) {
    if (barcode.isEmpty) return;

    // 1. البحث الصارم عن الصنف في المخزن المستقل باستخدام الباركود فقط
    final matchedItem = canteenData.findItemByBarcode(barcode);

    if (matchedItem != null) {
      // 2. التحقق من وجود كمية كافية في المخزن
      if (matchedItem.quantity <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ تنبيه: صنف (${matchedItem.name}) نفد من المخزن!'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // 3. إضافة الصنف للفاتورة المؤقتة للبيع بناءً على بيانات المخزن فقط
    final saleItem = CanteenItem(
  id: matchedItem.id, // 👈 ده أساس ربط الخصم بالمخزن!
  name: matchedItem.name,
  barcode: matchedItem.barcode,
  quantity: 1.0,
  buyPrice: matchedItem.price * 0.8,
  sellPrice: matchedItem.price,
);

      canteenData.addItemLocally(saleItem);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ تم إضافة: ${matchedItem.name} (السعر: ${matchedItem.price} ج)'),
          backgroundColor: Colors.teal.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      // ❌ لو الباركود غير مسجل في المخزن، يتم رفضه تماماً ولا يضاف لأي مكان
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ الباركود ($barcode) غير مسجل في إدارة المخزن!'),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text('قسم البيع والخصم', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.teal.shade800,
        centerTitle: true,
        actions: [
          // 📊 زرار الانتقال لتقرير الأصناف المباعة الخاص بقسم البيع
          IconButton(
            icon: const Icon(Icons.assessment_outlined, color: Colors.white),
            tooltip: 'تقرير الأصناف المباعة',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const SoldItemsReportScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- كارت إدخال الباركود (كاميرا أو يدوي) ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // زرار الكاميرا السريع
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final scanned = await Navigator.of(context).push<String>(
                              MaterialPageRoute(builder: (ctx) => const BarcodeScannerScreen()),
                            );
                            if (scanned != null) {
                              _processBarcode(scanned, canteenData);
                            }
                          },
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('مسح بالـ كاميرا', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // خانة الإدخال اليدوي للباركود
                  TextField(
                    controller: _manualBarcodeController,
                    decoration: InputDecoration(
                      labelText: 'أو أدخل رقم الباركود يدوي واضغط إنتر',
                      prefixIcon: const Icon(Icons.keyboard_outlined, color: Colors.teal),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    onSubmitted: (value) {
                      _processBarcode(value.trim(), canteenData);
                      _manualBarcodeController.clear();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- جدول الأصناف الحالية في البيعة ---
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: canteenData.items.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد أصناف مضافة في الفاتورة الحالية..\nاقرأ الباركود للبدء.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      )
                    : ListView.builder(
                        itemCount: canteenData.items.length,
                        itemBuilder: (ctx, index) {
                          final item = canteenData.items[index];
                          return ListTile(
                            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('الباركود: ${item.barcode} | السعر: ${item.sellPrice} ج'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                canteenData.deleteItemLocally(item.id);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // --- زرار إتمام البيع و خصم المخزن وترحيله للتقرير ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                onPressed: canteenData.items.isEmpty
                    ? null
                    : () async {
                        // حساب إجماليات الفاتورة
                        double totalBuy = canteenData.items.fold(0.0, (sum, i) => sum + i.totalBuy);
                        double totalSell = canteenData.items.fold(0.0, (sum, i) => sum + i.TotalSales);
                        double totalProfit = canteenData.items.fold(0.0, (sum, i) => sum + i.profit);

                        final invoiceItems = canteenData.items.map((i) => InvoiceItemDetail(
                              name: i.name,
                              quantity: i.quantity,
                              sellPricePerUnit: i.sellPrice,
                              profit: i.profit,
                            )).toList();

                        // 1. حفظ الفاتورة في الأرشيف المالي للتقرير (بدون إضافة أي أصناف وهمية للمخزن)
                        await canteenData.saveCurrentInvoiceToArchive(
                          title: 'مبيعات قسم البيع (${DateTime.now().hour}:${DateTime.now().minute})',
                          items: invoiceItems,
                          totalBuy: totalBuy,
                          totalSell: totalSell,
                          totalProfit: totalProfit,
                        );

                        // 2. خصم الكميات الفعلية من المخزن المستقل سحابياً
                        await canteenData.deductQuantitiesFromInventory(canteenData.items);

                        // 3. تفريغ الأصناف المحلية بعد إتمام البيع بنجاح
                        canteenData.clearLocalItems();

                        // 4. رسالة نجاح
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('🎉 تم إتمام البيع، خصم الكميات من المخزن، وتسجيلها في التقرير بنجاح!'),
                              backgroundColor: Colors.green.shade800,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                child: const Text(
                  'إتمام البيع وخصم المخزن وترحيله للتقرير',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}