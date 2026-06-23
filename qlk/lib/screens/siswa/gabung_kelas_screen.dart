import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class GabungKelasScreen extends StatefulWidget {
  const GabungKelasScreen({super.key});

  @override
  State<GabungKelasScreen> createState() => _GabungKelasScreenState();
}

class _GabungKelasScreenState extends State<GabungKelasScreen> {
  final _kodeController = TextEditingController();
  bool _isLoading = false;
  int? _siswaId;
  String? _successMessage;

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
  }

  Future<void> _handleGabungKelas() async {
    final kode = _kodeController.text.trim().toUpperCase();
    
    if (kode.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Masukkan kode akses kelas',
        backgroundColor: Colors.orange,
      );
      return;
    }

    if (kode.length < 4) {
      Fluttertoast.showToast(
        msg: 'Kode akses minimal 4 karakter',
        backgroundColor: Colors.orange,
      );
      return;
    }

    if (_siswaId == null) {
      Fluttertoast.showToast(
        msg: 'Gagal mendapatkan ID siswa',
        backgroundColor: Colors.red,
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _successMessage = null;
    });

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiJoinKelas}');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'siswa_id': _siswaId,
          'kode_akses': kode,
        }),
      );

      print('📡 Gabung Kelas Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _successMessage = '✅ Berhasil bergabung ke kelas: ${data['data']['nama_kelas']}';
          });
          _kodeController.clear();
          Fluttertoast.showToast(
            msg: '🎉 Berhasil bergabung ke kelas!',
            backgroundColor: Colors.green,
          );
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal bergabung',
            backgroundColor: Colors.red,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Gagal terhubung ke server',
          backgroundColor: Colors.red,
        );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gabung Kelas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ===== ICON =====
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_box_outlined,
                  size: 60,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 24),
              
              // ===== TITLE =====
              const Text(
                'Masukkan Kode Kelas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masukkan kode akses yang diberikan oleh guru',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // ===== FIELD KODE =====
              TextField(
                controller: _kodeController,
                decoration: InputDecoration(
                  labelText: 'Kode Akses',
                  hintText: 'Contoh: A7F3K9',
                  prefixIcon: const Icon(Icons.key),
                  border: const OutlineInputBorder(),
                  helperText: 'Masukkan kode 6 karakter (huruf/angka)',
                  helperStyle: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleGabungKelas(),
                autofocus: true,
              ),
              const SizedBox(height: 16),

              // ===== SUCCESS MESSAGE =====
              if (_successMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _successMessage!,
                          style: TextStyle(color: Colors.green.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_successMessage != null) const SizedBox(height: 16),

              // ===== BUTTON =====
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleGabungKelas,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? LoadingAnimationWidget.threeRotatingDots(
                          color: Colors.white,
                          size: 30,
                        )
                      : const Text(
                          'Gabung Kelas',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // ===== INFO =====
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kode akses bisa didapatkan dari guru Anda',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }
}