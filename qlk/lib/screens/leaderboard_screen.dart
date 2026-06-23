import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../utils/constants.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<dynamic> _leaderboard = [];
  List<dynamic> _kelas = [];
  int? _kelasTerpilih;
  bool _isLoading = true;
  bool _isLoadingKelas = true;
  int? _userId;
  String _userRole = 'siswa';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await AuthService.getCurrentUser();
    print('📱 User Data: $user');
    setState(() {
      _userId = user['userId'];
      _userRole = user['role'] ?? 'siswa';
    });
    await _loadKelas();
  }

  Future<void> _loadKelas() async {
    setState(() => _isLoadingKelas = true);

    try {
      String urlString;
      if (_userRole == 'guru') {
        urlString = '${Constants.baseUrl}${Constants.apiGetKelas}?guru_id=$_userId';
      } else {
        urlString = '${Constants.baseUrl}${Constants.apiGetEnrolledKelas}?siswa_id=$_userId';
      }

      final url = Uri.parse(urlString);
      print('📡 Kelas URL: $url');
      
      final response = await http.get(url);
      print('📡 Kelas Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] && data['data'].isNotEmpty) {
          setState(() {
            _kelas = data['data'];
            _kelasTerpilih = _kelas[0]['id'];
          });
          print('✅ Kelas loaded: ${_kelas.length} kelas, terpilih: $_kelasTerpilih');
          await _loadLeaderboard();
        } else {
          setState(() {
            _kelas = [];
            _isLoadingKelas = false;
          });
          Fluttertoast.showToast(
            msg: _userRole == 'guru' 
                ? 'Anda belum memiliki kelas' 
                : 'Anda belum bergabung ke kelas manapun',
            backgroundColor: Colors.orange,
          );
        }
      }
    } catch (e) {
      print('❌ Error load kelas: $e');
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
      setState(() => _isLoadingKelas = false);
    }
  }

  Future<void> _loadLeaderboard() async {
    if (_kelasTerpilih == null) {
      print('⚠️ Kelas terpilih null, skip load leaderboard');
      setState(() {
        _isLoading = false;
        _isLoadingKelas = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isLoadingKelas = false;
    });

    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiLeaderboard}?kelas_id=$_kelasTerpilih&limit=20');
      print('📡 Leaderboard URL: $url');
      
      final response = await http.get(url);
      print('📡 Leaderboard Status: ${response.statusCode}');
      print('📡 Leaderboard Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📡 Parsed Data: $data');
        
        if (data['success']) {
          setState(() {
            _leaderboard = data['data'];
          });
          print('✅ Leaderboard loaded: ${_leaderboard.length} siswa');
        } else {
          setState(() => _leaderboard = []);
          Fluttertoast.showToast(
            msg: data['message'] ?? 'Belum ada data leaderboard',
            backgroundColor: Colors.orange,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Gagal terhubung ke server (${response.statusCode})',
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      print('❌ Error load leaderboard: $e');
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getMedalColor(int rank) {
    if (rank == 1) return Colors.amber;
    if (rank == 2) return Colors.grey.shade400;
    if (rank == 3) return Colors.brown.shade300;
    return Colors.transparent;
  }

  String _getMedalEmoji(int rank) {
    if (rank == 1) return '🥇';
    if (rank == 2) return '🥈';
    if (rank == 3) return '🥉';
    return '#$rank';
  }

  String _getNamaKelas() {
    for (var k in _kelas) {
      if (k['id'] == _kelasTerpilih) {
        return k['nama_kelas'] ?? 'Kelas';
      }
    }
    return 'Kelas';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFF9D423), Color(0xFFFF4E50)],
          ).createShader(bounds),
          child: const Text(
            '🏆 Leaderboard',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
            onPressed: _loadLeaderboard,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoadingKelas
          ? Center(
              child: LoadingAnimationWidget.threeRotatingDots(
                color: const Color(0xFF6C63FF),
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
                        color: Colors.white.withOpacity(0.03),
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.class_outlined,
                            color: Color(0xFF6C63FF),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButton<int>(
                              value: _kelasTerpilih,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1A1A2E),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              underline: const SizedBox(),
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
                                _loadLeaderboard();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // ===== LEADERBOARD CONTENT =====
                    Expanded(
                      child: _isLoading
                          ? Center(
                              child: LoadingAnimationWidget.threeRotatingDots(
                                color: const Color(0xFF6C63FF),
                                size: 40,
                              ),
                            )
                          : _leaderboard.isEmpty
                              ? _buildEmptyLeaderboardState()
                              : _buildLeaderboardContent(),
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
          Text(
            _userRole == 'guru' 
                ? 'Anda belum memiliki kelas' 
                : 'Anda belum bergabung ke kelas manapun',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _userRole == 'guru'
                ? 'Buat kelas terlebih dahulu'
                : 'Gabung ke kelas dengan kode akses',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLeaderboardState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.leaderboard_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'Belum ada data leaderboard',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada siswa yang mengerjakan quiz di kelas ini',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardContent() {
    final namaKelas = _getNamaKelas();
    final totalSiswa = _leaderboard.length;
    final skorTertinggi = _leaderboard.isNotEmpty ? _leaderboard[0]['skor_tertinggi'] : 0;
    final rataRata = _leaderboard.isNotEmpty 
        ? (_leaderboard.map((e) => e['skor_tertinggi']).reduce((a, b) => a + b) / totalSiswa).round()
        : 0;

    return Column(
      children: [
        // ===== HEADER STATISTIK =====
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF3F3D9E)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                '📚 $namaKelas',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(
                    'Total Siswa',
                    totalSiswa.toString(),
                    Icons.people,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  _buildStatItem(
                    'Skor Tertinggi',
                    '$skorTertinggi%',
                    Icons.emoji_events,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  _buildStatItem(
                    'Rata-rata',
                    '$rataRata%',
                    Icons.trending_up,
                  ),
                ],
              ),
            ],
          ),
        ),

        // ===== LIST LEADERBOARD =====
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _leaderboard.length,
            itemBuilder: (context, index) {
              final item = _leaderboard[index];
              final rank = item['rank'];
              final isTop3 = rank <= 3;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  gradient: isTop3
                      ? LinearGradient(
                          colors: [
                            _getMedalColor(rank).withOpacity(0.15),
                            _getMedalColor(rank).withOpacity(0.05),
                          ],
                        )
                      : null,
                  color: isTop3 ? null : Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isTop3
                        ? _getMedalColor(rank)
                        : Colors.white.withOpacity(0.05),
                    width: isTop3 ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isTop3
                          ? _getMedalColor(rank)
                          : Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isTop3
                          ? Text(
                              _getMedalEmoji(rank),
                              style: const TextStyle(fontSize: 18),
                            )
                          : Text(
                              '#$rank',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isTop3
                                    ? Colors.white
                                    : Colors.grey.shade500,
                              ),
                            ),
                    ),
                  ),
                  title: Text(
                    item['nama_lengkap'] ?? 'Unknown',
                    style: TextStyle(
                      fontWeight: isTop3 ? FontWeight.bold : FontWeight.normal,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    '${item['username'] ?? ''} • ${item['jumlah_attempt'] ?? 0} kali quiz',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${item['skor_tertinggi'] ?? 0}%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isTop3
                              ? _getMedalColor(rank)
                              : const Color(0xFF6C63FF),
                        ),
                      ),
                      if (item['skor_rata_rata'] != null)
                        Text(
                          'Rata-rata: ${item['skor_rata_rata']}%',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.white.withOpacity(0.8)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}