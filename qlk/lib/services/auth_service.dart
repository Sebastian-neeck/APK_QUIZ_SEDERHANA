import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../utils/constants.dart';
import '../models/user_model.dart';

class AuthService {
  // ============================================================
  // LOGIN
  // ============================================================
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiLogin}');
      
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'username': username.trim(),
          'password': password.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final user = data['data'];
          await _saveUserSession(user);
          
          return {
            'success': true,
            'role': user['role'],
            'user': user,
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Login gagal',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Gagal terhubung ke server (Error ${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // ============================================================
  // REGISTER
  // ============================================================
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String namaLengkap,
    required String role,
    String? nisn,
  }) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiRegister}');
      
      final Map<String, dynamic> body = {
        'username': username.trim(),
        'password': password.trim(),
        'nama_lengkap': namaLengkap.trim(),
        'role': role,
      };
      
      if (nisn != null && nisn.isNotEmpty) {
        body['nisn'] = nisn.trim();
      }
      
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        return {
          'success': false,
          'message': 'Gagal terhubung ke server (Error ${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // ============================================================
  // SIMPAN SESSION USER
  // ============================================================
  static Future<void> _saveUserSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(Constants.prefUserId, user['id']);
    await prefs.setString(Constants.prefUserRole, user['role']);
    await prefs.setString(Constants.prefUserNama, user['nama_lengkap']);
    await prefs.setString(Constants.prefUserUsername, user['username']);
    if (user['nisn'] != null) {
      await prefs.setString(Constants.prefUserNisn, user['nisn']);
    }
  }

  // ============================================================
  // CEK LOGIN STATUS
  // ============================================================
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(Constants.prefUserId) != null;
  }

  // ============================================================
  // GET CURRENT USER
  // ============================================================
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'userId': prefs.getInt(Constants.prefUserId),
      'role': prefs.getString(Constants.prefUserRole),
      'nama': prefs.getString(Constants.prefUserNama),
      'username': prefs.getString(Constants.prefUserUsername),
      'nisn': prefs.getString(Constants.prefUserNisn),
    };
  }

  // ============================================================
  // LOGOUT
  // ============================================================
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Fluttertoast.showToast(
      msg: 'Logout berhasil',
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  // ============================================================
  // UPDATE PROFIL
  // ============================================================
  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    required String namaLengkap,
    String? email,
  }) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.apiUpdateProfile}');
      
      final response = await http.post(
        url,
        headers: Constants.jsonHeaders,
        body: jsonEncode({
          'user_id': userId,
          'nama_lengkap': namaLengkap,
          'email': email ?? '',
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(Constants.prefUserNama, namaLengkap);
        }
        return data;
      } else {
        return {
          'success': false,
          'message': 'Gagal update profil',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
    
  }
  // ============================================================
// GET PROFILE
// ============================================================
static Future<Map<String, dynamic>> getProfile(int userId) async {
  try {
    final url = Uri.parse('${Constants.baseUrl}/get_profile.php?user_id=$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return data;
    } else {
      return {
        'success': false,
        'message': 'Gagal mengambil profil',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'message': 'Error: $e',
    };
  }
}
}
