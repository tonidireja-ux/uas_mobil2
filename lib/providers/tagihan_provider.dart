import 'package:flutter_riverpod/flutter_riverpod.dart';

// State
class TagihanState {
  final bool loading;
  final String? error;
  final String? nama;
  final List<Map<String, dynamic>> riwayat;

  TagihanState({
    this.loading = false,
    this.error,
    this.nama,
    this.riwayat = const [],
  });

  TagihanState copyWith({
    bool? loading,
    String? error,
    String? nama,
    List<Map<String, dynamic>>? riwayat,
  }) {
    return TagihanState(
      loading: loading ?? this.loading,
      error: error,
      nama: nama ?? this.nama,
      riwayat: riwayat ?? this.riwayat,
    );
  }
}

// Notifier
class TagihanNotifier extends StateNotifier<TagihanState> {
  TagihanNotifier() : super(TagihanState());

  Future<void> getRiwayat(String noPelanggan) async {
    try {
      state = state.copyWith(loading: true, error: null);
      await Future.delayed(const Duration(seconds: 1)); // simulasi API

      // Dummy data
      final dataNama = 'Budi Santoso';
      final dataRiwayat = [
        {'bulan': 'Januari', 'tahun': '2026', 'jumlah_bayar': 50000, 'status': 'LUNAS'},
        {'bulan': 'Februari', 'tahun': '2026', 'jumlah_bayar': 50000, 'status': 'BELUM LUNAS'},
      ];

      state = state.copyWith(
        loading: false,
        nama: dataNama,
        riwayat: dataRiwayat,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

// Provider
final tagihanProvider =
    StateNotifierProvider<TagihanNotifier, TagihanState>(
        (ref) => TagihanNotifier());