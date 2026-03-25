import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';
import 'package:pinstruk/screens/struct_image.dart';
import 'package:pinstruk/screens/struct_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final String nowDate = DateTime.now().toIso8601String().substring(0, 10);
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Container(
        margin: EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => StructScreen()));
                setState(() {
                });
              },
              child: Text('Buat struk')
            ),
            NowdayCustomers(cs, nowDate),
          ],
        ),
      )
    );
  }

  Expanded NowdayCustomers(ColorScheme cs, String nowDate) { 
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(top: 16),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(12)
        ),
        child: FutureBuilder<List<Map<String, dynamic>>>( // Gunakan List
          future: DatabaseHelper.instance.getCustomersByDate(nowDate),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Belum ada data hari ini"));
            }

            final customers = snapshot.data!;
            return ListView.builder(
              shrinkWrap: true, // Karena di dalam Column
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final item = customers[index];
                return ListTile(
                  title: Text(item['customer_name']),
                  onTap: () async {
                    await Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => StructImage(id: item['id'])),
                    );
                    setState(() {
                      
                    });
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}