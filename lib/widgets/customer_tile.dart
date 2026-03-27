// ignore_for_file: strict_top_level_inference, prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';

class CustomerTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final index;
  final onActionPressed;

  const CustomerTile({
    super.key, 
    required this.item, 
    required this.onTap,
    required this.index,
    required this.onActionPressed
  });

  @override
  Widget build(BuildContext context) {
    final bool isExported = item['is_exported'] == 1;
    int listNum = index + 1;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isExported ? Colors.green : Theme.of(context).colorScheme.primaryContainer,
        child: Text(
          listNum.toString(),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
        ),
      ),
      title: Text(
        item['customer_name'] ?? 'Tanpa Nama',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(item['customer_address'] ?? '-'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center, // Memaksa semua anak di tengah vertikal
        children: [
          IconButton(
            // VisualDensity.compact akan mengurangi padding berlebih pada IconButton
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit, size: 20),
            onPressed: onActionPressed,
          ),
          const SizedBox(width: 4), // Memberi sedikit jarak
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}