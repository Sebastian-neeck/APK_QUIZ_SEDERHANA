<?php
// get_soal_random.php - Ambil soal acak berdasarkan kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

// Ambil parameter
$kelas_id = $_GET['kelas_id'] ?? $_POST['kelas_id'] ?? null;
$limit = $_GET['limit'] ?? $_POST['limit'] ?? 10;

// 🔥 VALIDASI: Kelas ID WAJIB diisi
if ($kelas_id === null || $kelas_id === '') {
    echo json_encode([
        'success' => false,
        'message' => 'Pilih kelas terlebih dahulu'
    ]);
    exit;
}

// 🔥 AMBIL SOAL HANYA DARI KELAS YANG DIPILIH
$query = "SELECT id, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar 
          FROM soal 
          WHERE kelas_id = ? 
          ORDER BY RAND() 
          LIMIT ?";

$stmt = $koneksi->prepare($query);
$stmt->bind_param("ii", $kelas_id, $limit);
$stmt->execute();
$result = $stmt->get_result();

$soal_array = [];
while ($row = $result->fetch_assoc()) {
    $soal_array[] = $row;
}

if (count($soal_array) === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Belum ada soal untuk kelas ini'
    ]);
    exit;
}

echo json_encode([
    'success' => true,
    'message' => 'Soal berhasil diambil',
    'data' => $soal_array
]);
exit;
?>