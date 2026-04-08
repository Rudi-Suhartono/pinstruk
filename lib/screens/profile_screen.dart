import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pinstruk/data/database_helper.dart';
import 'package:pinstruk/logic/export_import_database.dart';
import 'package:pinstruk/widgets/export_options_sheet.dart';

class ProfileScreen extends StatefulWidget{
  const ProfileScreen({
    super.key
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _refresh() {
    setState(() {
      
    });
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Profile'),),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
              ),
              _buildMenuTile(
                cs: cs,
                icon: Icons.upload_file,
                title: "Export Database",
                subtitle: "Simpan cadangan data ke HP",
                onTap: () {
                  ExportOptionsSheet.show(
                    context,
                    title: 'Cadangkan Database',
                    options: [
                      ExportOption(
                        icon: Icons.save_alt,
                        title: 'Simpan ke Internal (Downloads)',
                        onTap: () => saveToInternal(context),
                      ),
                      ExportOption(
                        icon: Icons.share,
                        title: 'Kirim via WhatsApp / Lainnya',
                        onTap: () => exportDatabase(context),
                      ),
                    ],
                  );
                },
              ),
      
              SizedBox(height: 10),
      
              _buildMenuTile(
                cs: cs,
                icon: Icons.file_download,
                title: "Import Database",
                subtitle: "Pulihkan data dari file backup",
                onTap: () async {
                  // 1. Panggil pemilih file
                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    type: FileType.any, // Atau FileType.custom dengan allowedExtensions: ['db']
                  );

                  // 2. Cek apakah user membatalkan pilihan atau tidak
                  if (result != null && result.files.single.path != null) {
                    File backupFile = File(result.files.single.path!);
                    
                    // 3. Jalankan fungsi import yang sudah kamu buat
                    await importDatabase(backupFile);
                    
                    // 4. Beri feedback ke user
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Data berhasil dipulihkan!")),
                      );
                      _refresh();
                    }
                  }
                },
              ),
              _buildMenuTile(
                cs: cs, 
                icon: Icons.upload_file, 
                title: "Export ke CSV", 
                subtitle: "Simpan database menjadi CSV", 
                onTap: () async {
                  ExportOptionsSheet.show(
                    context,
                    title: "Simpan ke CSV",
                    options: [
                      ExportOption(
                        icon: Icons.save_alt, 
                        title: "Simpan di Internal (Documents)", 
                        onTap: () => saveCSVToInternal(context)
                      ),
                      ExportOption(
                        icon: Icons.share, 
                        title: "Kirim via WhatsApp / Lainnya",
                        onTap: () => exportToCSV(context)
                      )
                    ]
                  );
                }
              ),
              _eraseDatabase(cs: cs),
            ],
          ),
        )
      ),
    );
  }
  Widget _eraseDatabase({required ColorScheme cs}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Beri jarak antar kartu
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // Agar sudutnya melengkung (modern)
        color: cs.surfaceContainer, // Mengambil warna dari theme yang kamu buat
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: const Icon(Icons.delete_forever, color: Colors.red),
        title: Text(
          "Hapus Semua Data",
          style: TextStyle(color: Colors.red)
        ),
        trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        onTap: () async {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Hapus Data?"),
              content: const Text("Semua data transaksi dan pelanggan akan dihapus permanen."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
                TextButton(
                  onPressed: () async {
                    await DatabaseHelper.instance.clearAllData();
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Database telah dikosongkan")),
                      );
                    }
                  },
                  child: const Text("Hapus", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuTile({
    required ColorScheme cs, // Ubah tipe data menjadi ColorScheme
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Beri jarak antar kartu
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // Agar sudutnya melengkung (modern)
        color: cs.surfaceContainer, // Mengambil warna dari theme yang kamu buat
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: CircleAvatar(
          backgroundColor: cs.primary.withValues(alpha: 0.3), // Background ikon transparan tipis
          child: Icon(icon, color: cs.primary), // Ikon mengikuti warna Primary theme
        ),
        title: Text(
          title, 
          style: TextStyle(fontWeight: FontWeight.bold, color: cs.onSurface)
        ),
        subtitle: Text(
          subtitle, 
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)
        ),
        trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}