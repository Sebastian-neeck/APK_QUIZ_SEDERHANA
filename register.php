<?php
// register.php - API Registrasi User
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
    $nama_lengkap = $_POST['nama_lengkap'] ?? '';
    $role = $_POST['role'] ?? 'siswa';
    $nisn = $_POST['nisn'] ?? null;
} else {
    $username = $input['username'] ?? '';
    $password = $input['password'] ?? '';
    $nama_lengkap = $input['nama_lengkap'] ?? '';
    $role = $input['role'] ?? 'siswa';
    $nisn = $input['nisn'] ?? null;
}

// Validasi input
if (empty($username) || empty($password) || empty($nama_lengkap)) {
    sendResponse(false, 'Semua field wajib diisi');
}

// Validasi role
if (!in_array($role, ['guru', 'siswa'])) {
    sendResponse(false, 'Role tidak valid');
}

// Validasi NISN untuk siswa
if ($role == 'siswa' && empty($nisn)) {
    sendResponse(false, 'NISN wajib diisi untuk siswa');
}

// Validasi username unik
$query_cek = "SELECT id FROM users WHERE username = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("s", $username);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows > 0) {
    sendResponse(false, 'Username sudah digunakan');
}

// Cek NISN unik untuk siswa
if ($role == 'siswa' && !empty($nisn)) {
    $query_cek_nisn = "SELECT id FROM users WHERE nisn = ?";
    $stmt_cek_nisn = $koneksi->prepare($query_cek_nisn);
    $stmt_cek_nisn->bind_param("s", $nisn);
    $stmt_cek_nisn->execute();
    $result_cek_nisn = $stmt_cek_nisn->get_result();
    
    if ($result_cek_nisn->num_rows > 0) {
        sendResponse(false, 'NISN sudah digunakan');
    }
}

// ============================================================
// 🔥 Hash password untuk keamanan
// ============================================================
$hashed_password = password_hash($password, PASSWORD_DEFAULT);

// Insert user ke database
$query = "INSERT INTO users (username, password, nama_lengkap, role, nisn) 
          VALUES (?, ?, ?, ?, ?)";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("sssss", $username, $hashed_password, $nama_lengkap, $role, $nisn);

if ($stmt->execute()) {
    $user_id = $koneksi->insert_id;
    
    // Ambil data user yang baru dibuat
    $query_user = "SELECT id, username, nama_lengkap, role, nisn FROM users WHERE id = ?";
    $stmt_user = $koneksi->prepare($query_user);
    $stmt_user->bind_param("i", $user_id);
    $stmt_user->execute();
    $result_user = $stmt_user->get_result();
    $user_data = $result_user->fetch_assoc();
    
    sendResponse(true, 'Registrasi berhasil! Silakan login.', $user_data);
} else {
    sendResponse(false, 'Gagal registrasi: ' . $stmt->error);
}
?>