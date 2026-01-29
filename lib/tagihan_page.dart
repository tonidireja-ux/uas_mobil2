import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TagihanPage extends StatefulWidget {
  final String noPelanggan;

  const TagihanPage({super.key, required this.noPelanggan});

  @override
  State<TagihanPage> createState() => _TagihanPageState();
}

class _TagihanPageState extends State<TagihanPage> {
  Map<String, dynamic>? _tagihan;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTagihan(widget.noPelanggan);
  }

  Future<void> _fetchTagihan(String noPelanggan) async {
    setState(() {
      _loading = true;
      _tagihan = null;
      _error = null;
    });

    try {
      final supabase = Supabase.instance.client;

      final noPelangganInt = int.tryParse(noPelanggan);
      if (noPelangganInt == null) throw 'No pelanggan tidak valid';

      // Ambil data pelanggan
      final List<dynamic> pelangganList = await supabase
          .from('pelanggan')
          .select('nama, no_pelanggan')
          .eq('no_pelanggan', noPelangganInt);

      if (pelangganList.isEmpty) throw 'No pelanggan tidak ditemukan';

      final nama = (pelangganList[0] as Map<String, dynamic>)['nama'] ?? '-';

      // Ambil riwayat pembayaran
      final List<dynamic> riwayatList = await supabase
          .from('pembayaran')
          .select('bulan, tahun, jumlah_bayar, status')
          .eq('no_pelanggan', noPelangganInt)
          .order('tahun', ascending: false)
          .order('bulan', ascending: false);

      final List<Map<String, dynamic>> normalizedRiwayat = riwayatList
          .map((item) => Map<String, dynamic>.from(item as Map))
          .map((item) => {
                ...item,
                'status': ((item['status'] ?? '') as String).toUpperCase(),
              })
          .toList();

      setState(() {
        _tagihan = {'nama': nama, 'riwayat': normalizedRiwayat};
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pembayaran'),
        backgroundColor: Colors.red,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16), // jarak dari AppBar
                                Text(
                                  'Nama Pelanggan: ${_tagihan!['nama']}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: (_tagihan!['riwayat'] as List).isEmpty
                                      ? const Center(
                                          child: Text(
                                            'Belum ada riwayat pembayaran.\nTagihan default: Rp 100.000',
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : ListView.builder(
                                          itemCount:
                                              (_tagihan!['riwayat'] as List).length,
                                          itemBuilder: (context, index) {
                                            final item =
                                                (_tagihan!['riwayat'] as List)[index]
                                                    as Map<String, dynamic>;
                                            final bulan =
                                                item['bulan']?.toString() ?? '';
                                            final tahun =
                                                item['tahun']?.toString() ?? '';

                                            return Card(
                                              margin: const EdgeInsets.symmetric(
                                                  vertical: 6),
                                              child: ListTile(
                                                leading: Icon(
                                                  item['status'] == 'LUNAS'
                                                      ? Icons.check_circle
                                                      : Icons.warning,
                                                  color: item['status'] == 'LUNAS'
                                                      ? Colors.green
                                                      : Colors.orange,
                                                ),
                                                title: Text('Bulan $bulan $tahun'),
                                                subtitle: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                        'Jumlah Bayar: Rp ${item['jumlah_bayar']}'),
                                                    Text('Status: ${item['status']}'),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                          // Pop-up tengah untuk LUNAS
                          if ((_tagihan!['riwayat'] as List)
                              .any((item) => item['status'] == 'LUNAS'))
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.green, width: 3),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: const Text(
                                  'Haturnuhun atas pembayarannya',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
          ),
          // Footer hijau
          Container(
            width: double.infinity,
            color: Colors.green,
            padding: const EdgeInsets.all(16),
            child: const Text(
              'Terima kasih telah menggunakan layanan WiFi kami',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}