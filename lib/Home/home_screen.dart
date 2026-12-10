import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_application_12/providers/InventoryScreen.dart';
import 'package:flutter_application_12/screens/barcode_scanner_screen.dart';
import 'package:flutter_application_12/screens/sold_items_report_screen.dart';
import 'package:provider/provider.dart';
import '../providers/canteen_provider.dart';
import '../screens/add_item_screen.dart';
import 'canteen_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // متغيرات لتحديد موقع الزر الحر على الشاشة
  double _buttonX = 20;
  double _buttonY = 50;

  @override
  void initState() {
    super.initState();
    setupFirebaseMessaging();
  }

  Future<void> setupFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token = await messaging.getToken();
      if (token != null) {
        await FirebaseFirestore.instance
            .collection('user_tokens')
            .doc(token)
            .set({
          'token': token,
          'createdAt': FieldValue.serverTimestamp(),
          'platform': Theme.of(context).platform.toString(),
        });
      }
    }
  }

  void _showSaveWithTitleDialog(BuildContext context, CanteenProvider canteenProvider) {
    final TextEditingController titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.bookmark_added_rounded, color: Colors.teal),
            SizedBox(width: 10),
            Text('حفظ الفاتورة في الأرشيف', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'اسم الفاتورة (مثلاً: وردية الصباح / كنتين 1)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
            fillColor: Colors.grey.shade50,
            prefixIcon: const Icon(Icons.edit_note, color: Colors.teal),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            onPressed: () async {
              String title = titleController.text;
              if (title.isEmpty) title = 'فاتورة كنتين';
              
              Navigator.of(ctx).pop();

              final invoiceItems = canteenProvider.items.map((item) => InvoiceItemDetail(
                name: item.name,
                quantity: item.quantity,
                sellPricePerUnit: item.sellPrice,
                profit: item.profit,
              )).toList();

              double totalBuy = canteenProvider.items.fold(0.0, (sum, item) => sum + item.totalBuy);
              double totalSell = canteenProvider.items.fold(0.0, (sum, item) => sum + item.TotalSales);
              double totalProfit = canteenProvider.items.fold(0.0, (sum, item) => sum + item.profit);

              await canteenProvider.saveCurrentInvoiceToArchive(
                title: title,
                items: invoiceItems,
                totalBuy: totalBuy,
                totalSell: totalSell,
                totalProfit: totalProfit,
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('📦 تم حفظ الفاتورة ($title) في الأرشيف بنجاح!'),
                    backgroundColor: Colors.teal.shade800,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  @override
  Widget build(BuildContext context) {
    final canteenData = Provider.of<CanteenProvider>(context);

    double totalAllBuy = canteenData.items.fold(0.0, (sum, item) => sum + item.totalBuy);
    double totalAllSell = canteenData.items.fold(0.0, (sum, item) => sum + item.TotalSales);
    double totalAllProfit = canteenData.items.fold(0.0, (sum, item) => sum + item.profit);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),

  //777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777
      appBar: AppBar(
        title: const Text(
          'تسجيل فاتورة جديدة',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.w900,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal.shade800,
        elevation: 4,
        shadowColor: Colors.teal.withOpacity(0.3),
        foregroundColor: Colors.white,
 
        actions: [          
          Builder(
            builder: (BuildContext innerContext) => IconButton(
              icon: const Icon(Icons.menu_rounded, size: 28),
              onPressed: () => Scaffold.of(innerContext).openEndDrawer(),
            ),
          ),

    
        ],
      ),

 //777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777       
      endDrawer: const CanteenDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              if (canteenData.items.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal.shade50, Colors.teal.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.teal.shade300, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt_long_rounded, color: Colors.teal, size: 24),
                          SizedBox(width: 10),
                          Text(
                            'الفاتورة الحالية جاهزة للأرشفة',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 14),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        onPressed: () => _showSaveWithTitleDialog(context, canteenData),
                        icon: const Icon(Icons.bookmark_added_rounded, size: 16),
                        label: const Text('حفظ باسم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ],
                  ),
                ),

              // كروت الملخص
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    _buildGradientCard('إجمالي الشراء', totalAllBuy, [Colors.blue.shade700, Colors.blue.shade900], Icons.shopping_cart_outlined),
                    const SizedBox(width: 10),
                    _buildGradientCard('إجمالي البيع', totalAllSell, [Colors.deepPurple.shade600, Colors.indigo.shade800], Icons.sell_outlined),
                    const SizedBox(width: 10),
                    _buildGradientCard('إجمالي الربح', totalAllProfit, [Colors.teal.shade600, Colors.green.shade800], Icons.trending_up_rounded),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // --- جدول الأصناف العصري (مع عرض رقم الباركود) ---
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(Colors.teal.shade50),
                          dataRowMinHeight: 52,
                          dataRowMaxHeight: 65,
                          columnSpacing: 24,
                          columns: const [
                            DataColumn(label: Text('م', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('اسم الصنف والباركود', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('الكمية × سعر البيع', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('إجمالي الشراء', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('إجمالي البيع', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('الربح', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                            DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.teal))),
                          ],
                          rows: canteenData.items.asMap().entries.map((entry) {
                            int index = entry.key;
                            var item = entry.value;
                            return DataRow(
                              color: WidgetStateProperty.resolveWith<Color?>((states) {
                                if (index.isEven) return Colors.grey.shade50;
                                return Colors.white;
                              }),
                              cells: [
                                DataCell(Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                
                                // 🌟 عرض اسم الصنف وتحته رقم الباركود بوضوح
                                DataCell(
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                      Text('باركود: ${item.barcode}', style: const TextStyle(fontSize: 11, color: Colors.teal)),
                                    ],
                                  ),
                                ),

                                DataCell(Text('${item.quantity} × ${item.sellPrice}', style: const TextStyle(fontWeight: FontWeight.w500))),
                                DataCell(Text(item.totalBuy.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w500))),
                                DataCell(Text(item.TotalSales.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w500))),
                                DataCell(
                                  Text(
                                    item.profit.toStringAsFixed(2),
                                    style: TextStyle(
                                      color: item.profit >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_rounded, color: Colors.blue, size: 20),
                                        tooltip: 'تعديل',
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (ctx) => AddItemScreen(item: item),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_rounded, color: Colors.red, size: 20),
                                        tooltip: 'حذف',
                                        onPressed: () {
                                          canteenData.deleteItemLocally(item.id);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // زر الإضافة العائم الحر
          Positioned(
            right: _buttonX,
            bottom: _buttonY,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _buttonX -= details.delta.dx;
                  _buttonY -= details.delta.dy;
                });
              },
              child: FloatingActionButton.extended(
                elevation: 6,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (ctx) => const AddItemScreen()),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 26),
                label: const Text('إضافة صنف جديد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5)),
                backgroundColor: Colors.teal.shade800,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientCard(String title, double amount, List<Color> gradientColors, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: Colors.white70),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amount.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}