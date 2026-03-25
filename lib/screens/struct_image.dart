import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';
import 'package:pinstruk/widgets/item_card_nowday_customer.dart';
import 'package:pinstruk/logic/export_to_image.dart';

class StructImage extends StatefulWidget {
  final int id;
  const StructImage({super.key, required this.id});

  @override
  State<StructImage> createState() => _StructImageState();
}

class _StructImageState extends State<StructImage> {
  final GlobalKey _globalKey = GlobalKey();

  Widget _centerMessage(String message) => Center(child: Text(message));

  Widget _buildContent(
      BuildContext context, AsyncSnapshot<Map<String, dynamic>?> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return _centerMessage("Error: ${snapshot.error}");
    }

    final data = snapshot.data;
    if (data == null) return _centerMessage("Data tidak ditemukan");

    final List items = data['items'];
    return ItemCardNowdayCustomer(data: data, items: items);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Orderan')),
      body: Column(
        children: [
          // Expanded supaya ukuran bisa dipastikan untuk RepaintBoundary
          Expanded(
            child: RepaintBoundary(
              key: _globalKey,
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cs.surfaceContainer),
                child: FutureBuilder<Map<String, dynamic>?>(
                  future: DatabaseHelper.instance.getRecordById(widget.id),
                  builder: _buildContent,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Tombol Export
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () => exportToImage(context, _globalKey),
              icon: const Icon(Icons.save_alt),
              label: const Text('Export ke PNG (Cek folder Documents)'),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}