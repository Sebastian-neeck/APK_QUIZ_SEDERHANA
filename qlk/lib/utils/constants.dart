class Constants {
  // ============================================================
  // BASE URL API
  // ============================================================
  
  // IP komputer Anda: 192.168.1.20
  static const String baseUrl = 'http://192.168.1.20/flutter_api2';
  
  // Untuk emulator Android (aktifkan jika pakai emulator):
  // static const String baseUrl = 'http://10.0.2.2/flutter_api2';

  // ============================================================
  // API ENDPOINTS
  // ============================================================
  
  // ----- AUTHENTICATION -----
  static const String apiLogin = '/login.php';
  static const String apiRegister = '/register.php';
  static const String apiLogout = '/logout.php';
  
  // ----- MANAJEMEN USER -----
  static const String apiGetProfile = '/get_profile.php';
  static const String apiUpdateProfile = '/update_profile.php';
  static const String apiChangePassword = '/change_password.php';
  
  // ----- MANAJEMEN KELAS (GURU) -----
  static const String apiCreateKelas = '/create_kelas.php';     // ✅ SUDAH ADA
  static const String apiGetKelas = '/get_kelas.php';           // ✅ SUDAH ADA
  static const String apiGetKelasById = '/get_kelas_by_id.php';
  static const String apiUpdateKelas = '/update_kelas.php';
  static const String apiDeleteKelas = '/delete_kelas.php';     // ✅ SUDAH ADA
  static const String apiGetSiswaKelas = '/get_siswa_kelas.php';
  
  // ----- MANAJEMEN KELAS (SISWA) -----
  static const String apiJoinKelas = '/join_kelas.php';
  static const String apiGetEnrolledKelas = '/get_enrolled_kelas.php';
  static const String apiLeaveKelas = '/leave_kelas.php';
  
  // ----- MANAJEMEN SOAL (GURU) -----
  static const String apiTambahSoal = '/tambah_soal.php';
  static const String apiGetSoal = '/get_soal.php';
  static const String apiGetSoalById = '/get_soal_by_id.php';
  static const String apiUpdateSoal = '/update_soal.php';
  static const String apiDeleteSoal = '/delete_soal.php';
  static const String apiGetSoalRandom = '/get_soal_random.php';
  
  // ----- QUIZ / ATTEMPT (SISWA) -----
  static const String apiSubmitQuiz = '/submit_quiz.php';
  static const String apiGetQuizHistory = '/get_quiz_history.php';
  static const String apiGetQuizDetail = '/get_quiz_detail.php';
  
  // ----- LEADERBOARD -----
  static const String apiLeaderboard = '/get_leaderboard.php';
  static const String apiLeaderboardGlobal = '/get_leaderboard_global.php';

  // ============================================================
  // KONSTANTA LAINNYA
  // ============================================================
  
  // Jumlah soal per quiz
  static const int maxSoalPerQuiz = 10;
  
  // Default limit untuk pagination
  static const int defaultLimit = 10;
  
  // Kode akses kelas (panjang karakter)
  static const int kodeAksesLength = 6;
  
  // SharedPreferences Keys
  static const String prefUserId = 'user_id';
  static const String prefUserRole = 'user_role';
  static const String prefUserNama = 'user_nama';
  static const String prefUserUsername = 'user_username';
  static const String prefUserNisn = 'user_nisn';
  static const String prefUserEmail = 'user_email';
  
  // ============================================================
  // HTTP HEADERS
  // ============================================================
  static const Map<String, String> jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static const Map<String, String> formHeaders = {
    'Content-Type': 'application/x-www-form-urlencoded',
    'Accept': 'application/json',
  };
}