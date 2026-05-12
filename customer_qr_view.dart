import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CustomerQrView extends StatelessWidget {
  final String customerId;
  const CustomerQrView({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Scan Code')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Show this QR to Owner to Add Points',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // यह कस्टमर की यूनिक आईडी का QR कोड जनरेट करेगा
              QrImageView(
                data: customerId,
                version: QrVersions.auto,
                size: 280.0,
                gapless: false,
              ),
              const SizedBox(height: 20),
              Text('ID: $customerId', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
