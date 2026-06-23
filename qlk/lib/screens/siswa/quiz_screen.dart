import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../utils/constants.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> _soal = [];
  List<dynamic> _kelasSaya = [];
  Map<int, String> _jawaban = {};
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isLoadingKelas = true;
  bool _isSubmitting = false;
  bool _isFinished = false;
  bool _isPilihKelas = true;
  int _skor = 0;
  int _benar = 0;
  int? _siswaId;
  int? _kelasTerpilih;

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
      await _loadKelasSaya();
    }
  }

  Future<void> _loadKelasSaya() async {
    setState(() => _isLoadingKelas = true);

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetEnrolledKelas}?siswa_id=$_siswaId');
      final response = await http.get(url);

      print('📡 Kelas Saya Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _kelasSaya = data['data'];
            _isLoadingKelas = false;
          });
          
          if (_kelasSaya.length == 1) {
            _kelasTerpilih = _kelasSaya[0]['id'];
            _isPilihKelas = false;
            _loadSoal();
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

  Future<void> _loadSoal() async {
    if (_kelasTerpilih == null) {
      Fluttertoast.showToast(
        msg: 'Pilih kelas terlebih dahulu',
        backgroundColor: Colors.orange,
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiGetSoalRandom}?kelas_id=$_kelasTerpilih&limit=5');
      final response = await http.get(url);
      
      print('📡 Quiz Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _soal = data['data'];
            _jawaban = {};
            _currentIndex = 0;
            _isFinished = false;
            _isPilihKelas = false;
          });
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal memuat soal',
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

  void _pilihJawaban(String jawaban) {
    setState(() {
      _jawaban[_currentIndex] = jawaban;
    });
  }

  void _nextSoal() {
    if (_currentIndex < _soal.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _prevSoal() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _goToSoal(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _submitQuiz() async {
    if (_jawaban.length < _soal.length) {
      Fluttertoast.showToast(
        msg: '⚠️ Jawab semua soal terlebih dahulu!',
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

    setState(() => _isSubmitting = true);

    try {
      int benar = 0;
      for (int i = 0; i < _soal.length; i++) {
        final soal = _soal[i];
        final jawabanSiswa = _jawaban[i] ?? '';
        if (jawabanSiswa.toLowerCase() == soal['jawaban_benar'].toLowerCase()) {
          benar++;
        }
      }
      
      final skor = (benar / _soal.length * 100).round();
      
      setState(() {
        _benar = benar;
        _skor = skor;
        _isFinished = true;
      });

      Map<String, String> jawabanMap = {};
      for (int i = 0; i < _soal.length; i++) {
        final soal = _soal[i];
        final soalId = soal['id'].toString();
        final jawabanSiswa = _jawaban[i] ?? '';
        jawabanMap[soalId] = jawabanSiswa;
      }
      
      print('📤 Submit Data:');
      print('   siswa_id: $_siswaId');
      print('   kelas_id: $_kelasTerpilih');
      print('   jawaban: $jawabanMap');

      final url = Uri.parse('${Constants.baseUrl}${Constants.apiSubmitQuiz}');
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'siswa_id': _siswaId,
          'kelas_id': _kelasTerpilih,
          'jawaban': jawabanMap,
        }),
      );

      print('📡 Submit Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          Fluttertoast.showToast(
            msg: '✅ Quiz selesai! Skor: $skor',
            backgroundColor: Colors.green,
          );
        } else {
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Gagal menyimpan hasil',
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
      setState(() => _isSubmitting = false);
    }
  }

  void _resetQuiz() {
    setState(() {
      _isFinished = false;
      _soal = [];
      _jawaban = {};
      _currentIndex = 0;
      _skor = 0;
      _benar = 0;
      _isPilihKelas = true;
      _kelasTerpilih = null;
    });
    _loadKelasSaya();
  }

  void _pilihKelas(int kelasId) {
    setState(() {
      _kelasTerpilih = kelasId;
    });
    _loadSoal();
  }

  // ============================================================
  // 🔥 NAVIGASI SOAL (DOTS)
  // ============================================================
  Widget _buildSoalNavigator() {
    final total = _soal.length;
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(total, (index) {
        final isAnswered = _jawaban.containsKey(index);
        final isActive = _currentIndex == index;
        
        return GestureDetector(
          onTap: () => _goToSoal(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isActive
                  ? const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
                    )
                  : isAnswered
                      ? LinearGradient(
                          colors: [Colors.green, Colors.green.shade700],
                        )
                      : null,
              color: isActive
                  ? null
                  : isAnswered
                      ? null
                      : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: isActive
                    ? const Color(0xFF6C63FF)
                    : isAnswered
                        ? Colors.green
                        : Colors.white.withOpacity(0.1),
                width: isActive ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isActive || isAnswered
                      ? Colors.white
                      : Colors.white.withOpacity(0.4),
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      appBar: AppBar(
        title: Text(
          _isFinished ? 'Hasil Quiz' : 'Kerjakan Quiz',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingKelas
          ? Center(
              child: LoadingAnimationWidget.threeRotatingDots(
                color: const Color(0xFF6C63FF),
                size: 40,
              ),
            )
          : _isPilihKelas
              ? _buildPilihKelasScreen()
              : _isLoading
                  ? Center(
                      child: LoadingAnimationWidget.threeRotatingDots(
                        color: const Color(0xFF6C63FF),
                        size: 40,
                      ),
                    )
                  : _isFinished
                      ? _buildResultScreen()
                      : _buildQuizScreen(),
    );
  }

  Widget _buildPilihKelasScreen() {
    if (_kelasSaya.isEmpty) {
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
              'Gabung ke kelas terlebih dahulu',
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
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Gabung Kelas'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Kelas',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih kelas untuk mengerjakan quiz',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFFB0B0C8),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: _kelasSaya.length,
              itemBuilder: (context, index) {
                final kelas = _kelasSaya[index];
                final isSelected = _kelasTerpilih == kelas['id'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(isSelected ? 0.15 : 0.05),
                        Colors.white.withOpacity(isSelected ? 0.05 : 0.02),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected 
                          ? const Color(0xFF6C63FF) 
                          : Colors.white.withOpacity(0.05),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
                              )
                            : null,
                        color: isSelected ? null : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.class_outlined,
                        color: isSelected ? Colors.white : Colors.grey.shade500,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      kelas['nama_kelas'] ?? 'Tanpa Nama',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.grey.shade300,
                      ),
                    ),
                    subtitle: Text(
                      '👨‍🏫 ${kelas['nama_guru'] ?? 'Unknown'}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Colors.white70 : Colors.grey.shade500,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Color(0xFF6C63FF))
                        : null,
                    onTap: () => _pilihKelas(kelas['id']),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizScreen() {
    if (_soal.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Belum ada soal',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Silakan tambahkan soal terlebih dahulu',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
          ],
        ),
      );
    }

    final soal = _soal[_currentIndex];
    final total = _soal.length;
    final jawabanTerpilih = _jawaban[_currentIndex] ?? '';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Soal ${_currentIndex + 1} dari $total',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: _jawaban.length == total 
                            ? Colors.green 
                            : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_jawaban.length}/$total',
                        style: TextStyle(
                          fontSize: 13,
                          color: _jawaban.length == total 
                              ? Colors.green 
                              : Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _jawaban.length / total,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF6C63FF),
                  ),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 12),
              _buildSoalNavigator(),
            ],
          ),
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6C63FF).withOpacity(0.1),
                        const Color(0xFF00D2FF).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF6C63FF).withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    soal['pertanyaan'] ?? 'Pertanyaan tidak tersedia',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                _buildOpsiButton('A', soal['opsi_a'] ?? '', jawabanTerpilih),
                const SizedBox(height: 10),
                _buildOpsiButton('B', soal['opsi_b'] ?? '', jawabanTerpilih),
                const SizedBox(height: 10),
                _buildOpsiButton('C', soal['opsi_c'] ?? '', jawabanTerpilih),
                const SizedBox(height: 10),
                _buildOpsiButton('D', soal['opsi_d'] ?? '', jawabanTerpilih),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            border: Border(
              top: BorderSide(
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _currentIndex > 0 ? _prevSoal : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: _currentIndex > 0 
                          ? const Color(0xFF6C63FF) 
                          : Colors.white.withOpacity(0.1),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('⬅ Sebelumnya'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _currentIndex < total - 1
                      ? _nextSoal
                      : (_jawaban.length == total ? _submitQuiz : null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentIndex == total - 1
                        ? (_jawaban.length == total 
                            ? Colors.green 
                            : Colors.orange)
                        : const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _currentIndex == total - 1 
                        ? (_jawaban.length == total 
                            ? '✅ Selesai' 
                            : '⚠️ Jawab Semua')
                        : 'Selanjutnya ➡',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpsiButton(String label, String text, String selected) {
    final isSelected = selected == label.toLowerCase();
    
    return InkWell(
      onTap: () => _pilihJawaban(label.toLowerCase()),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.02),
                  ],
                ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFF6C63FF) 
                : Colors.white.withOpacity(0.05),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected 
                    ? Colors.white 
                    : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? const Color(0xFF6C63FF) : Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: isSelected ? Colors.white : Colors.white70,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: _skor >= 70
                  ? LinearGradient(
                      colors: [Colors.green, Colors.green.shade700],
                    )
                  : LinearGradient(
                      colors: [Colors.orange, Colors.orange.shade700],
                    ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _skor >= 70 ? Icons.emoji_events : Icons.school,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF00D2FF)],
            ).createShader(bounds),
            child: Text(
              '$_skor%',
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _skor >= 70 ? '🎉 Selamat! Anda Lulus!' : '📚 Terus Belajar!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.05),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Benar', _benar, Colors.green),
                _buildStatItem('Salah', _soal.length - _benar, Colors.red),
                _buildStatItem('Total', _soal.length, const Color(0xFF6C63FF)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF6C63FF)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Kembali'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _resetQuiz,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Ulangi Quiz'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}