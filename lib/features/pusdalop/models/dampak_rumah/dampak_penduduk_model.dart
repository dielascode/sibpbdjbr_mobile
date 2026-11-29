class PendudukDialField {
  final String key;
  final String label;
  int value;

  PendudukDialField({
    required this.key,
    required this.label,
    required this.value,
  });
}

class DampakPendudukModel {
  final int kkTerdampak;
  final int kkBeresiko;
  final int kkMengungsi;
  final int kkTertangani;
  final int jiwaTerdampak;
  final int jiwaMengungsi;
  final int jiwaTertangani;
  final int lansia;
  final int balita;
  final int ibuHamil;

  const DampakPendudukModel({
    required this.kkTerdampak,
    required this.kkBeresiko,
    required this.kkMengungsi,
    required this.kkTertangani,
    required this.jiwaTerdampak,
    required this.jiwaMengungsi,
    required this.jiwaTertangani,
    required this.lansia,
    required this.balita,
    required this.ibuHamil,
  });

  // Dari JSON Laravel -> objek Dart
  factory DampakPendudukModel.fromJson(Map<String, dynamic> json) {
    return DampakPendudukModel(
      kkTerdampak: json['affected_kk'] ?? 0,
      kkBeresiko: json['risk_kk'] ?? 0,
      kkMengungsi: json['evacuated_kk'] ?? 0,
      kkTertangani: json['handled_kk'] ?? 0,
      jiwaTerdampak: json['affected_people'] ?? 0,
      jiwaMengungsi: json['evacuated_people'] ?? 0,
      jiwaTertangani: json['handled_people'] ?? 0,
      lansia: json['elderly'] ?? 0,
      balita: json['toddler'] ?? 0,
      ibuHamil: json['pregnant'] ?? 0,
    );
  }

  // Dari objek Dart -> JSON untuk dikirim ke Laravel
  Map<String, dynamic> toJson() => {
        'affected_kk': kkTerdampak,
        'risk_kk': kkBeresiko,
        'evacuated_kk': kkMengungsi,
        'handled_kk': kkTertangani,
        'affected_people': jiwaTerdampak,
        'evacuated_people': jiwaMengungsi,
        'handled_people': jiwaTertangani,
        'elderly': lansia,
        'toddler': balita,
        'pregnant': ibuHamil,
      };

  DampakPendudukModel copyWith({
    int? kkTerdampak,
    int? kkBeresiko,
    int? kkMengungsi,
    int? kkTertangani,
    int? jiwaTerdampak,
    int? jiwaMengungsi,
    int? jiwaTertangani,
    int? lansia,
    int? balita,
    int? ibuHamil,
  }) {
    return DampakPendudukModel(
      kkTerdampak: kkTerdampak ?? this.kkTerdampak,
      kkBeresiko: kkBeresiko ?? this.kkBeresiko,
      kkMengungsi: kkMengungsi ?? this.kkMengungsi,
      kkTertangani: kkTertangani ?? this.kkTertangani,
      jiwaTerdampak: jiwaTerdampak ?? this.jiwaTerdampak,
      jiwaMengungsi: jiwaMengungsi ?? this.jiwaMengungsi,
      jiwaTertangani: jiwaTertangani ?? this.jiwaTertangani,
      lansia: lansia ?? this.lansia,
      balita: balita ?? this.balita,
      ibuHamil: ibuHamil ?? this.ibuHamil,
    );
  }
}

class DampakKorbanModel {
  final int luka;
  final int meninggal;
  final int hilang;

  const DampakKorbanModel({
    required this.luka,
    required this.meninggal,
    required this.hilang,
  });

  factory DampakKorbanModel.fromJson(Map<String, dynamic> json) {
    return DampakKorbanModel(
      luka: json['wound'] ?? 0,
      meninggal: json['died'] ?? 0,
      hilang: json['missing'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'wound': luka,
        'died': meninggal,
        'missing': hilang,
      };

  DampakKorbanModel copyWith({
    int? luka,
    int? meninggal,
    int? hilang,
  }) {
    return DampakKorbanModel(
      luka: luka ?? this.luka,
      meninggal: meninggal ?? this.meninggal,
      hilang: hilang ?? this.hilang,
    );
  }
}