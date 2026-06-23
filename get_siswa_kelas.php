<?php
// get_siswa_kelas.php - Ambil daftar siswa di kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

$kelas_id = $_GET['kelas_id'] ?? $_POST['kelas_id'] ?? null;
$guru_id = $_GET['guru_id'] ?? $_POST['guru_id'] ?? null;

if ($kelas_id === null || $guru_id === null) {
    echo json_encode([
        'success' => false,
        'message' => 'ID kelas dan ID guru wajib diisi'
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

// Ambil daftar siswa di kelas
$query = "SELECT 
            u.id, 
            u.username, 
            u.nama_lengkap, 
            u.nisn,
            ce.joined_at,
            (SELECT COUNT(*) FROM quiz_attempts qa WHERE qa.siswa_id = u.id AND qa.kelas_id = ?) as jumlah_quiz,
            (SELECT MAX(skor) FROM quiz_attempts qa WHERE qa.siswa_id = u.id AND qa.kelas_id = ?) as skor_tertinggi
          FROM class_enrollments ce
          JOIN users u ON ce.siswa_id = u.id
          WHERE ce.kelas_id = ?
          ORDER BY u.nama_lengkap ASC";

$stmt = $koneksi->prepare($query);
$stmt->bind_param("iii", $kelas_id, $kelas_id, $kelas_id);
$stmt->execute();
$result = $stmt->get_result();

$siswa_array = [];
while ($row = $result->fetch_assoc()) {
    $siswa_array[] = $row;
}

echo json_encode([
    'success' => true,
    'message' => 'Data siswa berhasil diambil',
    'data' => $siswa_array
]);
exit;
?>