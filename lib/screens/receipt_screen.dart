import 'package:flutter/material.dart';
import 'package:pinstruk/logic/struct_input.dart';
import 'package:pinstruk/widgets/customer_header_delegate.dart';
import 'package:pinstruk/widgets/item_card.dart';

class ReceiptScreen extends StatefulWidget {
  final VoidCallback onRefresh;
  const ReceiptScreen ({
    super.key,
    required this.onRefresh
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final List<ItemInput> _itemInputs = [];
  final CustomerInput _customerInput = CustomerInput();
  int? _receivedId;
  bool isSaved = false; 

  void _addNewItem() {
    setState(() => _itemInputs.add(ItemInput()));
  }

  void _handleRemoveItem(int index) {
    setState(() {
      _itemInputs[index].dispose();
      _itemInputs.removeAt(index);
    });
  }

  Future<void> _storeValue() async {
    int data = await saveToDatabase(_customerInput, _itemInputs);

    if(mounted) {
      setState(() {
        _receivedId = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Kita handle pop manual
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Jika user tekan Back Sistem, anggap seperti tombol 'Kembali' (0, 0)
        Navigator.of(context).pop((0, 0));
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Input Barang Struk")),
        floatingActionButton: FloatingActionButton(
          onPressed: _addNewItem,
          child: const Icon(Icons.add_shopping_cart),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                delegate: CustomerHeaderDelegate(_customerInput)
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ItemCard(
                      item: _itemInputs[index],
                      index: index,
                      onDelete: () => _handleRemoveItem(index),
                    ),
                    childCount: _itemInputs.length,
                  ),
                ),
              ),
              if(_itemInputs.isNotEmpty) 
              SliverToBoxAdapter(
                child: Row(
                  children: [
                    receiptButton(context, 'Kembali', 0),
                    receiptButton(context, 'Struk', 1),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Expanded receiptButton(
    BuildContext context,
    String buttonName,
    int isOutput,
  ) {
    return Expanded(
      flex: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () async {
            await _storeValue();
            widget.onRefresh();
            Navigator.of(context).pop((isOutput,_receivedId ?? 0));
          }, 
          child: Text(buttonName)
        ),
      ),
    );
  }

  Future<dynamic> popupDialogue(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Persyaratan Tidak Terpenuhi!'),
          content: Text('Tolong isi terlebih dahulu datanya lalu simpan sebelum melanjut.'),
          actions: [
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }
    );
  }
}