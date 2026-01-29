import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tagihan_controller.dart';

class TagihanResultPage extends ConsumerStatefulWidget {
  final String noPelanggan;
  const TagihanResultPage({super.key, required this.noPelanggan});

  @override
  ConsumerState<TagihanResultPage> createState() =>
      _TagihanResultPageState();
}

class _TagihanResultPageState extends ConsumerState<TagihanResultPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        ref.read(tagihanProvider.notifier).cekTagihan(widget.noPelanggan));
  }

  Future<void> _showRiwayat() async {
    final supabase = ref.read(tagihanProvider.notifier).supabase;

    final riwayat = await supabase
        .from('pembayaran')
        .select('bulan, tahun, jumlah_bayar, status')
        .eq('no_pelanggan', widget.noPelanggan)
        .order('tahun', ascending: false)
        .order('bulan', ascending: false);

    if (!mounted) return; // ✅ Cegah error context tidak valid

    if (riwayat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada riwayat pembayaran')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Riwayat Pembayaran',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 300,
                child: ListView.builder(
                  itemCount: riwayat.length,
                  itemBuilder: (_, index) {
                    final item = riwayat[index];
                    return ListTile(
                      leading: Icon(
                        item['status'] == 'LUNAS'
                            ? Icons.check_circle
                            : Icons.error,
                        color: item['status'] == 'LUNAS'
                            ? Colors.green
                            : Colors.red,
                      ),
                      title: Text('Bulan ${item['bulan']} ${item['tahun']}'),
                      subtitle: Text(
                          'Rp ${item['jumlah_bayar']} - ${item['status']}'),
                    );
                  },
                ),
              ),
              TextButton(
                onPressed: () {
                  if (!mounted) return;
                  Navigator.pop(context);
                },
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tagihanProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header Merah
          Container(
            width: double.infinity,
            height: 100,
            color: Colors.red,
            alignment: Alignment.center,
            child: const Text(
              'Hasil Tagihan',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            ),
          ),

          // Tengah
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                      ? Center(
                          child: Text(
                            state.error!,
                            style: const TextStyle(
                                fontSize: 18, color: Colors.red),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nama: ${state.nama}',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            if (state.status == 'LUNAS')
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Tagihan bulan ini sudah terbayar',
                                    style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  if (state.tunggakan != null)
                                    Text(
                                      'Terdapat tunggakan sebelumnya: Rp ${state.tunggakan} (${state.bulanTunggakan})',
                                      style: const TextStyle(
                                          fontSize: 18, color: Colors.orange),
                                    ),
                                ],
                              )
                            else
                              Text(
                                'Tagihan bulan ${state.bulan}: Rp ${state.jumlahBayar}',
                                style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold),
                              ),
                            const SizedBox(height: 24),
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: _showRiwayat,
                                icon: const Icon(Icons.history),
                                label: const Text('Riwayat Pembayaran'),
                              ),
                            ),
                          ],
                        ),
            ),
          ),

          // Footer Merah
          Container(
            width: double.infinity,
            height: 50,
            color: Colors.red,
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () {
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text(
                'Kembali',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}