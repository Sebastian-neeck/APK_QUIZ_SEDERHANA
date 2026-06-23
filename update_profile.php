<?php
// update_profile.php - Update profil user
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Handle preflight request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

// Jika tidak ada input JSON, coba dari POST biasa
if (!$input) {
    $user_id = $_POST['user_id'] ?? 0;
    $nama_lengkap = $_POST['nama_lengkap'] ?? '';
    $email = $_POST['email'] ?? '';
} else {
    $user_id = $input['user_id'] ?? 0;
    $nama_lengkap = $input['nama_lengkap'] ?? '';
    $email = $input['email'] ?? '';
}

// Validasi input
if (empty($user_id) || empty($nama_lengkap)) {
    echo json_encode([
        'success' => false,
        'message' => 'User ID dan Nama Lengkap wajib diisi'
    ]);
    exit;
}

// Cek apakah user ada
$query_cek = "SELECT id FROM users WHERE id = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("i", $user_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'User tidak ditemukan'
    ]);
    exit;
}

// Update profil
$query = "UPDATE users SET nama_lengkap = ?, email = ? WHERE id = ?";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("ssi", $nama_lengkap, $email, $user_id);

if ($stmt->execute()) {
    // Ambil data user yang sudah diupdate
    $query_user = "SELECT id, username, nama_lengkap, role, nisn, email, created_at 
                   FROM users WHERE id = ?";
    $stmt_user = $koneksi->prepare($query_user);
    $stmt_user->bind_param("i", $user_id);
    $stmt_user->execute();
    $result_user = $stmt_user->get_result();
    $user_data = $result_user->fetch_assoc();
    
    echo json_encode([
        'success' => true,
        'message' => 'Profil berhasil diupdate',
        'data' => $user_data
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal update profil: ' . $stmt->error
    ]);
}
exit;
?>