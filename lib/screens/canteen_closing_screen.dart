import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';
import 'canteen_summary_card.dart';

// كلاس لحفظ بيانات الحقل مع النصوص لضمان عدم ضياعها
class CustomFieldItemData {
  String name;
  String value;
  CustomFieldItemData({this.name = '', this.value = ''});
}

class CanteenClosingScreen extends StatefulWidget {
  const CanteenClosingScreen({super.key});

  @override
  State<CanteenClosingScreen> createState() => _CanteenClosingScreenState();
}

class _CanteenClosingScreenState extends State<CanteenClosingScreen> with AutomaticKeepAliveClientMixin {
  // بنخزن البيانات كـ Data محلياً عشان الـ State ما تضيعش عند الخروج والرجوع
  static final List<CustomFieldItemData> _savedExistingData = [CustomFieldItemData()];
  static final List<CustomFieldItemData> _savedRequiredData = [CustomFieldItemData()];

  late List<TextEditingController> _existingNameControllers;
  late List<TextEditingController> _existingValueControllers;
  late List<TextEditingController> _requiredNameControllers;
  late List<TextEditingController> _requiredValueControllers;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _existingNameControllers = _savedExistingData.map((d) => TextEditingController(text: d.name)).toList();
    _existingValueControllers = _savedExistingData.map((d) => TextEditingController(text: d.value)).toList();

