import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';

class CustomerHistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;    // Remote untuk navigasi
  final VoidCallback onDelete; // Remote untuk refresh UI

  const CustomerHistoryCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Text("${item['id']}"),
        title: Text(item['customer_name'] ?? '-'),
        subtitle: Text(item['customer_address'] ?? '-'),
        onTap: onTap,
        trailing: DeleteCustomerDataButton(context),
      ),
    );
  }

  IconButton DeleteCustomerDataButton(BuildContext context) {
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
          await DatabaseHelper.instance.deleteCustomerData(item['id']);
          onDelete(); // Panggil remote refresh-nya
        }
      },
    );
  }
}