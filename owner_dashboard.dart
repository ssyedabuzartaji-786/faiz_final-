import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final _supabase = Supabase.instance.client;
  
  // रूल्स और रिवॉर्ड बदलने के लिए कंट्रोलर्स
  final _rupeeController = TextEditingController(text: '200');
  final _pointController = TextEditingController(text: '10');
  final _t1PointsController = TextEditingController(text: '5000');
  final _t1GiftController = TextEditingController(text: 'Smartphone (Rs 15000)');
  final _t2PointsController = TextEditingController(text: '10000');
  final _t2GiftController = TextEditingController(text: 'Laptop (Rs 25000)');

  // बिल अमाउंट और कस्टमर ID डालने के लिए कंट्रोलर्स
  final _custIdController = TextEditingController();
  final _billAmountController = TextEditingController();

  // 1. डेटाबेस में सेटिंग्स अपडेट करने का फंक्शन
  Future<void> _updateRules() async {
    try {
      await _supabase.from('app_settings').upsert({
        'id': 1,
        'rupee_rule': int.parse(_rupeeController.text),
        'point_rule': int.parse(_pointController.text),
        'target1_points': int.parse(_t1PointsController.text),
        'target1_gift': _t1GiftController.text,
        'target2_points': int.parse(_t2PointsController.text),
        'target2_gift': _t2GiftController.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // 2. अमाउंट कैलकुलेट करके कस्टमर के खाते में पॉइंट जोड़ने का फंक्शन
  Future<void> _addPoints() async {
    final custId = _custIdController.text.trim();
    final amount = double.tryParse(_billAmountController.text) ?? 0;

    if (custId.isEmpty || amount <= 0) return;

    try {
      // लाइव नियम डाउनलोड करें
      final settings = await _supabase.from('app_settings').select().eq('id', 1).single();
      final rupeeRule = settings['rupee_rule'] as int;
      final pointRule = settings['point_rule'] as int;

      // पॉइंट्स की कैलकुलेशन (जैसे: ₹200 पर 10 पॉइंट)
      final calculatedPoints = ((amount / rupeeRule).floor()) * pointRule;

      if (calculatedPoints <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Amount too low to give points!')),
        );
        return;
      }

      // कस्टमर के पुराने पॉइंट्स निकालें
      final customer = await _supabase.from('customers').select('points').eq('id', custId).single();
      final currentPoints = customer['points'] as int? ?? 0;
      final newPoints = currentPoints + calculatedPoints;

      // नए पॉइंट्स अपडेट करें
      await _supabase.from('customers').update({'points': newPoints}).eq('id', custId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $calculatedPoints points! New Total: $newPoints')),
      );
      
      _billAmountController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding points: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Faiz Medical - Owner Admin')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('⚙️ Points & Reward Settings', style: TextStyle(fontSize: 18, fontWeight: bold)),
            const SizedBox(height: 10),
            TextField(controller: _rupeeController, decoration: const InputDecoration(labelText: 'रुपये नियम (Rs.)')),
            TextField(controller: _pointController, decoration: const InputDecoration(labelText: 'मिलने वाले पॉइंट्स')),
            TextField(controller: _t1PointsController, decoration: const InputDecoration(labelText: 'टारगेट 1 पॉइंट्स')),
            TextField(controller: _t1GiftController, decoration: const InputDecoration(labelText: 'टारगेट 1 गिफ्ट का नाम')),
            TextField(controller: _t2PointsController, decoration: const InputDecoration(labelText: 'टारगेट 2 पॉइंट्स')),
            TextField(controller: _t2GiftController, decoration: const InputDecoration(labelText: 'टारगेट 2 गिफ्ट का नाम')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _updateRules, child: const Text('Update Settings & Rules')),
            
            const Divider(height: 40),
            
            const Text('💰 Bill Entry / Add Points', style: TextStyle(fontSize: 18, fontWeight: bold)),
            const SizedBox(height: 10),
            TextField(controller: _custIdController, decoration: const InputDecoration(labelText: 'Customer Unique ID / Barcode')),
            TextField(controller: _billAmountController, decoration: const InputDecoration(labelText: 'Enter Bill Amount (Rs.)'), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addPoints, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text('Submit & Add Points')),
          ],
        ),
      ),
    );
  }
}