    _requiredNameControllers = _savedRequiredData.map((d) => TextEditingController(text: d.name)).toList();
    _requiredValueControllers = _savedRequiredData.map((d) => TextEditingController(text: d.value)).toList();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    for (var c in _existingNameControllers) c.dispose();
    for (var c in _existingValueControllers) c.dispose();
    for (var c in _requiredNameControllers) c.dispose();
    for (var c in _requiredValueControllers) c.dispose();
  }

  // تحديث البيانات المخزنة مؤقتاً عند التعديل
  void _updateSavedData() {
    _savedExistingData.clear();
    for (int i = 0; i < _existingNameControllers.length; i++) {
      _savedExistingData.add(CustomFieldItemData(
        name: _existingNameControllers[i].text,
        value: _existingValueControllers[i].text,
      ));
    }

    _savedRequiredData.clear();
    for (int i = 0; i < _requiredNameControllers.length; i++) {
      _savedRequiredData.add(CustomFieldItemData(
        name: _requiredNameControllers[i].text,
        value: _requiredValueControllers[i].text,
      ));
    }
  }

  double _toDouble(String value) {
    if (value.isEmpty) return 0.0;
    return double.tryParse(value) ?? 0.0;
  }

  // تفريغ الحقول يدوياً برغبة المستخدم
  void _clearAllFields() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('تفريغ صفحة التقفيل', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
        content: const Text('هل أنت متأكد من مسح جميع الحقول وبدء تقفيلة جديدة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            onPressed: () {
              setState(() {
                _disposeControllers();
                _savedExistingData.clear();
                _savedRequiredData.clear();
                _savedExistingData.add(CustomFieldItemData());
                _savedRequiredData.add(CustomFieldItemData());
                _initControllers();
              });
              Navigator.of(ctx).pop();
            },
            child: const Text('تفريغ'),
          ),
        ],
      ),
    );
  }

  // دالة حفظ التقفيلة في أرشيف التقفيلات المستقل
  void _showSaveClosingDialog(BuildContext context, CanteenProvider canteenData, double totalExisting, double totalRequired, double difference, double netProfit) {
    final TextEditingController titleController = TextEditingController(text: 'تقفيلة وردية - ${DateTime.now().toString().substring(0, 10)}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.archive_rounded, color: Colors.teal),
            SizedBox(width: 10),
            Text('حفظ التقفيلة في الأرشيف', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'اسم التقفيلة (مثلاً: وردية الصباح)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              String title = titleController.text;
              if (title.isEmpty) title = 'تقفيلة كنتين';

              Navigator.of(ctx).pop();

              await canteenData.saveClosingToArchive(
                title: title,
                totalExisting: totalExisting,
                totalRequired: totalRequired,
                difference: difference,
                netProfit: netProfit,
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🔒 تم حفظ تقفيلة ($title) في أرشيف التقفيلات بنجاح!'),
                    backgroundColor: Colors.teal.shade800,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('حفظ التقفيلة'),
          ),
        ],
      ),
    );
  }

  void _showInvoiceOptionsDialog(int index, bool isExisting, CanteenProvider canteenData) {
    final valueController = isExisting ? _existingValueControllers[index] : _requiredValueControllers[index];
    final nameController = isExisting ? _existingNameControllers[index] : _requiredNameControllers[index];

    String enteredId = valueController.text.trim();
    if (enteredId.isEmpty) return;

    SavedInvoice? foundInvoice;
    try {
      foundInvoice = canteenData.savedInvoices.firstWhere((inv) => inv.id == enteredId);
    } catch (e) {
      foundInvoice = null;
    }

    if (foundInvoice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('لم يتم العثور على فاتورة بهذا الـ ID في الأرشيف!'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('الفاتورة: ${foundInvoice!.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اختر القيمة المراد إدراجها في الحقل:'),
            const SizedBox(height: 15),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: Colors.teal.shade50,
              leading: const Icon(Icons.shopping_cart, color: Colors.teal),
              title: const Text('إجمالي الشراء', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${foundInvoice.totalBuy} جنيه'),
              onTap: () {
                setState(() {
                  valueController.text = foundInvoice!.totalBuy.toString();
                  if (nameController.text.isEmpty) {
                    nameController.text = 'شراء: ${foundInvoice.title}';
                  }
                  _updateSavedData();
                });
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: Colors.blue.shade50,
              leading: const Icon(Icons.sell, color: Colors.blue),
              title: const Text('إجمالي البيع', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${foundInvoice.totalSell} جنيه'),
              onTap: () {
                setState(() {
                  valueController.text = foundInvoice!.totalSell.toString();
                  if (nameController.text.isEmpty) {
                    nameController.text = 'بيع: ${foundInvoice.title}';
                  }
                  _updateSavedData();
                });
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              tileColor: Colors.green.shade50,
              leading: const Icon(Icons.trending_up, color: Colors.green),
              title: const Text('إجمالي الربح', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${foundInvoice.totalProfit} جنيه'),
              onTap: () {
                setState(() {
                  valueController.text = foundInvoice!.totalProfit.toString();
                  if (nameController.text.isEmpty) {
                    nameController.text = 'ربح: ${foundInvoice.title}';
                  }
                  _updateSavedData();
                });
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteRow(int index, bool isExisting) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        content: const Text('هل أنت متأكد من حذف هذا البند نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('تراجع', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              setState(() {
                _disposeControllers();
                if (isExisting && _savedExistingData.length > 1) {
                  _savedExistingData.removeAt(index);
                } else if (!isExisting && _savedRequiredData.length > 1) {
                  _savedRequiredData.removeAt(index);
                }
                _initControllers();
              });
              Navigator.of(ctx).pop();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final canteenData = Provider.of<CanteenProvider>(context);

    double currentItemsProfit = 0.0;

    double totalExisting = 0.0;
    for (var c in _existingValueControllers) {
      totalExisting += _toDouble(c.text);
    }

    double totalRequired = 0.0;
    for (var c in _requiredValueControllers) {
      totalRequired += _toDouble(c.text);
    }

    double difference = totalExisting - totalRequired;
// 1. حساب الخصومات (هالك، نثريات، إلخ)
    double totalDeductions = 0.0;
    
    // 2. حساب الأرباح المكتوبة يدوياً في بنود الموجودات أو المطلوب (مثل بند يحتوي على كلمة "ربح")
    double manualAddedProfit = 0.0;

    // فحص بنود الموجودات
    for (int i = 0; i < _existingNameControllers.length; i++) {
      String name = _existingNameControllers[i].text.trim().toLowerCase();
      double val = _toDouble(_existingValueControllers[i].text);

      if (name.contains('هالك') || name.contains('نثريات') || name.contains('جديدة')) {
        totalDeductions += val;
      }
      if (name.contains('ربح')) {
        manualAddedProfit += val; // أي بند فيه كلمة ربح يتضاف تلقائياً للربح!
      }
    }

    // فحص بنود المطلوب (لو حبيت تضيف بند ربح هناك كمان)
    for (int i = 0; i < _requiredNameControllers.length; i++) {
      String name = _requiredNameControllers[i].text.trim().toLowerCase();
      double val = _toDouble(_requiredValueControllers[i].text);

      if (name.contains('ربح')) {
        manualAddedProfit += val;
      }
    }

    // صافي الربح النهائي = الأرباح الأساسية (لو فيه) + أي بند مضاف يحمل كلمة "ربح" - الخصومات
    double netProfitAfterDeductions = currentItemsProfit + manualAddedProfit - totalDeductions;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text('تقفيل وإغلاق الكنتين', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.teal.shade800,
        elevation: 2,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services_rounded),
            tooltip: 'تفريغ الحقول',
            onPressed: _clearAllFields,
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_added_rounded),
            tooltip: 'حفظ التقفيلة',
            onPressed: () => _showSaveClosingDialog(context, canteenData, totalExisting, totalRequired, difference, netProfitAfterDeductions),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('أولاً: اجمالي الموجودات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _disposeControllers();
                      _savedExistingData.add(CustomFieldItemData());
                      _initControllers();
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('إضافة حقل'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._existingNameControllers.asMap().entries.map((entry) => _buildCustomRow(entry.key, true, canteenData)),

            const SizedBox(height: 20),
            const Divider(thickness: 1.5),
            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ثانياً: اجمالي المطلوب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _disposeControllers();
                      _savedRequiredData.add(CustomFieldItemData());
                      _initControllers();
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('إضافة حقل'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._requiredNameControllers.asMap().entries.map((entry) => _buildCustomRow(entry.key, false, canteenData)),

            const SizedBox(height: 25),
            const Divider(thickness: 1.5),
            const SizedBox(height: 15),

            CanteenSummaryCard(
              totalExisting: totalExisting,
              totalRequired: totalRequired,
              difference: difference,
              totalProfitInvoices: currentItemsProfit,
              totalDeductions: totalDeductions,
              netProfitAfterDeductions: netProfitAfterDeductions,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomRow(int index, bool isExisting, CanteenProvider canteenData) {
    final nameController = isExisting ? _existingNameControllers[index] : _requiredNameControllers[index];
    final valueController = isExisting ? _existingValueControllers[index] : _requiredValueControllers[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: nameController,
              onChanged: (val) {
                _updateSavedData();
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'اسم البند ${index + 1}',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: valueController,
              keyboardType: TextInputType.text,
              onChanged: (val) {
                _updateSavedData();
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'القيمة أو الـ ID',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search_rounded, color: Colors.teal, size: 20),
                  onPressed: () => _showInvoiceOptionsDialog(index, isExisting, canteenData),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: Colors.red),
            onPressed: () => _confirmDeleteRow(index, isExisting),
          ),
        ],
      ),
    );
  }
}