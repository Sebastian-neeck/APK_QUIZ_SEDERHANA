<?php
// get_profile.php - Ambil data profil user
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

$user_id = $_GET['user_id'] ?? $_POST['user_id'] ?? null;

if ($user_id === null) {
    echo json_encode([
        'success' => false,
        'message' => 'User ID harus diisi'
    ]);
    exit;
}

// Query sederhana - ambil semua kolom yang diperlukan
$query = "SELECT id, username, nama_lengkap, role, nisn, email, created_at 
          FROM users 
          WHERE id = ?";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'User tidak ditemukan'
    ]);
    exit;
}

$user = $result->fetch_assoc();

// Pastikan email tidak null
if ($user['email'] === null) {
    $user['email'] = '';
}

echo json_encode([
    'success' => true,
    'message' => 'Profil berhasil diambil',
    'data' => $user
]);
exit;
?>