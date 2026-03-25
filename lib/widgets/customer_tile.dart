import 'package:flutter/material.dart';

class CustomerTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final onActionPressed;

  const CustomerTile({
    super.key, 
    required this.item, 
    required this.onTap,
    required this.onActionPressed
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text("${item['id']}")),
      title: Text(item['customer_name'] ?? 'Tanpa Nama'),
      subtitle: Text(item['customer_address'] ?? '-'),
      trailing: Wrap(
        spacing: 12,
        children: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.blue), // Contoh tombol ke page khusus
            onPressed: onActionPressed,
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}