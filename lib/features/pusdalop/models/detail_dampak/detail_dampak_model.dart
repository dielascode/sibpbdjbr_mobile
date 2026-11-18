class DampakFieldItem {
  final String key;
  final String label;
  final String unitSuffix;
  int value;

  DampakFieldItem({
    required this.key,
    required this.label,
    this.unitSuffix = '',
    required this.value,
  });
}

class DampakRumahModel {
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;
  final String keterangan;

  const DampakRumahModel({
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
    required this.keterangan,
  });

  DampakRumahModel copyWith({
    int? rusakRingan,
    int? rusakSedang,
    int? rusakBerat,
    String? keterangan,
  }) {
    return DampakRumahModel(
      rusakRingan: rusakRingan ?? this.rusakRingan,
      rusakSedang: rusakSedang ?? this.rusakSedang,
      rusakBerat: rusakBerat ?? this.rusakBerat,
      keterangan: keterangan ?? this.keterangan,
    );
  }
}

class DampakInfrastrukturModel {
  final String jenisInfrastruktur;
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;
  final int jumlah;
  final int luasM2;
  final String keterangan;

  const DampakInfrastrukturModel({
    required this.jenisInfrastruktur,
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
    required this.jumlah,
    required this.luasM2,
    required this.keterangan,
  });

  DampakInfrastrukturModel copyWith({
    String? jenisInfrastruktur,
    int? rusakRingan,
    int? rusakSedang,
    int? rusakBerat,
    int? jumlah,
    int? luasM2,
    String? keterangan,
  }) {
    return DampakInfrastrukturModel(
      jenisInfrastruktur: jenisInfrastruktur ?? this.jenisInfrastruktur,
      rusakRingan: rusakRingan ?? this.rusakRingan,
      rusakSedang: rusakSedang ?? this.rusakSedang,
      rusakBerat: rusakBerat ?? this.rusakBerat,
      jumlah: jumlah ?? this.jumlah,
      luasM2: luasM2 ?? this.luasM2,
      keterangan: keterangan ?? this.keterangan,
    );
  }
}