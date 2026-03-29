import 'package:flutter/material.dart';
import 'package:pinstruk/logic/struct_input.dart';
import 'package:pinstruk/models/database_model.dart';

class ItemListTile extends StatefulWidget {
  final Items item;
  final int index;
  final VoidCallback onRefresh;

  const ItemListTile ({
    super.key,
    required this.item,
    required this.index,
    required this.onRefresh
  });

  @override
  State<ItemListTile> createState() => _ItemListTileState();
}

class _ItemListTileState extends State<ItemListTile> {
  @override
  Widget build(BuildContext context) {
    int purchased = widget.item.is_purchased;
    String itemName = widget.item.item_name;
    String qty = widget.item.quantity;
    String customerName = widget.item.customerName ?? "tanpa nama";
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: (purchased == 1) ? Colors.green : const Color.fromARGB(255, 234, 170, 51),
        child: Text(
          (widget.index + 1).toString(),
        ),
      ),
      // 2. Akses data menggunakan titik (.), bukan kurung siku ['name']
      title: Text(
        (purchased == 1) 
        ? "$customerName, $itemName, $qty. Sudah dibeli" 
        : "$customerName, $itemName, $qty",
        style: TextStyle(
          fontWeight: (purchased == 1) ? FontWeight.bold : FontWeight.normal,
          fontSize: 16
        ),
      ),
      trailing: Icon(
        Icons.shopping_bag,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      onTap: () async {
        itemIsPurchased(widget.item);
        widget.onRefresh();
      },
    );
  }
}