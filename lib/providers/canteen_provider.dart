import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🛒 نموذج الصنف داخل الفاتورة الحالية
class CanteenItem {
  final String id;
  final String name;
  final String barcode;
  final double quantity;
  final double buyPrice;
  final double sellPrice;

  CanteenItem({
    required this.id,
    required this.name,
    required this.barcode,
    required this.quantity,
    required this.buyPrice,
    required this.sellPrice,
  });

  double get totalBuy => quantity * buyPrice;
  double get TotalSales => quantity * sellPrice;
  double get profit => TotalSales - totalBuy;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'quantity': quantity,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
    };
  }

  factory CanteenItem.fromMap(Map<String, dynamic> map) {
    return CanteenItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      barcode: map['barcode'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      buyPrice: (map['buyPrice'] ?? 0.0).toDouble(),
      sellPrice: (map['sellPrice'] ?? 0.0).toDouble(),
    );
  }
}

class InvoiceItemDetail {
  final String name;
  final double quantity;
  final double sellPricePerUnit;
  final double profit;

  InvoiceItemDetail({
    required this.name,
    required this.quantity,
    required this.sellPricePerUnit,
    required this.profit,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'sellPricePerUnit': sellPricePerUnit,
      'profit': profit,
    };
  }

  factory InvoiceItemDetail.fromMap(Map<String, dynamic> map) {
    return InvoiceItemDetail(
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      sellPricePerUnit: (map['sellPricePerUnit'] ?? 0.0).toDouble(),
      profit: (map['profit'] ?? 0.0).toDouble(),
    );
  }
}

class SavedInvoice {
  final String id;
  final String title;
  final String date;
  final List<InvoiceItemDetail> items;
  final double totalBuy;
  final double totalSell;
  final double totalProfit;

  SavedInvoice({
    required this.id,
    required this.title,
    required this.date,
    required this.items,
    required this.totalBuy,
    required this.totalSell,
    required this.totalProfit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'items': items.map((x) => x.toMap()).toList(),
      'totalBuy': totalBuy,
      'totalSell': totalSell,
      'totalProfit': totalProfit,
    };
  }

  factory SavedInvoice.fromMap(Map<String, dynamic> map) {
    var rawItems = map['items'] as List<dynamic>? ?? [];
    List<InvoiceItemDetail> parsedItems = rawItems
        .map((x) => InvoiceItemDetail.fromMap(x as Map<String, dynamic>))
        .toList();

    return SavedInvoice(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      items: parsedItems,
      totalBuy: (map['totalBuy'] ?? 0.0).toDouble(),
      totalSell: (map['totalSell'] ?? 0.0).toDouble(),
      totalProfit: (map['totalProfit'] ?? 0.0).toDouble(),
    );
  }
}

class SavedClosing {
  final String id;
  final String title;
  final String date;
  final double totalExisting;
  final double totalRequired;
  final double difference;
  final double netProfit;

  SavedClosing({
    required this.id,
    required this.title,
    required this.date,
    required this.totalExisting,
    required this.totalRequired,
    required this.difference,
    required this.netProfit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'totalExisting': totalExisting,
      'totalRequired': totalRequired,
      'difference': difference,
      'netProfit': netProfit,
    };
  }

  factory SavedClosing.fromMap(Map<String, dynamic> map) {
    return SavedClosing(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      totalExisting: (map['totalExisting'] ?? 0.0).toDouble(),
      totalRequired: (map['totalRequired'] ?? 0.0).toDouble(),
      difference: (map['difference'] ?? 0.0).toDouble(),
      netProfit: (map['netProfit'] ?? 0.0).toDouble(),
    );
  }
}

// 📦 نموذج المخزن المستقل للباركود
class InventoryItem {
  final String id;
  final String name;
  final String barcode;
  final double price;
  int quantity;

  InventoryItem({
    required this.id,
    required this.name,
    required this.barcode,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'price': price,
      'quantity': quantity,
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      barcode: map['barcode'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: (map['quantity'] ?? 0).toInt(),
    );
  }
}

class CanteenProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // الأصناف المحلية (قيد العمل حالياً في الفاتورة)
  final List<CanteenItem> _items = [];
  List<CanteenItem> get items => _items;

  // الفواتير المؤرشفة
  List<SavedInvoice> _savedInvoices = [];
  List<SavedInvoice> get savedInvoices => _savedInvoices;

