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
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Orderan')),
      body: Column(
        children: [
          Container(
            height: 40,
          ),

          Expanded(
            child: _buildMainContent(cs),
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
                        exportToImage(context, _globalKey);
                        await _dbService.markAsExported(widget.id);
                        _refresh();
                      },
                    ),
                    ExportOption(
                      icon: Icons.share,
                      title: 'Kirim via WhatsApp / Lainnya',
                      onTap: () async {
                        shareImage(context, _globalKey);
                        await _dbService.markAsExported(widget.id);
                        _refresh();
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
    );
  }

  Widget _buildMainContent(ColorScheme cs) {
    return SingleChildScrollView(
      // Penting: RepaintBoundary harus membungkus SingleChildScrollView 
      // agar bisa menangkap seluruh area scrollable.
      child: SingleChildScrollView(
        child: RepaintBoundary(
          key: _globalKey,
          child: Container(
            padding: const EdgeInsets.all(16),
            color: cs.surface, // Pastikan ada background agar tidak transparan
            child: FutureBuilder<Map<String, dynamic>?>(
              future: _dbService.getRecordById(widget.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data == null) {
                  return const Text("Data Kosong");
                }

                final data = snapshot.data!;
                final List items = data['items'];
                
                // Gunakan Column, JANGAN ListView di dalam sini 
                // agar tingginya otomatis menyesuaikan jumlah item (unbounded height)
                return ItemCardNowdayCustomer(data: data, items: items);
              },
            ),
          ),
        ),
      ),
    );
  }
}