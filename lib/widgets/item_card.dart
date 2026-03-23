import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinstruk/logic/struct_input.dart';

class ItemCard extends StatelessWidget {
  final ItemInput item;
  final int index;
  final VoidCallback onDelete;

  const ItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildHeader(),
            const Divider(),
            _buildInputRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: item.nameController,
            decoration: InputDecoration(
              labelText: "Item Name ${index + 1}",
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget _buildInputRow() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: TextFormField(
            controller: item.qtyController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Qty"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: item.priceController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: "Price",
              prefixText: "Rp ",
            ),
          ),
        ),
      ],
    );
  }
}
