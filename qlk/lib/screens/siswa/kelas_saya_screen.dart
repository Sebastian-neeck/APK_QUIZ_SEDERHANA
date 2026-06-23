import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class KelasSayaScreen extends StatefulWidget {
  const KelasSayaScreen({super.key});

  @override
  State<KelasSayaScreen> createState() => _KelasSayaScreenState();
}

class _KelasSayaScreenState extends State<KelasSayaScreen> {
  List<dynamic> _kelas = [];
  bool _isLoading = true;
  int? _siswaId;

  @override
  void initState() {
    super.initState();
    _loadSiswaId();
  }

  Future<void> _loadSiswaId() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _siswaId = user['userId'];
    });
    if (_siswaId != null) {
      _loadKelas();
    }
  }

  Future<void> _loadKelas() async {
    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetEnrolledKelas}?siswa_id=$_siswaId');
      final response = await http.get(url);

      print('📡 Kelas Saya Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _kelas = data['data'];
          });
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal memuat kelas',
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
      setState(() => _isLoading = false);
    }
  }

  Future<void> _leaveKelas(int kelasId, String namaKelas) async {
    // Konfirmasi keluar
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Kelas'),
        content: Text('Yakin ingin keluar dari kelas "$namaKelas"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiLeaveKelas}');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'siswa_id': _siswaId,
          'kelas_id': kelasId,
        }),
      );

      final data = json.decode(response.body);

      if (data['success']) {
        Fluttertoast.showToast(
          msg: 'Berhasil keluar dari kelas',
          backgroundColor: Colors.green,
        );
        _loadKelas(); // Refresh
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? 'Gagal keluar dari kelas',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _pilihKelas(Map<String, dynamic> kelas) {
    // Tampilkan detail kelas dan opsi
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.class_outlined,
                    color: Colors.blue.shade700,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kelas['nama_kelas'] ?? 'Tanpa Nama',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '👨‍🏫 ${kelas['nama_guru'] ?? 'Unknown'}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.key, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Kode: ${kelas['kode_akses'] ?? '---'}',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(width: 24),
                const Icon(Icons.quiz_outlined, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${kelas['jumlah_quiz'] ?? 0} quiz',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            if (kelas['deskripsi'] != null && kelas['deskripsi'].isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                kelas['deskripsi'],
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Bergabung: ${kelas['joined_at']?.toString()?.substring(0, 10) ?? '-'}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Fluttertoast.showToast(
                        msg: '📝 Mengerjakan quiz di ${kelas['nama_kelas']}',
                        backgroundColor: Colors.blue,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.quiz_outlined),
                    label: const Text('Kerjakan Quiz'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _leaveKelas(kelas['id'], kelas['nama_kelas']);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Keluar dari Kelas'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelas Saya'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadKelas,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: LoadingAnimationWidget.threeRotatingDots(
                color: Colors.blue,
                size: 40,
              ),
            )
          : _kelas.isEmpty
              ? _buildEmptyState()
              : _buildKelasList(),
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
            'Gabung ke kelas dengan kode akses',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              // Navigasi ke Gabung Kelas
              Navigator.pushNamed(context, '/gabung_kelas');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Gabung Kelas'),
          ),
        ],
      ),
    );
  }

  Widget _buildKelasList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _kelas.length,
      itemBuilder: (context, index) {
        final kelas = _kelas[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () => _pilihKelas(kelas),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // ===== ICON =====
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.class_outlined,
                      color: Colors.blue.shade700,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // ===== INFO =====
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kelas['nama_kelas'] ?? 'Tanpa Nama',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '👨‍🏫 ${kelas['nama_guru'] ?? 'Unknown'}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '🔑 ${kelas['kode_akses'] ?? '---'}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '📝 ${kelas['jumlah_quiz'] ?? 0} quiz',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // ===== ARROW =====
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}