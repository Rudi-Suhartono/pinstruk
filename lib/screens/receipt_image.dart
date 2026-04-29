import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:pinstruk/widgets/export_options_sheet.dart';
import 'package:pinstruk/widgets/item_card_nowday_customer.dart';
import 'package:pinstruk/logic/export_to_image.dart';

class ReceiptImage extends StatefulWidget {
  final int id;
  const ReceiptImage({super.key, required this.id});

  @override
  State<ReceiptImage> createState() => _ReceiptImageState();
}

class _ReceiptImageState extends State<ReceiptImage> {
  final GlobalKey _globalKey = GlobalKey();
  final DatabaseService _dbService = DatabaseService();

  // 1. Simpan seluruh Map data, bukan cuma namanya saja
  Map<String, dynamic>? _recordData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Ambil seluruh record sekaligus (termasuk nama dan items)
    final data = await _dbService.getRecordById(widget.id);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        _recordData = data;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data tidak ditemukan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Jika data null setelah loading selesai
    if (_recordData == null) {
      return const Scaffold(body: Center(child: Text("Data Kosong")));
    }

    // Ambil nama dari _recordData agar aman (bisa kasih default value)
    final String currentCustomerName = _recordData!['customer_name'] ?? 'Pelanggan';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Orderan')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Expanded(
              child: SingleChildScrollView(
                child: RepaintBoundary(
                  key: _globalKey,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: cs.surface,
                    // Tampilkan data yang sudah ada di State, tidak perlu FutureBuilder lagi
                    child: ItemCardNowdayCustomer(
                      data: _recordData!, 
                      items: _recordData!['items'] ?? [],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  ExportOptionsSheet.show(
                    context,
                    title: 'Cadangkan gambar',
                    options: [
                      ExportOption(
                        icon: Icons.save_alt,
                        title: 'Simpan ke Internal',
                        onTap: () async {
                          await exportToImage(context, _globalKey);
                          await _dbService.markAsExported(widget.id);
                          _loadData(); // Refresh data dari DB
                        },
                      ),
                      ExportOption(
                        icon: Icons.share,
                        title: 'Kirim via WhatsApp',
                        onTap: () async {
                          await shareImage(context, _globalKey, currentCustomerName);
                          await _dbService.markAsExported(widget.id);
                          _loadData();
                        },
                      ),
                    ],
                  );
                },
                icon: const Icon(Icons.save_alt),
                label: const Text('Export ke PNG'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}