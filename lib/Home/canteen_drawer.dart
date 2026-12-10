import 'package:flutter/material.dart';
import 'package:flutter_application_12/Home/sales_and_discount_screen.dart';
import 'package:flutter_application_12/providers/InventoryScreen.dart';
import 'package:flutter_application_12/screens/closing_archive_screen.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';
import '../screens/canteen_closing_screen.dart';
import '../widgets.dart/invoice_search_id.dart';

class CanteenDrawer extends StatelessWidget {
  const CanteenDrawer({super.key});

  // نافذة إدخال اسم الفاتورة قبل حفظها في الأرشيف
  void _showSaveWithTitleDialog(BuildContext parentContext, CanteenProvider canteenProvider) {
    final TextEditingController titleController = TextEditingController();

    showDialog(
      context: parentContext,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حفظ الفاتورة في الأرشيف', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        content: TextField(
          controller: titleController,
          style: const TextStyle(fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: 'اسم الفاتورة (مثلاً: وردية الصباح)',
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              String title = titleController.text;
              if (title.isEmpty) title = 'فاتورة كنتين';
              
              Navigator.of(ctx).pop();

              final invoiceItems = canteenProvider.items.map((item) => InvoiceItemDetail(
                name: item.name,
                quantity: item.quantity,
                sellPricePerUnit: item.sellPrice,
                profit: (item.sellPrice - item.buyPrice) * item.quantity,
              )).toList();

              double totalBuy = canteenProvider.items.fold(0.0, (sum, item) => sum + (item.buyPrice * item.quantity));
              double totalSell = canteenProvider.items.fold(0.0, (sum, item) => sum + (item.sellPrice * item.quantity));
              double totalProfit = totalSell - totalBuy;

              await canteenProvider.saveCurrentInvoiceToArchive(
                title: title,
                items: invoiceItems,
                totalBuy: totalBuy,
                totalSell: totalSell,
                totalProfit: totalProfit,
              );

              if (parentContext.mounted) {
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    content: Text('تم حفظ الفاتورة ($title) في الأرشيف بنجاح!', style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.green.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            child: const Text('حفظ في الأرشيف', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // نافذة تأكيد تفريغ الفاتورة الحالية محلياً
  void _confirmNewBill(BuildContext parentContext, CanteenProvider canteenProvider) {
    showDialog(
      context: parentContext,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('فاتورة جديدة', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.red)),
        content: const Text('هل أنت متأكد من بدء فاتورة جديدة؟ سيتم مسح الأصناف الحالية غير المحفوظة.', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              canteenProvider.clearLocalItems();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('تأكيد وتفريغ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);

    return Drawer(
      backgroundColor: const Color(0xFFF4F6F9),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // 🎨 رأس القائمة الملون البراق (خطوط عريضة وواضحة)
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade800, Colors.deepPurple.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.storefront_rounded, size: 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'إدارة الكنتين الذكية',
                  style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  'أبو سليم - نظام المبيعات والبار كود',
                  style: TextStyle(color: Colors.amber.shade200, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 🌟 1. كارت قسم البيع والخصم (خط عريض وبارز)
          _buildColorfulCard(
            context,
            title: 'قسم البيع والخصم',
            subtitle: 'الباركود، البيع، وخصم المخزن أوتوماتيك',
            icon: Icons.point_of_sale_rounded,
            gradientColors: [const Color(0xFF00B09B), const Color(0xFF96C93D)],
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SalesAndDiscountScreen()),
              );
            },
          ),

          // 📦 2. كارت إدارة المخزن والباركود (خط عريض وبارز)
          _buildColorfulCard(
            context,
            title: 'إدارة المخزن والباركود',
            subtitle: 'عرض وتعديل بضاعة المخزن الأساسية',
            icon: Icons.inventory_2_rounded,
            gradientColors: [const Color(0xFF2193b0), const Color(0xFF6dd5ed)],
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const InventoryScreen()),
              );
            },
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Divider(thickness: 1.5, color: Colors.black26),
          ),

          // ⚙️ العمليات الفرعية بخط عريض
          _buildMenuTile(
            context,
            title: 'تقفيل وإغلاق الكنتين',
            icon: Icons.calculate_rounded,
            color: Colors.deepOrange.shade700,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const CanteenClosingScreen()),
              );
            },
          ),

          _buildMenuTile(
            context,
            title: 'أرشيف تقفيلات الورديات',
            icon: Icons.folder_shared_rounded,
            color: Colors.indigo.shade700,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const ClosingArchiveScreen()),
              );
            },
          ),

          _buildMenuTile(
            context,
            title: 'استعلام عن فاتورة بـ ID',
            icon: Icons.manage_search_rounded,
            color: Colors.teal.shade800,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const InvoiceSearchScreen()),
              );
            },
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Divider(thickness: 1.5, color: Colors.black26),
          ),

          // 💾 الأرشيف والفاتورة الجديدة بخط عريض قوي
          _buildMenuTile(
            context,
            title: 'حفظ الفاتورة الحالية (باسم)',
            icon: Icons.bookmark_added_rounded,
            color: canteenData.items.isNotEmpty ? Colors.green.shade800 : Colors.grey.shade400,
            enabled: canteenData.items.isNotEmpty,
            onTap: () {
              Navigator.of(context).pop();
              _showSaveWithTitleDialog(context, canteenData);
            },
          ),

          _buildMenuTile(
            context,
            title: 'فاتورة جديدة (تفريغ)',
            icon: Icons.note_add_rounded,
            color: canteenData.items.isNotEmpty ? Colors.red.shade700 : Colors.grey.shade400,
            enabled: canteenData.items.isNotEmpty,
            onTap: () {
              Navigator.of(context).pop();
              Future.delayed(const Duration(milliseconds: 100), () {
                if (context.mounted) {
                  _confirmNewBill(context, canteenData);
                }
              });
            },
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // 🌈 دالة الكروت الملونة بخطوط عريضة واضحة
  Widget _buildColorfulCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.first.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white.withOpacity(0.95)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🎨 دالة عناصر القائمة العادية بخطوط سميكة وواضحة (تم إضافتها هنا لتفادي الخطأ)
  Widget _buildMenuTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: enabled ? color : Colors.grey.shade400, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: enabled ? Colors.black.withOpacity(0.85) : Colors.grey.shade400,
          ),
        ),
        enabled: enabled,
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 15, color: enabled ? Colors.black54 : Colors.grey.shade300),
        onTap: onTap,
      ),
    );
  }
}