import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:pinstruk/models/database_model.dart';
import 'package:pinstruk/screens/edit_receipt_screen.dart';
import 'package:pinstruk/screens/receipt_image.dart';
import 'package:pinstruk/screens/receipt_screen.dart';
import 'package:pinstruk/widgets/customer_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final String nowDate = DateTime.now().toIso8601String().substring(0, 10);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (context) => ReceiptScreen()));
                    _refresh(); // Refresh list setelah buat struk baru
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Buat struk'),
                ),
              ),
              const SizedBox(height: 16),
              _buildTodayList(cs, nowDate),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayList(ColorScheme cs, String nowDate) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _dbService.getCustomersByDate(nowDate),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Belum ada data hari ini"));
            }

            final customers = snapshot.data!;
            return ListView.separated(
              itemCount: customers.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = customers[index];
                return CustomerTile(
                  item: item,
                  index: index,
                  onActionPressed: () async {
                    final result = await Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => EditReceiptScreen(customerId: item['id'])),
                    );

                    if (result == true) {
                      _refresh();
                    }
                  },
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReceiptImage(id: item['id'])),
                    );
                    _refresh(); // Refresh jika ada perubahan di halaman detail
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}