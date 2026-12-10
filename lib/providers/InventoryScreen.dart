import 'package:flutter/material.dart';
import 'package:flutter_application_12/screens/barcode_scanner_screen.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  void _showAddOrEditItemDialog(BuildContext context, {InventoryItem? itemToEdit}) {
    final canteenData = Provider.of<CanteenProvider>(context, listen: false);
    final TextEditingController nameController = TextEditingController(text: itemToEdit?.name ?? '');
    final TextEditingController barcodeController = TextEditingController(text: itemToEdit?.barcode ?? '');
    final TextEditingController priceController = TextEditingController(text: itemToEdit?.price.toString() ?? '');
    final TextEditingController qtyController = TextEditingController(text: itemToEdit?.quantity.toString() ?? '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(itemToEdit == null ? 'إضافة منتج جديد للمخزن' : 'تعديل بيانات المنتج', 
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'اسم المنتج',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: barcodeController,
                decoration: InputDecoration(
                  labelText: 'باركود المنتج',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.teal),
                    tooltip: 'مسح بالكاميرا',
                    onPressed: () async {
                      final scannedCode = await Navigator.of(context).push<String>(
                        MaterialPageRoute(builder: (c) => const BarcodeScannerScreen()),
                      );
                      if (scannedCode != null && scannedCode.isNotEmpty) {
                        barcodeController.text = scannedCode;
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'سعر البيع (جنيه)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'الكمية بالمخزن',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
            onPressed: () {
              final name = nameController.text.trim();
              final barcode = barcodeController.text.trim();
              final price = double.tryParse(priceController.text) ?? 0.0;
              final qty = int.tryParse(qtyController.text) ?? 0;

              if (name.isEmpty || barcode.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يرجى إدخال اسم المنتج ورقم الباركود على الأقل!')),
                );
                return;
              }

              if (itemToEdit == null) {
                canteenData.addInventoryItem(name: name, barcode: barcode, price: price, quantity: qty);
              } else {
                // لو حبيت تعمل تحديث لاحقاً
              }

              Navigator.of(ctx).pop();
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);
    final filteredItems = canteenData.inventoryItems.where((item) {
      return item.name.contains(_searchQuery) || item.barcode.contains(_searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text('إدارة المخزن والباركود', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // خانة البحث السريع في المخزن
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'بحث باسم المنتج أو الباركود...',
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 15),
            // قائمة المنتجات المخزنة
            Expanded(
              child: filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 70, color: Colors.teal.shade200),
                          const SizedBox(height: 10),
                          const Text('لا توجد منتجات مسجلة في المخزن بعد', style: TextStyle(color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (ctx, index) {
                        final item = filteredItems[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.only(bottom: 10),
                          elevation: 1,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade50,
                              child: const Icon(Icons.shopping_bag, color: Colors.teal),
                            ),
                            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('الباركود: ${item.barcode} | السعر: ${item.price} ج | الكمية: ${item.quantity}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => canteenData.removeInventoryItem(item.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة منتج'),
        onPressed: () => _showAddOrEditItemDialog(context),
      ),
    );
  }
}