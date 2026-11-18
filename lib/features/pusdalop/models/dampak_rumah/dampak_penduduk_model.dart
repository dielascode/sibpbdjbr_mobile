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
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;

  const DampakKorbanModel({
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
  });

  DampakKorbanModel copyWith({
    int? rusakRingan,
    int? rusakSedang,
    int? rusakBerat,
  }) {
    return DampakKorbanModel(
      rusakRingan: rusakRingan ?? this.rusakRingan,
      rusakSedang: rusakSedang ?? this.rusakSedang,
      rusakBerat: rusakBerat ?? this.rusakBerat,
    );
  }
}