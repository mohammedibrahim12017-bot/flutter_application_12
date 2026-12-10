import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerScreen extends StatelessWidget {
  const BarcodeScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MobileScannerController cameraController = MobileScannerController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('مسح باركود المنتج', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          // زر الفلاش (تم التحديث ليتوافق مع الإصدارات الحديثة للمكتبة)
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: cameraController,
            builder: (context, state, child) {
              final torchState = state.torchState;
              return IconButton(
                icon: Icon(
                  torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                  color: torchState == TorchState.on ? Colors.yellow : Colors.grey,
                ),
                onPressed: () => cameraController.toggleTorch(),
              );
            },
          ),
          // زر تبديل الكاميرا (أمامية / خلفية)
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: cameraController,
            builder: (context, state, child) {
              final cameraFacing = state.cameraDirection;
              return IconButton(
                icon: Icon(
                  cameraFacing == CameraFacing.front ? Icons.camera_front : Icons.camera_rear,
                ),
                onPressed: () => cameraController.switchCamera(),
              );
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              final String code = barcode.rawValue!;
              // إيقاف الكاميرا والرجوع بالكود الممسوح للصفحة السابقة
              cameraController.stop();
              Navigator.of(context).pop(code);
              break; 
            }
          }
        },
      ),
    );
  }
}