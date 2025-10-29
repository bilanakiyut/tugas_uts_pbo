import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'mahasiswa.dart';
import 'matakuliah.dart';

void main() {
  runApp(MaterialApp(
    home: MataKuliahPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class MataKuliahPage extends StatefulWidget {
  @override
  _MataKuliahPageState createState() => _MataKuliahPageState();
}

class _MataKuliahPageState extends State<MataKuliahPage> {
  List<MataKuliah> mataKuliahList = [];
  List<Mahasiswa> mahasiswaList = [];
  int? selectedMataKuliahId;

  final namaController = TextEditingController();
  final nimController = TextEditingController();
  final semesterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMataKuliah();
  }

  Future<void> _loadMataKuliah() async {
    final data = await DatabaseHelper().getMataKuliah();
    setState(() {
      mataKuliahList = data;
      if (mataKuliahList.isNotEmpty) {
        selectedMataKuliahId = mataKuliahList.first.id;
        _loadMahasiswa(selectedMataKuliahId!);
      } else {
        selectedMataKuliahId = null;
        mahasiswaList.clear();
      }
    });
  }

  Future<void> _loadMahasiswa(int idMk) async {
    final data = await DatabaseHelper().getMahasiswaByMataKuliah(idMk);
    setState(() {
      mahasiswaList = data;
    });
  }

  void _showTambahMataKuliahDialog() {
    final namaMkController = TextEditingController();
    final dosenController = TextEditingController();
    final sksController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text("Tambah Mata Kuliah"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: namaMkController,
                  decoration: InputDecoration(labelText: "Nama Mata Kuliah")),
              TextField(
                  controller: dosenController,
                  decoration: InputDecoration(labelText: "Dosen")),
              TextField(
                  controller: sksController,
                  decoration: InputDecoration(labelText: "SKS"),
                  keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                if (namaMkController.text.isEmpty ||
                    dosenController.text.isEmpty ||
                    sksController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Semua field Mata Kuliah harus diisi!")),
                  );
                  return;
                }
                final mk = MataKuliah(
                  namaMataKuliah: namaMkController.text,
                  dosen: dosenController.text,
                  sks: int.tryParse(sksController.text) ?? 0,
                );
                await DatabaseHelper().insertMataKuliah(mk);
                Navigator.pop(context);
                _loadMataKuliah();
              },
              child: Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _tambahMahasiswa() async {
    if (namaController.text.isEmpty ||
        nimController.text.isEmpty ||
        semesterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Semua field Mahasiswa harus diisi!")),
      );
      return;
    }

    final mhs = Mahasiswa(
      nama: namaController.text,
      nim: nimController.text,
      semester: int.tryParse(semesterController.text) ?? 1,
      idMataKuliah: selectedMataKuliahId!,
    );

    await DatabaseHelper().insertMahasiswa(mhs);

    namaController.clear();
    nimController.clear();
    semesterController.clear();

    _loadMahasiswa(selectedMataKuliahId!);
  }

  void _editMahasiswa(Mahasiswa mhs) {
    final editNamaController = TextEditingController(text: mhs.nama);
    final editNimController = TextEditingController(text: mhs.nim);
    final editSemesterController =
    TextEditingController(text: mhs.semester.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Mahasiswa"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: editNamaController,
                  decoration: InputDecoration(labelText: "Nama Mahasiswa")),
              TextField(
                  controller: editNimController,
                  decoration: InputDecoration(labelText: "NIM")),
              TextField(
                  controller: editSemesterController,
                  decoration: InputDecoration(labelText: "Semester"),
                  keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                if (editNamaController.text.isEmpty ||
                    editNimController.text.isEmpty ||
                    editSemesterController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Semua field harus diisi!")),
                  );
                  return;
                }

                final updatedMhs = Mahasiswa(
                  id: mhs.id,
                  nama: editNamaController.text,
                  nim: editNimController.text,
                  semester: int.tryParse(editSemesterController.text) ?? mhs.semester,
                  idMataKuliah: mhs.idMataKuliah,
                );

                await DatabaseHelper().updateMahasiswa(updatedMhs);
                Navigator.pop(context);
                _loadMahasiswa(selectedMataKuliahId!);
              },
              child: Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  void _hapusMataKuliah(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Hapus Mata Kuliah"),
        content: Text("Apakah Anda yakin ingin menghapus mata kuliah ini beserta mahasiswa terkait?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text("Hapus")),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper().deleteMataKuliah(id);
      selectedMataKuliahId = null;
      _loadMataKuliah();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manajemen Mata Kuliah"),
        actions: [
          IconButton(icon: Icon(Icons.add), onPressed: _showTambahMataKuliahDialog)
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mataKuliahList.isNotEmpty)
              Row(
                children: [
                  DropdownButton<int>(
                    value: selectedMataKuliahId,
                    items: mataKuliahList.map((mk) {
                      return DropdownMenuItem<int>(
                        value: mk.id,
                        child: Text(mk.namaMataKuliah),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedMataKuliahId = value!;
                      });
                      _loadMahasiswa(value!);
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: selectedMataKuliahId == null
                        ? null
                        : () => _hapusMataKuliah(selectedMataKuliahId!),
                  ),
                ],
              ),
            if (selectedMataKuliahId != null)
              FutureBuilder<MataKuliah?>(
                future:
                DatabaseHelper().getMataKuliahById(selectedMataKuliahId!),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final mk = snapshot.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Mata Kuliah: ${mk.namaMataKuliah}"),
                        Text("Dosen: ${mk.dosen}"),
                        Text("SKS: ${mk.sks}"),
                        SizedBox(height: 20),
                        Text("Tambah Mahasiswa:",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextField(
                            controller: namaController,
                            decoration:
                            InputDecoration(labelText: "Nama Mahasiswa")),
                        TextField(
                            controller: nimController,
                            decoration: InputDecoration(labelText: "NIM")),
                        TextField(
                            controller: semesterController,
                            decoration: InputDecoration(labelText: "Semester"),
                            keyboardType: TextInputType.number),
                        SizedBox(height: 10),
                        ElevatedButton(
                            onPressed: _tambahMahasiswa,
                            child: Text("Tambah Mahasiswa")),
                        SizedBox(height: 20),
                        Text("Daftar Mahasiswa:",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Divider(),
                      ],
                    );
                  }
                  return Container();
                },
              ),
            Expanded(
              child: ListView.builder(
                itemCount: mahasiswaList.length,
                itemBuilder: (context, index) {
                  final mhs = mahasiswaList[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Nama: ${mhs.nama}"),
                            Text("NIM: ${mhs.nim}"),
                            Text("Semester: ${mhs.semester}"),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, size: 20),
                              onPressed: () => _editMahasiswa(mhs),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, size: 20),
                              onPressed: () async {
                                if (mhs.id != null) {
                                  await DatabaseHelper().deleteMahasiswa(mhs.id!);
                                  _loadMahasiswa(selectedMataKuliahId!);
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
