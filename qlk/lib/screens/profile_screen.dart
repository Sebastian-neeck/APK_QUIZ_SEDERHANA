import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  bool _isEditing = false;
  
  // Controllers
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['userId'];
      
      final url = Uri.parse('${Constants.baseUrl}/get_profile.php?user_id=$userId');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          setState(() {
            _userData = data['data'];
            _namaController.text = _userData['nama_lengkap'] ?? '';
            _emailController.text = _userData['email'] ?? '';
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Gagal memuat profil: $e',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await AuthService.updateProfile(
        userId: _userData['id'],
        namaLengkap: _namaController.text.trim(),
        email: _emailController.text.trim(),
      );
      
      if (result['success']) {
        Fluttertoast.showToast(
          msg: 'Profil berhasil diupdate!',
          backgroundColor: Colors.green,
        );
        setState(() {
          _userData['nama_lengkap'] = _namaController.text.trim();
          _userData['email'] = _emailController.text.trim();
          _isEditing = false;
        });
      } else {
        Fluttertoast.showToast(
          msg: result['message'] ?? 'Gagal update profil',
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
        title: const Text('Profil Saya'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                  _namaController.text = _userData['nama_lengkap'] ?? '';
                  _emailController.text = _userData['email'] ?? '';
                });
              },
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
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ===== FOTO PROFIL =====
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blue, width: 3),
                    ),
                    child: Icon(
                      _userData['role'] == 'guru' 
                          ? Icons.school 
                          : Icons.person,
                      size: 60,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // ===== NAMA =====
                  Text(
                    _userData['nama_lengkap'] ?? 'Nama',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // ===== ROLE =====
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _userData['role'] == 'guru' 
                          ? Colors.blue.shade100 
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _userData['role'] == 'guru' ? '👨‍🏫 Guru' : '👨‍🎓 Siswa',
                      style: TextStyle(
                        color: _userData['role'] == 'guru' 
                            ? Colors.blue.shade700 
                            : Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // ===== CARD INFO =====
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            icon: Icons.person_outline,
                            label: 'Username',
                            value: _userData['username'] ?? '-',
                          ),
                          const Divider(),
                          _buildInfoRow(
                            icon: Icons.badge_outlined,
                            label: 'Nama Lengkap',
                            value: _userData['nama_lengkap'] ?? '-',
                            isEditing: _isEditing,
                            controller: _namaController,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: _userData['email'] ?? 'Belum diisi',
                            isEditing: _isEditing,
                            controller: _emailController,
                          ),
                          if (_userData['role'] == 'siswa') ...[
                            const Divider(),
                            _buildInfoRow(
                              icon: Icons.numbers,
                              label: 'NISN',
                              value: _userData['nisn'] ?? '-',
                            ),
                          ],
                          const Divider(),
                          _buildInfoRow(
                            icon: Icons.calendar_today,
                            label: 'Bergabung Sejak',
                            value: _userData['created_at'] != null
                                ? _userData['created_at'].toString().substring(0, 10)
                                : '-',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // ===== BUTTON EDIT / SAVE =====
                  if (_isEditing)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() => _isEditing = false);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _updateProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Simpan'),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isEditing = false,
    TextEditingController? controller,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue.shade700),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: isEditing && controller != null
                ? TextFormField(
                    controller: controller,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
        ],
      ),
    );
  }
}