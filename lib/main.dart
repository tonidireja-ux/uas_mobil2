import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tagihan_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pkrtkdmgycpdfesztetj.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBrcnRrZG1neWNwZGZlc3p0ZXRqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgyMjIxMTEsImV4cCI6MjA4Mzc5ODExMX0.Ljn6ASamR1FojR7DQcheRJWsh2LrZvqTCQ8GKZn-vOA',
  );

  runApp(
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cek Tagihan',
      home: const HomePage(),
    );
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _noPelangganController = TextEditingController();

  @override
  void dispose() {
    _noPelangganController.dispose();
    super.dispose();
  }

  void _cekTagihan() {
    final noPelanggan = _noPelangganController.text.trim();
    if (noPelanggan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nomor pelanggan terlebih dahulu')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TagihanPage(noPelanggan: noPelanggan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Tagihan Pelanggan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _noPelangganController,
              decoration: const InputDecoration(
                labelText: 'Nomor Pelanggan',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _cekTagihan,
              child: const Text('Lihat Riwayat Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}