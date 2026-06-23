<?php
// login.php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

// Jika tidak ada input JSON, coba dari POST biasa
if (!$input) {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
} else {
    $username = $input['username'] ?? '';
    $password = $input['password'] ?? '';
}

// Validasi input
if (empty($username) || empty($password)) {
    sendResponse(false, 'Username dan password harus diisi');
}

// Query ke database
$query = "SELECT id, username, nama_lengkap, password, role, nisn FROM users WHERE username = ? OR nisn = ?";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("ss", $username, $username);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    sendResponse(false, 'Username/NISN tidak ditemukan');
}

$user = $result->fetch_assoc();

// ============================================================
// 🔥 PERBAIKAN: Verifikasi password dengan password_verify()
// ============================================================
if (!password_verify($password, $user['password'])) {
    sendResponse(false, 'Password salah');
}

// Hapus password dari response
unset($user['password']);

sendResponse(true, 'Login berhasil', $user);
?>