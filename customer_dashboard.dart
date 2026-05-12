import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final _supabase = Supabase.instance.client;
  
  String _customerName = "User";
  String _customerId = "";
  int _currentPoints = 0;
  
  // लाइव रूल्स के लिए वैरियेबल्स
  int _t1Points = 5000;
  String _t1Gift = "Smartphone";
  int _t2Points = 10000;
  String _t2Gift = "Laptop";

  @override
  void initState() {
    super.initState();
    _loadCustomerData();
  }

  // सुपाबेस से कस्टमर के पॉइंट्स और ओनर की लाइव सेटिंग्स लोड करना
  Future<void> _loadCustomerData() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _customerId = user.id;
        _customerName = user.userMetadata?['full_name'] ?? "Customer";
      });

      try {
        // 1. कस्टमर के लाइव पॉइंट्स फेच करना
        final custData = await _supabase.from('customers').select('points').eq('id', user.id).single();
        // 2. ओनर के लाइव सेटिंग्स और रूल्स फेच करना
        final settingsData = await _supabase.from('app_settings').select().eq('id', 1).single();

        setState(() {
          _currentPoints = custData['points'] as int? ?? 0;
          _t1Points = settingsData['target1_points'] as int? ?? 5000;
          _t1Gift = settingsData['target1_gift'] as String? ?? "Smartphone";
          _t2Points = settingsData['target2_points'] as int? ?? 10000;
          _t2Gift = settingsData['target2_gift'] as String? ?? "Laptop";
        });
      } catch (e) {
        // अगर डेटाबेस खाली हो तो डिफ़ॉल्ट वैल्यूज सेट रहेंगी
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏥 Faiz Medical Store')),
      body: RefreshIndicator(
        onRefresh: _loadCustomerData, // ऊपर से नीचे खींचने पर पॉइंट्स अपडेट होंगे
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text('Welcome, $_customerName', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              
              // ग्राहक की यूनिक आईडी (यही आईडी ओनर अपने ऐप में डालेगा)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Your Unique Barcode ID:', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 5),
                      SelectableText(_customerId, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue)),
                      const SizedBox(height: 5),
                      const Text('(Show this ID at the counter to add points)', style: TextStyle(fontSize: 11, style: FontStyle.italic)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              const Text('Your Total Balance Points:', style: TextStyle(fontSize: 16)),
              Text('$_currentPoints', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.bold, color: Colors.green)),
              
              const Divider(height: 50),
              const Text('🎁 Available Rewards & Targets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              
              // टारगेट 1 (स्मार्टफोन) का लाइव स्टेटस
              _buildRewardCard(_t1Gift, _t1Points, _currentPoints),
              const SizedBox(height: 15),
              
              // टारगेट 2 (लैपटॉप) का लाइव स्टेटस
              _buildRewardCard(_t2Gift, _t2Points, _currentPoints),
            ],
          ),
        ),
      ),
    );
  }

  // रिवॉर्ड कार्ड का डिज़ाइन विजेट
  Widget _buildRewardCard(String title, int target, int current) {
    double progress = current / target;
    if (progress > 1.0) progress = 1.0;
    
    return Card(
      color: current >= target ? Colors.green.shade50 : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('$current / $target pts', style: TextStyle(color: current >= target ? Colors.green : Colors.black54)),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: progress, color: Colors.green, backgroundColor: Colors.grey.shade200),
            const SizedBox(height: 5),
            current >= target 
              ? const Text('🎉 Target Achieved! Claim from Store.', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold))
              : Text('${target - current} points left', style: const TextStyle(color: Colors.orange, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
