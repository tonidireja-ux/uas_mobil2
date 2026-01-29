import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/tagihan_state.dart';

final tagihanProvider =
    StateNotifierProvider<TagihanController, TagihanState>(
  (ref) => TagihanController(),
);

class TagihanController extends StateNotifier<TagihanState> {
  TagihanController() : super(TagihanState()); // HAPUS const

  final supabase = Supabase.instance.client;

  Future<void> cekTagihan(String noPelanggan) async {
    state = state.copyWith(loading: true, error: null);

    try {
      final pelanggan = await supabase
          .from('pelanggan')
          .select('nama')
          .eq('no_pelanggan', noPelanggan)
          .maybeSingle();

      if (pelanggan == null) {
        state = state.copyWith(
          loading: false,
          error: 'No pelanggan tidak ditemukan',
        );
        return;
      }

      // Ambil semua tunggakan
      final tunggakanList = await supabase
          .from('pembayaran')
          .select('jumlah_bayar, bulan, tahun')
          .eq('no_pelanggan', noPelanggan)
          .neq('status', 'LUNAS');

      // Ambil pembayaran terakhir
      final pembayaranTerakhir = await supabase
          .from('pembayaran')
          .select('jumlah_bayar, status, bulan, tahun')
          .eq('no_pelanggan', noPelanggan)
          .order('tahun', ascending: false)
          .order('bulan', ascending: false)
          .limit(1)
          .maybeSingle();

      int totalTunggakan = 0;
      String bulanTunggakan = '';

      if (tunggakanList.isNotEmpty) {
        for (var item in tunggakanList) {
          totalTunggakan += item['jumlah_bayar'] as int;
          bulanTunggakan += '${item['bulan']} ';
        }
      }

      state = state.copyWith(
        loading: false,
        nama: pelanggan['nama'],
        status: pembayaranTerakhir?['status'] ?? 'BELUM BAYAR',
        jumlahBayar: pembayaranTerakhir?['jumlah_bayar'] ?? 100000,
        bulan: pembayaranTerakhir?['bulan']?.toString() ?? 'Bulan Berjalan',
        tahun: pembayaranTerakhir?['tahun']?.toString() ?? DateTime.now().year.toString(),
        tunggakan: totalTunggakan > 0 ? totalTunggakan : null,
        bulanTunggakan: totalTunggakan > 0 ? bulanTunggakan.trim() : null,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Terjadi kesalahan sistem: $e',
      );
    }
  }
}