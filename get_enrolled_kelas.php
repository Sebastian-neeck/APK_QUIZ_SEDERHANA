<?php
// get_enrolled_kelas.php - Ambil kelas yang diikuti siswa
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

$siswa_id = $_GET['siswa_id'] ?? $_POST['siswa_id'] ?? null;

if ($siswa_id === null) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa harus diisi'
    ]);
    exit;
}

// Query ambil kelas yang diikuti siswa
$query = "SELECT 
            c.id, 
            c.nama_kelas, 
            c.kode_akses, 
            c.deskripsi,
            c.guru_id,
            u.nama_lengkap as nama_guru,
            ce.joined_at,
            (SELECT COUNT(*) FROM quiz_attempts qa WHERE qa.siswa_id = ? AND qa.kelas_id = c.id) as jumlah_quiz
          FROM class_enrollments ce
          JOIN classes c ON ce.kelas_id = c.id
          JOIN users u ON c.guru_id = u.id
          WHERE ce.siswa_id = ?
          ORDER BY ce.joined_at DESC";

$stmt = $koneksi->prepare($query);
$stmt->bind_param("ii", $siswa_id, $siswa_id);
$stmt->execute();
$result = $stmt->get_result();

$kelas_array = [];
while ($row = $result->fetch_assoc()) {
    $kelas_array[] = $row;
}

echo json_encode([
    'success' => true,
    'message' => 'Data kelas berhasil diambil',
    'data' => $kelas_array
]);
exit;
?>