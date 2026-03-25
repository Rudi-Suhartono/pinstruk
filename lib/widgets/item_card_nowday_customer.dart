import 'package:flutter/material.dart';

class ItemCardNowdayCustomer extends StatelessWidget {
  final Map<String, dynamic> data;
  final List items;

  const ItemCardNowdayCustomer({
    super.key,
    required this.data,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Nama    : ${data['customer_name']}",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
          ),
          Text(
            "Alamat  : ${data['customer_address']}",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 20),

          const Divider(),
          
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(), // Jika di dalam ScrollView lain
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      // 1. Nama Barang (Kita beri ruang paling luas)
                      Expanded(
                        flex: 4, 
                        child: Text(
                          item['item_name'] ?? '-',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis, // Jika nama kepanjangan, tidak berantakan
                        ),
                      ),
                      
                      // 2. Quantity (Di tengah)
                      Expanded(
                        flex: 2,
                        child: Text(
                          "${item['quantity']}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      
                      // 3. Harga (Di paling kanan)
                      Expanded(
                        flex: 3,
                        child: Text(
                          "Rp ${item['price']}",
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          const Divider(thickness: 2),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Harga:",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  "Rp ${data['total_price']}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}