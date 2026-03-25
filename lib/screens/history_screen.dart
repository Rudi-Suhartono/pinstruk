import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';
import 'package:pinstruk/screens/receipt_image.dart';
import 'package:pinstruk/widgets/customer_history_card.dart';

class HistoryScreen extends StatefulWidget{
  const HistoryScreen({
    super.key
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Fungsi untuk refresh data setelah dihapus
  void _refreshData() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Gunakan Scaffold agar layout lebih stabil
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: DatabaseHelper.instance.getAllRecords(),
            builder: _loadContent,
          ),
        ),
      ),
    );
  }

  Widget _loadContent(context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(child: Text("Error: ${snapshot.error}"));
    }
    if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return const Center(child: Text("Data tidak ditemukan"));
    }

    // Kirim fungsi refresh ke widget anak
    return ListOfCustomers(
      data: snapshot.data!, 
      onDelete: _refreshData,
    );
  }
}

class ListOfCustomers extends StatefulWidget {
  final List<Map<String, dynamic>> data; // Ubah ke List
  final VoidCallback onDelete; // Callback untuk refresh UI

  const ListOfCustomers({
    super.key,
    required this.data,
    required this.onDelete,
  });

  @override
  State<ListOfCustomers> createState() => _ListOfCustomersState();
}

class _ListOfCustomersState extends State<ListOfCustomers> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.data.length,
      itemBuilder: (context, index) {
        final item = widget.data[index];

        // Gunakan widget yang sudah diekstrak
        return CustomerHistoryCard(
          item: item,
          onTap: () async {
            await Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => ReceiptImage(id: item['id'])),
            );
            widget.onDelete(); // Refresh saat kembali dari detail
          },
          onDelete: widget.onDelete, // Teruskan fungsi refresh-nya
        );
      },
    );
  }
}