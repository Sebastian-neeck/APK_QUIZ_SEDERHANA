import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class TambahSoalScreen extends StatefulWidget {
  const TambahSoalScreen({super.key});

  @override
  State<TambahSoalScreen> createState() => _TambahSoalScreenState();
}

class _TambahSoalScreenState extends State<TambahSoalScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _pertanyaanController = TextEditingController();
  final _opsiAController = TextEditingController();
  final _opsiBController = TextEditingController();
  final _opsiCController = TextEditingController();
  final _opsiDController = TextEditingController();
  
  String _jawabanBenar = 'a';
  bool _isLoading = false;
  bool _isLoadingKelas = true;
  int? _guruId;
  int? _kelasTerpilih;
  List<dynamic> _kelas = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _guruId = user['userId'];
    });
    
    if (_guruId != null) {
      await _loadKelas();
    }
  }

  Future<void> _loadKelas() async {
    setState(() => _isLoadingKelas = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetKelas}?guru_id=$_guruId');
      final response = await http.get(url);

      print('📡 Kelas Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _kelas = data['data'];
            if (_kelas.isNotEmpty) {
              _kelasTerpilih = _kelas[0]['id'];
            }
          });
        }
      }
    } catch (e) {
      print('❌ Error: $e');
    } finally {
      setState(() => _isLoadingKelas = false);
    }
  }

  Future<void> _handleTambahSoal() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_guruId == null) {
      Fluttertoast.showToast(
        msg: 'Gagal mendapatkan ID guru',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (_kelasTerpilih == null) {
      Fluttertoast.showToast(
        msg: 'Pilih kelas terlebih dahulu',
        backgroundColor: Colors.orange,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiTambahSoal}');
      
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'pertanyaan': _pertanyaanController.text.trim(),
          'opsi_a': _opsiAController.text.trim(),
          'opsi_b': _opsiBController.text.trim(),
          'opsi_c': _opsiCController.text.trim(),
          'opsi_d': _opsiDController.text.trim(),
          'jawaban_benar': _jawabanBenar,
          'kelas_id': _kelasTerpilih,
          'guru_id': _guruId,
        }),
      );

      final data = json.decode(response.body);
      
      if (data['success']) {
        // Cari nama kelas
        String namaKelas = '';
        for (var k in _kelas) {
          if (k['id'] == _kelasTerpilih) {
            namaKelas = k['nama_kelas'] ?? '';
            break;
          }
        }
        
        Fluttertoast.showToast(
          msg: '✅ Soal berhasil ditambahkan ke "$namaKelas"',
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG,
        );
        
        // Reset form
        _formKey.currentState!.reset();
        _pertanyaanController.clear();
        _opsiAController.clear();
        _opsiBController.clear();
        _opsiCController.clear();
        _opsiDController.clear();
        setState(() => _jawabanBenar = 'a');
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? 'Gagal menambahkan soal',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Soal'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ============================================================
                        // 🔥 DROPDOWN PILIH KELAS - BARU!
                        // ============================================================
                        const Text(
                          'Pilih Kelas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<int>(
                            value: _kelasTerpilih,
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: _kelas.map((kelas) {
                              return DropdownMenuItem<int>(
                                value: kelas['id'],
                                child: Text(
                                  kelas['nama_kelas'] ?? 'Tanpa Nama',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _kelasTerpilih = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ===== PERTANYAAN =====
                        const Text(
                          'Pertanyaan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _pertanyaanController,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan pertanyaan',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Pertanyaan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // ===== OPSI JAWABAN =====
                        const Text(
                          'Opsi Jawaban',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        _buildOpsiField('A', _opsiAController, Colors.blue.shade100),
                        const SizedBox(height: 8),
                        _buildOpsiField('B', _opsiBController, Colors.green.shade100),
                        const SizedBox(height: 8),
                        _buildOpsiField('C', _opsiCController, Colors.orange.shade100),
                        const SizedBox(height: 8),
                        _buildOpsiField('D', _opsiDController, Colors.purple.shade100),
                        const SizedBox(height: 20),

                        // ===== JAWABAN BENAR =====
                        const Text(
                          'Jawaban Benar',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            value: _jawabanBenar,
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: 'a', child: Text('A')),
                              DropdownMenuItem(value: 'b', child: Text('B')),
                              DropdownMenuItem(value: 'c', child: Text('C')),
                              DropdownMenuItem(value: 'd', child: Text('D')),
                            ],
                            onChanged: (value) {
                              setState(() => _jawabanBenar = value!);
                            },
                          ),
                        ),
                        const SizedBox(height: 30),

                        // ===== BUTTON SIMPAN =====
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleTambahSoal,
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
                                    'Simpan Soal',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Buat Kelas'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpsiField(String label, TextEditingController controller, Color bgColor) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Opsi $label',
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Opsi $label wajib diisi';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pertanyaanController.dispose();
    _opsiAController.dispose();
    _opsiBController.dispose();
    _opsiCController.dispose();
    _opsiDController.dispose();
    super.dispose();
  }
}