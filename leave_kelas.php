<?php
// leave_kelas.php - Siswa keluar dari kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $siswa_id = $_POST['siswa_id'] ?? 0;
    $kelas_id = $_POST['kelas_id'] ?? 0;
} else {
    $siswa_id = $input['siswa_id'] ?? 0;
    $kelas_id = $input['kelas_id'] ?? 0;
}

if (empty($siswa_id) || empty($kelas_id)) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa dan ID kelas wajib diisi'
    ]);
    exit;
}

// Hapus enrollment
$query = "DELETE FROM class_enrollments WHERE siswa_id = ? AND kelas_id = ?";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("ii", $siswa_id, $kelas_id);

if ($stmt->execute() && $stmt->affected_rows > 0) {
    echo json_encode([
        'success' => true,
        'message' => 'Berhasil keluar dari kelas'
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal keluar dari kelas atau Anda tidak terdaftar'
    ]);
}
exit;
?>