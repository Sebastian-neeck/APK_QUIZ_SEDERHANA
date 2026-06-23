<?php
// keluar_siswa.php - Guru mengeluarkan siswa dari kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $siswa_id = $_POST['siswa_id'] ?? 0;
    $kelas_id = $_POST['kelas_id'] ?? 0;
    $guru_id = $_POST['guru_id'] ?? 0;
} else {
    $siswa_id = $input['siswa_id'] ?? 0;
    $kelas_id = $input['kelas_id'] ?? 0;
    $guru_id = $input['guru_id'] ?? 0;
}

if (empty($siswa_id) || empty($kelas_id) || empty($guru_id)) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa, ID kelas, dan ID guru wajib diisi'
    ]);
    exit;
}

// Cek apakah kelas milik guru ini
$query_cek = "SELECT id FROM classes WHERE id = ? AND guru_id = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("ii", $kelas_id, $guru_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Kelas tidak ditemukan atau bukan milik Anda'
    ]);
    exit;
}

// Hapus siswa dari kelas
$query = "DELETE FROM class_enrollments WHERE siswa_id = ? AND kelas_id = ?";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("ii", $siswa_id, $kelas_id);

if ($stmt->execute() && $stmt->affected_rows > 0) {
    echo json_encode([
        'success' => true,
        'message' => 'Siswa berhasil dikeluarkan dari kelas'
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal mengeluarkan siswa atau siswa tidak terdaftar'
    ]);
}
exit;
?>