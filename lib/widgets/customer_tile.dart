// ignore_for_file: strict_top_level_inference, prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_service.dart';

class CustomerTile extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final index;
  final onActionPressed;

  const CustomerTile({
    super.key, 
    required this.item, 
    required this.onTap,
    required this.onDelete,
    required this.index,
    required this.onActionPressed,
  });

  @override
  State<CustomerTile> createState() => _CustomerTileState();
}

class _CustomerTileState extends State<CustomerTile> {
  final DatabaseService _dbService = DatabaseService();

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bool isExported = widget.item['is_exported'] == 1;
    int listNum = widget.index + 1;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isExported ? Colors.green : Theme.of(context).colorScheme.primaryContainer,
        child: Text(
          listNum.toString(),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
        ),
      ),
      title: Text(
        widget.item['customer_name'] ?? 'Tanpa Nama',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(widget.item['customer_address'] ?? '-'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center, // Memaksa semua anak di tengah vertikal
        children: [
          IconButton(
            // VisualDensity.compact akan mengurangi padding berlebih pada IconButton
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit, size: 20),
            onPressed: widget.onActionPressed,
          ),
          deleteCustomerDataButton(context),
          const SizedBox(width: 4), // Memberi sedikit jarak
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: widget.onTap,
    );
  }

  IconButton deleteCustomerDataButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Hapus Data?"),
            content: const Text("Semua item pesanan pelanggan ini juga akan dihapus."),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
              TextButton(
                onPressed: () => Navigator.pop(context, true), 
                child: const Text("Hapus", style: TextStyle(color: Colors.red))
              ),
            ],
          ),
        );

        if (confirm == true) {
          await _dbService.deleteCustomerData(widget.item['id']);
          widget.onDelete(); // Panggil remote refresh-nya
        }
      },
    );
  }
}