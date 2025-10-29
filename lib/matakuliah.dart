class MataKuliah {
  int? id;
  String namaMataKuliah;
  String dosen;
  int sks;

  MataKuliah({
    this.id,
    required this.namaMataKuliah,
    required this.dosen,
    required this.sks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': namaMataKuliah,
      'dosen': dosen,
      'sks': sks,
    };
  }

  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'],
      namaMataKuliah: map['nama'],
      dosen: map['dosen'],
      sks: map['sks'],
    );
  }
}
