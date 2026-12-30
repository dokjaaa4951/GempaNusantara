class Gempa {
  final String wilayah;
  final String waktu;
  final double magnitudo;
  final double kedalaman;
  final double lintang;
  final double bujur;
  final String? potensi;
  final String? dirasakan;

  const Gempa._(
    this.wilayah,
    this.waktu,
    this.magnitudo,
    this.kedalaman,
    this.lintang,
    this.bujur,
    this.potensi,
    this.dirasakan,
  );

  factory Gempa.fromJson(Map<String, dynamic> json) {
    double angka(Object? value) {
      final n = double.tryParse('$value');
      if (n == null || !n.isFinite) throw const FormatException();
      return n;
    }

    final wilayah = json['region'] ?? json['location'];
    final waktu = DateTime.tryParse('${json['datetime']}');
    final lat = angka(json['lat'] ?? json['latitude']);
    final lng = angka(json['lng'] ?? json['longitude']);
    final km = angka(json['depth_km']);
    if (wilayah is! String ||
        wilayah.trim().isEmpty ||
        waktu == null ||
        lat.abs() > 90 ||
        lng.abs() > 180 ||
        km < 0) {
      throw const FormatException();
    }

    final potensi =
        json['potential'] ??
        switch (json['potential_tsunami']) {
          true => 'Berpotensi tsunami',
          false => 'Tidak berpotensi tsunami',
          _ => null,
        };
    final dirasakan =
        json['felt_areas'] ??
        switch (json['is_felt']) {
          1 || true || '1' => 'Dirasakan',
          0 || false || '0' => 'Tidak dirasakan',
          _ => null,
        };
    return Gempa._(
      wilayah.trim(),
      _formatWaktu(waktu),
      angka(json['magnitude']),
      km,
      lat,
      lng,
      potensi?.toString(),
      dirasakan?.toString(),
    );
  }

  String get jarak =>
      '${kedalaman.toString().replaceFirst(RegExp(r'\.0$'), '')} km';
  String get koordinat =>
      '${lintang.abs().toStringAsFixed(2)}° ${lintang < 0 ? 'LS' : 'LU'}, '
      '${bujur.abs().toStringAsFixed(2)}° ${bujur < 0 ? 'BB' : 'BT'}';

  static String _formatWaktu(DateTime input) {
    // Pertahankan jam dari API jika respons tidak menyertakan zona waktu.
    final t = input.isUtc ? input.add(const Duration(hours: 7)) : input;
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${t.day} ${bulan[t.month - 1]} ${t.year} · '
        '${dua(t.hour)}:${dua(t.minute)}:${dua(t.second)}${input.isUtc ? ' WIB' : ''}';
  }
}
