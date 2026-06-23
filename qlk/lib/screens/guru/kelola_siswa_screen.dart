import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class KelolaSiswaScreen extends StatefulWidget {
  const KelolaSiswaScreen({super.key});

  @override
  State<KelolaSiswaScreen> createState() => _KelolaSiswaScreenState();
}

class _KelolaSiswaScreenState extends State<KelolaSiswaScreen> {
  List<dynamic> _kelas = [];
  List<dynamic> _siswa = [];
  int? _kelasTerpilih;
  int? _guruId;
  bool _isLoadingKelas = true;
  bool _isLoadingSiswa = false;

  @override
  void initState() {
    super.initState();
    _loadGuruId();
  }

  Future<void> _loadGuruId() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _guruId = user['userId'];
    });
    if (_guruId != null) {
      _loadKelas();
    }
  }

  Future<void> _loadKelas() async {
    setState(() => _isLoadingKelas = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetKelas}?guru_id=$_guruId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _kelas = data['data'];
            _isLoadingKelas = false;
          });
          
          // Jika ada kelas, pilih yang pertama
          if (_kelas.isNotEmpty) {
            _kelasTerpilih = _kelas[0]['id'];
            _loadSiswa();
          }
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal memuat kelas',
            backgroundColor: Colors.red,
          );
          setState(() => _isLoadingKelas = false);
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
      setState(() => _isLoadingKelas = false);
    }
  }

  Future<void> _loadSiswa() async {
    if (_kelasTerpilih == null) return;

    setState(() => _isLoadingSiswa = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetSiswaKelas}?kelas_id=$_kelasTerpilih&guru_id=$_guruId');
      final response = await http.get(url);

      print('📡 Siswa Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _siswa = data['data'];
          });
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal memuat siswa',
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoadingSiswa = false);
    }
  }

  Future<void> _keluarkanSiswa(int siswaId, String namaSiswa) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluarkan Siswa'),
        content: Text('Yakin ingin mengeluarkan $namaSiswa dari kelas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluarkan', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoadingSiswa = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}/keluar_siswa.php');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'siswa_id': siswaId,
          'kelas_id': _kelasTerpilih,
          'guru_id': _guruId,
        }),
      );

      final data = json.decode(response.body);

      if (data['success']) {
        Fluttertoast.showToast(
          msg: 'Siswa berhasil dikeluarkan',
          backgroundColor: Colors.green,
        );
        _loadSiswa(); // Refresh
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? 'Gagal mengeluarkan siswa',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoadingSiswa = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Siswa'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSiswa,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoadingKelas
          ? Center(
              child: LoadingAnimationWidget.threeRotatingDots(
                color: Colors.blue,
                size: 40,
              ),
            )
          : _kelas.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    // ===== DROPDOWN PILIH KELAS =====
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Kelas: ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButton<int>(
                              value: _kelasTerpilih,
                              isExpanded: true,
                              items: _kelas.map((kelas) {
                                return DropdownMenuItem<int>(
                                  value: kelas['id'],
                                  child: Text(kelas['nama_kelas'] ?? 'Tanpa Nama'),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _kelasTerpilih = value;
                                });
                                _loadSiswa();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ===== LIST SISWA =====
                    Expanded(
                      child: _isLoadingSiswa
                          ? Center(
                              child: LoadingAnimationWidget.threeRotatingDots(
                                color: Colors.blue,
                                size: 40,
                              ),
                            )
                          : _siswa.isEmpty
                              ? _buildEmptySiswaState()
                              : _buildSiswaList(),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.class_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'Belum ada kelas',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Buat kelas terlebih dahulu',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySiswaState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'Belum ada siswa',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bagikan kode akses ke siswa',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiswaList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _siswa.length,
      itemBuilder: (context, index) {
        final siswa = _siswa[index];
        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.person_outline,
                color: Colors.blue,
                size: 24,
              ),
            ),
            title: Text(
              siswa['nama_lengkap'] ?? 'Tanpa Nama',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '👤 ${siswa['username'] ?? '-'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (siswa['nisn'] != null)
                  Text(
                    '🆔 NISN: ${siswa['nisn']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                Row(
                  children: [
                    Text(
                      '📝 ${siswa['jumlah_quiz'] ?? 0} quiz',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (siswa['skor_tertinggi'] != null)
                      Text(
                        '🏆 Skor: ${siswa['skor_tertinggi']}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                Text(
                  'Bergabung: ${siswa['joined_at']?.toString()?.substring(0, 10) ?? '-'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.exit_to_app, color: Colors.red),
              onPressed: () => _keluarkanSiswa(
                siswa['id'],
                siswa['nama_lengkap'] ?? 'siswa',
              ),
              tooltip: 'Keluarkan Siswa',
            ),
          ),
        );
      },
    );
  }
}