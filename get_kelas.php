<?php
// get_kelas.php - Ambil daftar kelas milik guru
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

$guru_id = $_GET['guru_id'] ?? $_POST['guru_id'] ?? null;

if ($guru_id === null) {
    echo json_encode([
        'success' => false,
        'message' => 'ID guru harus diisi'
    ]);
    exit;
}

// Query ambil kelas milik guru
$query = "SELECT c.*, 
          (SELECT COUNT(*) FROM class_enrollments ce WHERE ce.kelas_id = c.id) as jumlah_siswa
          FROM classes c 
          WHERE c.guru_id = ? 
          ORDER BY c.created_at DESC";

$stmt = $koneksi->prepare($query);
$stmt->bind_param("i", $guru_id);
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