import 'package:flutter/material.dart';
import 'package:flutter_application_12/screens/barcode_scanner_screen.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';

class AddItemScreen extends StatefulWidget {
  final CanteenItem? item;
  const AddItemScreen({super.key, this.item});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _buyPriceController = TextEditingController();
  final _sellPriceController = TextEditingController();

  @override

  
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameController.text = widget.item!.name;
      _qtyController.text = widget.item!.quantity.toString();
      _buyPriceController.text = widget.item!.buyPrice.toString();
      _sellPriceController.text = widget.item!.sellPrice.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _buyPriceController.dispose();
    _sellPriceController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final String name = _nameController.text.trim();
      final double quantity = double.tryParse(_qtyController.text) ?? 1.0;
      final double buyPrice = double.tryParse(_buyPriceController.text) ?? 0.0;
      final double sellPrice = double.tryParse(_sellPriceController.text) ?? 0.0;

      final provider = Provider.of<CanteenProvider>(context, listen: false);

    if (widget.item == null) {
        // ➕ إضافة صنف جديد محلياً باستخدام كائن CanteenItem وتوليد ID فريد
        final newItem = CanteenItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          barcode: barcodeController.text.trim(), // 👈 أخذ الباركود من خانة الإدخال لو موجودة
          quantity: quantity,
          buyPrice: buyPrice,
          sellPrice: sellPrice,
        );
        provider.addItemLocally(newItem);
      } else {
        // ✏️ تعديل الصنف الموجود محلياً
        final updatedItem = CanteenItem(
          id: widget.item!.id,
          name: name,
          barcode: barcodeController.text.trim(), // 👈 الحفاظ على أو تحديث الباركود عند التعديل
          quantity: quantity,
          buyPrice: buyPrice,
          sellPrice: sellPrice,
        );
        provider.updateItemLocally(updatedItem);
      }
      Navigator.of(context).pop();
    }
  }
   final TextEditingController barcodeController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.item != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: Text(
          isEditing ? 'تعديل الصنف' : 'إضافة صنف جديد',
          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal.shade800,
        elevation: 2,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
        TextField(
  controller: barcodeController,
  decoration: InputDecoration(
    labelText: 'باركود المنتج',
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    prefixIcon: const Icon(Icons.qr_code_scanner, color: Colors.teal),
    suffixIcon: IconButton(
      icon: const Icon(Icons.camera_alt, color: Colors.teal),
      tooltip: 'مسح بالكاميرا',
      onPressed: () async {
        // فتح شاشة الكاميرا واستقبال الباركود
        final scannedCode = await Navigator.of(context).push<String>(
          MaterialPageRoute(
            builder: (ctx) => const BarcodeScannerScreen(),
          ),
        );

        if (scannedCode != null && scannedCode.isNotEmpty) {
          setState(() {
            barcodeController.text = scannedCode;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم التقاط الباركود: $scannedCode'),
              backgroundColor: Colors.teal.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    ),
  ),
),

                    // --- اسم الصنف ---
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'اسم الصنف',
                        prefixIcon: const Icon(Icons.shopping_bag_outlined, color: Colors.teal),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'يرجى إدخال اسم الصنف';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // --- الكمية ---
                    TextFormField(
                      controller: _qtyController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'الكمية بالوحدة',
                        prefixIcon: const Icon(Icons.format_list_numbered_rounded, color: Colors.teal),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      validator: (value) {
                        if (value == null ||
                            double.tryParse(value) == null ||
                            double.parse(value) <= 0) {
                          return 'يرجى إدخال كمية صحيحة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // --- سعر الشراء ---
                    TextFormField(
                      controller: _buyPriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'سعر الشراء للوحدة',
                        prefixIcon: const Icon(Icons.money_off_rounded, color: Colors.blue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      validator: (value) {
                        if (value == null || double.tryParse(value) == null) {
                          return 'يرجى إدخال سعر شراء صحيح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // --- سعر البيع ---
                    TextFormField(
                      controller: _sellPriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'سعر البيع للوحدة',
                        prefixIcon: const Icon(Icons.attach_money_rounded, color: Colors.green),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      validator: (value) {
                        if (value == null || double.tryParse(value) == null) {
                          return 'يرجى إدخال سعر بيع صحيح';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- زر الحفظ الفخم ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade800,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    isEditing ? 'حفظ التعديلات' : 'إضافة الصنف',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}