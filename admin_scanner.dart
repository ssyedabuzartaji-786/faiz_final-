import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AdminScanner extends StatefulWidget {
  const AdminScanner({super.key});

  @override
  State<AdminScanner> createState() => _AdminScannerState();
}

class _AdminScannerState extends State<AdminScanner> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Customer QR')),
      body: MobileScanner(
        // एक बार में एक ही बार कोड रीड करे, बार-बार रिपीट न हो
        allowDuplicates: false, 
        onDetect: (barcode, args) {
          if (barcode.rawValue != null) {
            final String code = barcode.rawValue!;
            // कोड मिलते ही आईडी लेकर पिछली स्क्रीन (डैशबोर्ड) पर वापस चला जाएगा
            Navigator.pop(context, code); 
          }
        },
      ),
    );
  }
}
