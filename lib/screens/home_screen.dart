import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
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
                    // 1. Berikan tipe data nullable record (int, int)?
                    final (int, int)? resultData = await Navigator.push<(int, int)>(
                      context, 
                      MaterialPageRoute(builder: (context) => ReceiptScreen(onRefresh: _refresh))
                    );

                    // 2. Cek apakah resultData tidak null (User tidak menekan tombol Back sistem)
                    if (resultData != null) {
                      final (result, receivedId) = resultData;

                      // Jika user menekan tombol 'Struk' (isOutput = 1)
                      if (result != 0) {
                        if (!context.mounted) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ReceiptImage(id: receivedId))
                        );
                        _refresh();
                      }
                    }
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
                    final (bool, bool)? resultData = await Navigator.push<(bool,bool)>(
                        context, 
                        MaterialPageRoute(builder: (context) => EditReceiptScreen(customerId: item['id'])),
                    );

                    if (resultData == null) return;
                    final (result, isReceipt) = resultData;

                    if (!result) return;
                    print(isReceipt);
                    if (isReceipt) {
                      print('object1');
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ReceiptImage(id: item['id']))
                      );
                    }

                    _refresh();
                  },
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReceiptImage(id: item['id'])),
                    );
                    _refresh(); // Refresh jika ada perubahan di halaman detail
                  },
                  onDelete: _refresh,
                );
              },
            );
          },
        ),
      ),
    );
  }
}