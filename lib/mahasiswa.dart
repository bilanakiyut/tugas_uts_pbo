class Mahasiswa {
  int? id;
  String nama;
  String nim;
  int semester;
  int idMataKuliah;

  Mahasiswa({
    this.id,
    required this.nama,
    required this.nim,
    required this.semester,
    required this.idMataKuliah,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'nim': nim,
      'semester': semester,
      'idMataKuliah': idMataKuliah,
    };
  }

  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      id: map['id'],
      nama: map['nama'],
      nim: map['nim'],
      semester: map['semester'],
      idMataKuliah: map['idMataKuliah'],
    );
  }
}
