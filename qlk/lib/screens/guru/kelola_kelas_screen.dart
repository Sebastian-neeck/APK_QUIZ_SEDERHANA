import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class KelolaKelasScreen extends StatefulWidget {
  const KelolaKelasScreen({super.key});

  @override
  State<KelolaKelasScreen> createState() => _KelolaKelasScreenState();
}

class _KelolaKelasScreenState extends State<KelolaKelasScreen> {
  List<dynamic> _kelas = [];
  bool _isLoading = true;
  int? _guruId;
  
  // Dialog controllers
  final _namaKelasController = TextEditingController();
  final _deskripsiController = TextEditingController();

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
    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetKelas}?guru_id=$_guruId');
      final response = await http.get(url);

      print('📡 Kelas Response: ${response.body}');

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

  Future<void> _createKelas() async {
    if (_namaKelasController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: 'Nama kelas wajib diisi',
        backgroundColor: Colors.red,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiCreateKelas}');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'nama_kelas': _namaKelasController.text.trim(),
          'deskripsi': _deskripsiController.text.trim(),
          'guru_id': _guruId,
        }),
      );

      final data = json.decode(response.body);

      if (data['success']) {
        Fluttertoast.showToast(
          msg: '✅ Kelas berhasil dibuat!',
          backgroundColor: Colors.green,
        );
        Navigator.pop(context); // Tutup dialog
        _namaKelasController.clear();
        _deskripsiController.clear();
        _loadKelas(); // Refresh
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? 'Gagal membuat kelas',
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

  Future<void> _deleteKelas(int kelasId) async {
    // Konfirmasi hapus
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kelas'),
        content: const Text('Yakin ingin menghapus kelas ini? Semua data terkait akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiDeleteKelas}');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'kelas_id': kelasId,
          'guru_id': _guruId,
        }),
      );

      final data = json.decode(response.body);

      if (data['success']) {
        Fluttertoast.showToast(
          msg: 'Kelas berhasil dihapus',
          backgroundColor: Colors.green,
        );
        _loadKelas(); // Refresh
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? 'Gagal menghapus kelas',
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

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Kelas Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaKelasController,
              decoration: const InputDecoration(
                labelText: 'Nama Kelas',
                hintText: 'Contoh: Literasi Keuangan A',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deskripsiController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (Opsional)',
                hintText: 'Deskripsi kelas...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _namaKelasController.clear();
              _deskripsiController.clear();
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: _createKelas,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Buat Kelas'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kelas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateDialog,
            tooltip: 'Buat Kelas',
          ),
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
            'Tekan tombol + untuk membuat kelas',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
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
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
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
            title: Text(
              kelas['nama_kelas'] ?? 'Tanpa Nama',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (kelas['deskripsi'] != null && kelas['deskripsi'].isNotEmpty)
                  Text(
                    kelas['deskripsi'],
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
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '👥 ${kelas['jumlah_siswa'] ?? 0} siswa',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteKelas(kelas['id']),
              tooltip: 'Hapus Kelas',
            ),
            onTap: () {
              Fluttertoast.showToast(
                msg: 'Detail kelas: ${kelas['nama_kelas']}',
                backgroundColor: Colors.blue,
              );
            },
          ),
        );
      },
    );
  }
}