import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/tagihan_provider.dart'; // pastikan path benar
import 'tagihan_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _noPelangganController =
      TextEditingController();

  Future<void> _cekTagihan() async {
    final noPelanggan = _noPelangganController.text.trim();
    if (noPelanggan.isEmpty) return;

    // Ambil nama pelanggan (optional, biar loading muncul)
    await ref.read(tagihanProvider.notifier).cekTagihan(noPelanggan);

    // Pastikan widget masih mounted sebelum navigasi
    if (!mounted) return;

    // Navigasi ke halaman tagihan, wajib kasih noPelanggan
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TagihanPage(noPelanggan: noPelanggan),
      ),
    );
  }

  @override
  void dispose() {
    _noPelangganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page'),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _noPelangganController,
              decoration: const InputDecoration(
                labelText: 'No Pelanggan',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _cekTagihan,
              child: const Text('Cek Tagihan'),
            ),
          ],
        ),
      ),
    );
  }
}