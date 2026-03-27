import 'package:flutter/material.dart';
import 'package:pinstruk/logic/struct_input.dart';
import 'package:pinstruk/widgets/customer_header_delegate.dart';
import 'package:pinstruk/widgets/item_card.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen ({
    super.key,
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final List<ItemInput> _itemInputs = [];
  final CustomerInput _customerInput = CustomerInput();

  void _addNewItem() {
    setState(() => _itemInputs.add(ItemInput()));
  }

  void _handleRemoveItem(int index) {
    setState(() {
      _itemInputs[index].dispose();
      _itemInputs.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Input Barang Struk")),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewItem,
        child: const Icon(Icons.add_shopping_cart),
      ),
      body: CustomScrollView(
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  saveToDatabase(_customerInput, _itemInputs);
                  Navigator.pop(context);
                },
                child: Text('Save to Databse')
              ),
            ),
          ),
        ],
      ),
    );
  }
}