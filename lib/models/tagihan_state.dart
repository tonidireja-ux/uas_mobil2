class TagihanState {
  final bool loading;
  final String? nama;
  final String? error;
  final List<Map<String, dynamic>> riwayat; // Riwayat pembayaran

  TagihanState({
    this.loading = false,
    this.nama,
    this.error,
    this.riwayat = const [],
  });

  TagihanState copyWith({
    bool? loading,
    String? nama,
    String? error,
    List<Map<String, dynamic>>? riwayat,
  }) {
    return TagihanState(
      loading: loading ?? this.loading,
      nama: nama ?? this.nama,
      error: error ?? this.error,
      riwayat: riwayat ?? this.riwayat,
    );
  }
}