  // تقفيلات الكنتين المؤرشفة
  List<SavedClosing> _savedClosings = [];
  List<SavedClosing> get savedClosings => _savedClosings;

  // قائمة المخزن المستقل للباركود
  List<InventoryItem> _inventoryItems = [];
  List<InventoryItem> get inventoryItems => _inventoryItems;

  CanteenProvider() {
    _fetchSavedInvoices();
    _fetchSavedClosings();
    _fetchInventoryItems(); // 🌟 الاستماع الفوري لمخزن الباركود من الفايربيز عشان ميمسحش ابداً
  }

  // --- استماع مباشر لفواتير الأرشيف من الفايربيز ---
  void _fetchSavedInvoices() {
    _firestore.collection('saved_invoices').snapshots().listen((snapshot) {
      _savedInvoices = snapshot.docs
          .map((doc) => SavedInvoice.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  // --- استماع مباشر لتقفيلات الأرشيف من الفايربيز ---
  void _fetchSavedClosings() {
    _firestore.collection('saved_closings').snapshots().listen((snapshot) {
      _savedClosings = snapshot.docs
          .map((doc) => SavedClosing.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  // --- 🌟 استماع مباشر لأصناف المخزن والباركود من الفايربيز (لا تطير أبداً) ---
  void _fetchInventoryItems() {
    _firestore.collection('inventory_items').snapshots().listen((snapshot) {
      _inventoryItems = snapshot.docs
          .map((doc) => InventoryItem.fromMap(doc.data()))
          .toList();
      notifyListeners();
    });
  }

  // إجمالي الأرباح لكل الفواتير المؤرشفة
  double get totalAllProfit {
    double sum = 0;
    for (var inv in _savedInvoices) {
      sum += inv.totalProfit;
    }
    return sum;
  }

  // --- إدارة الأصناف محلياً بالفاتورة ---
  void addItemLocally(CanteenItem item) {
    _items.add(item);
    notifyListeners();
  }

  void updateItemLocally(CanteenItem updatedItem) {
    final index = _items.indexWhere((i) => i.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }

  void deleteItemLocally(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void clearLocalItems() {
    _items.clear();
    notifyListeners();
  }

  // --- حفظ الفاتورة الحالية في الأرشيف ومزامنتها مع المخزن أونلاين ---
  Future<void> saveCurrentInvoiceToArchive({
    required String title,
    required List<InvoiceItemDetail> items,
    required double totalBuy,
    required double totalSell,
    required double totalProfit,
  }) async {
    try {
      // 1. 🔄 التزامن والتسجيل التلقائي أو تحديث المخزن في Firebase وقت الأرشفة
      for (var currentItem in _items) {
        final existingIndex = _inventoryItems.indexWhere((inv) => 
          inv.barcode == currentItem.barcode || inv.name == currentItem.name
        );

        if (existingIndex != -1) {
          // لو الصنف موجود، نقدر نحدث رصيده أو نسيبه زي ما هو
        } else {
          // 🌟 لو صنف جديد في الفاتورة، هيتسجل أوتوماتيك في قاعدة بيانات المخزن السحابية
          final newInventoryId = DateTime.now().millisecondsSinceEpoch.toString() + currentItem.name;
          final newInventoryItem = InventoryItem(
            id: newInventoryId,
            name: currentItem.name,
            barcode: currentItem.barcode.isNotEmpty ? currentItem.barcode : 'BAR_${DateTime.now().millisecondsSinceEpoch}',
            price: currentItem.sellPrice,
            quantity: currentItem.quantity.toInt(),
          );
          
          await _firestore.collection('inventory_items').doc(newInventoryId).set(newInventoryItem.toMap());
        }
      }

      // 2. حفظ الفاتورة في الأرشيف (Firebase)
      final docRef = _firestore.collection('saved_invoices').doc();
      final invoiceId = docRef.id;
      final date = DateTime.now().toString().substring(0, 19);

      final newInvoice = SavedInvoice(
        id: invoiceId,
        title: title,
        date: date,
        items: items,
        totalBuy: totalBuy,
        totalSell: totalSell,
        totalProfit: totalProfit,
      );

      await docRef.set(newInvoice.toMap());

      // 3. تفريغ الفاتورة المحلية الحالية وتحديث الواجهة
      clearLocalItems();
      notifyListeners();
    } catch (e) {
      print('❌ خطأ أثناء الأرشفة والتزامن: $e');
    }
  }

  // --- حذف فاتورة من الأرشيف أونلاين ---
  Future<void> deleteSavedInvoice(String id) async {
    try {
      await _firestore.collection('saved_invoices').doc(id).delete();
    } catch (e) {
      print('❌ خطأ أثناء حذف الفاتورة من الأرشيف: $e');
    }
  }

  // --- حفظ تقفيلة الكنتين في الأرشيف المستقل ---
  Future<void> saveClosingToArchive({
    required String title,
    required double totalExisting,
    required double totalRequired,
    required double difference,
    required double netProfit,
  }) async {
    try {
      final docRef = _firestore.collection('saved_closings').doc();
      final closingId = docRef.id;
      final date = DateTime.now().toString().substring(0, 19);

      final closing = SavedClosing(
        id: closingId,
        title: title,
        date: date,
        totalExisting: totalExisting,
        totalRequired: totalRequired,
        difference: difference,
        netProfit: netProfit,
      );

      await docRef.set(closing.toMap());
      notifyListeners();
    } catch (e) {
      print('❌ خطأ أثناء حفظ التقفيلة في الأرشيف: $e');
    }
  }

  // --- حذف تقفيلة من الأرشيف أونلاين ---
  Future<void> deleteSavedClosing(String id) async {
    try {
      await _firestore.collection('saved_closings').doc(id).delete();
    } catch (e) {
      print('❌ خطأ أثناء حذف التقفيلة: $e');
    }
  }

  // ==========================================
  // --- دوال إدارة المخزن المستقل والباركود (سحابياً) ---
  // ==========================================

  // إضافة صنف جديد للمخزن المستقل وحفظه في Firebase عشان ميمسحش مع الـ Hot Reload
  Future<void> addInventoryItem({
    required String name,
    required String barcode,
    required double price,
    required int quantity,
  }) async {
    try {
      final itemId = DateTime.now().millisecondsSinceEpoch.toString();
      final newItem = InventoryItem(
        id: itemId,
        name: name,
        barcode: barcode,
        price: price,
        quantity: quantity,
      );

      // حفظ مباشر في كوليكشن inventory_items على الفايربيز
      await _firestore.collection('inventory_items').doc(itemId).set(newItem.toMap());
      notifyListeners();
    } catch (e) {
      print('❌ خطأ أثناء إضافة الصنف للمخزن: $e');
    }
  }

  // حذف صنف من المخزن المستقل والفايربيز
  Future<void> removeInventoryItem(String id) async {
    try {
      await _firestore.collection('inventory_items').doc(id).delete();
      notifyListeners();
    } catch (e) {
      print('❌ خطأ أثناء حذف صنف المخزن: $e');
    }
  }

  // البحث عن صنف بالباركود في المخزن المستقل
  InventoryItem? findItemByBarcode(String barcode) {
    try {
      return _inventoryItems.firstWhere((item) => item.barcode == barcode);
    } catch (e) {
      return null;
    }
  }
  // --- دالة الخصم الفعلي والمضمون من المخزن عند إتمام البيع ---
    Future<void> deductQuantitiesFromInventory(List<CanteenItem> soldItems) async {
  try {
    for (var soldItem in soldItems) {
      // البحث المباشر بالـ ID أو الباركود لضمان التطابق 100%
      final index = _inventoryItems.indexWhere((inv) => 
        inv.id == soldItem.id || inv.barcode.trim() == soldItem.barcode.trim()
      );
      
      if (index != -1) {
        int currentQty = _inventoryItems[index].quantity;
        int soldQty = soldItem.quantity.toInt();
        int newQty = currentQty - soldQty;
        if (newQty < 0) newQty = 0;

        // 1. التحديث المحلي الفوري (ع عشان الواجهة تتحدث لقطة)
        _inventoryItems[index].quantity = newQty;

        // 2. التحديث السحابي المباشر في Firebase باستخدام الـ ID الحقيقي للمخزن
        await _firestore.collection('inventory_items')
            .doc(_inventoryItems[index].id)
            .update({'quantity': newQty});
            
        print('✅ تم الخصم بنجاح للصنف: ${_inventoryItems[index].name} | القديم: $currentQty | الجديد: $newQty');
      } else {
        print('⚠️ تحذير: لم يتم العثور على الصنف (${soldItem.name}) في المخزن لخصمه!');
      }
    }
    
    // إبلاغ كل الشاشات (الإدارة والتقرير) بالتغيير فوريًا
    notifyListeners();
  } catch (e) {
    print('❌ خطأ في الخصم الفعلي: $e');
  }
}
}