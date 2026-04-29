import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:pinstruk/models/database_model.dart';
import 'package:pinstruk/widgets/item_list_tile.dart';

class BucketListScreen extends StatefulWidget {
  const BucketListScreen({
    super.key,
  });

  @override
  State<BucketListScreen> createState() => _BucketListScreenState();
}

class _BucketListScreenState extends State<BucketListScreen> {
  final DatabaseService _dbService = DatabaseService();
  void _refresh() => setState(() {});
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    final String nowDate = DateTime.now().toIso8601String().substring(0, 10);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("List Barang"),
        actions: [
          IconButton(
            onPressed: _refresh, 
            icon: const Icon(Icons.refresh)
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: _buildTileList(
                      nowDate: nowDate,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTileList ({
    required String nowDate,
  }) {
    return FutureBuilder<List<Items>>( 
      future: _dbService.getItemsByDate(nowDate),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
    
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
    
        final items = snapshot.data ?? [];
    
        if (items.isEmpty) {
          return const Center(child: Text("Data kosong"));
        }
    
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (context, index) => const Divider(height: 10),
          itemBuilder: (context, index) {
            final item = items[index]; // Sekarang 'item' adalah objek dari class Items
            return ItemListTile(
              item: item, 
              index: index, 
              onRefresh: _refresh
            );
          },
        );
      },
    );
  }
}