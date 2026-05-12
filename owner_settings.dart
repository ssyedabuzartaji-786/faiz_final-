import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OwnerSettings extends StatefulWidget {
  const OwnerSettings({super.key});

  @override
  State<OwnerSettings> createState() => _OwnerSettingsState();
}

class _OwnerSettingsState extends State<OwnerSettings> {
  final _supabase = Supabase.instance.client;
  final _rupeeController = TextEditingController();
  final _pointController = TextEditingController();

  // डेटाबेस में लाइव नियम अपडेट करने का फंक्शन
  Future<void> _saveRules() async {
    final rupee = int.tryParse(_rupeeController.text) ?? 200;
    final point = int.tryParse(_pointController.text) ?? 10;

    try {
      await _supabase.from('app_settings').update({
        'rupee_rule': rupee,
        'point_rule': point,
      }).eq('id', 1);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Points System Rules Updated!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reward Configuration')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _rupeeController, 
              decoration: const InputDecoration(labelText: 'Amount Configuration (Rs)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _pointController, 
              decoration: const InputDecoration(labelText: 'Points to Award'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveRules, 
              child: const Text('Save System Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
