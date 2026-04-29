import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';
import 'package:pinstruk/logic/struct_input.dart';
import 'package:pinstruk/widgets/customer_header_delegate.dart';
import 'package:pinstruk/widgets/item_card.dart';

class EditReceiptScreen extends StatefulWidget {
  final int customerId;

  const EditReceiptScreen({
    super.key,
    required this.customerId,
  });

  @override
  State<EditReceiptScreen> createState() => _EditReceiptScreenState();
}

class _EditReceiptScreenState extends State<EditReceiptScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<ItemInput> _itemInputs = [];
  CustomerInput _customerInput = CustomerInput(); 
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _dbService.getRecordById(widget.customerId);

    if (data != null) {
      final List<dynamic> dbItems = data['items'] ?? [];
      
      setState(() {
        // 2. Map data customer
        _customerInput = CustomerInput(
          initialName: data['customer_name'] ?? '',
          initialAddress: data['customer_address'] ?? '',
        );

        // 3. Map list items dari DB ke class ItemInput
        _itemInputs = dbItems.map((item) {
          return ItemInput(
            isPurchased: item['is_purchased'] ?? 0,
            initialName: item['item_name'],
            initialQty: item['quantity'].toString(),
            initialPrice: item['price'].toString(),
          );
        }).toList();

        isLoading = false;
      });
    } else {
      // Jika data tidak ditemukan
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data tidak ditemukan")),
        );
      }
    }
  }

  void _addNewItem() {
    setState(() => _itemInputs.add(ItemInput()));
  }

  void _handleRemoveItem(int index) {
    setState(() {
      _itemInputs[index].dispose(); // Bersihkan controller sebelum dihapus
      _itemInputs.removeAt(index);
    });
  }

  @override
  void dispose() {
    // Bersihkan semua controller agar tidak memory leak
    _customerInput.dispose();
    for (var input in _itemInputs) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    return PopScope(
      canPop: false, // Kita handle pop manual
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop((false, false));
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Edit Barang Struk")),
        floatingActionButton: FloatingActionButton(
          onPressed: _addNewItem,
          child: const Icon(Icons.add_shopping_cart),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header Customer (Nama & Alamat)
              SliverPersistentHeader(
                delegate: CustomerHeaderDelegate(_customerInput),
                pinned: true, // Opsional: agar header tetap terlihat saat scroll
              ),
                
              // Daftar Barang
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ItemCard(
                      key: ValueKey(_itemInputs[index]), // Tambahkan key agar list konsisten saat dihapus
                      item: _itemInputs[index],
                      index: index,
                      onDelete: () => _handleRemoveItem(index),
                    ),
                    childCount: _itemInputs.length,
                  ),
                ),
              ),
                
              // Tombol Konfirmasi
              if (_itemInputs.isNotEmpty) 
                SliverToBoxAdapter(
                  child: Row(
                    children: [
                      navigationButton(context, 'Kembali', 16, 8, true, false),
                      navigationButton(context, 'struk', 8, 16, true, true)
                    ],
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }

  Expanded navigationButton(
    BuildContext context,
    String buttonName,
    double left,
    double right,
    bool result,
    bool isReceipt
  ) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(left, 32, right, 0),
        child: ElevatedButton(
        onPressed: () async {
          await confirmChange(widget.customerId, _customerInput, _itemInputs);
          Navigator.of(context).pop((result,isReceipt));
        }, 
        child: Text(buttonName)
      ),
      )
    );
  }
}