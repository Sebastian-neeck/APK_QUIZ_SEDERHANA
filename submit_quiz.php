<?php
// submit_quiz.php - Submit jawaban quiz
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

// Log untuk debugging
error_log("Submit Quiz Request: " . print_r($input, true));

if (!$input) {
    $siswa_id = $_POST['siswa_id'] ?? 0;
    $kelas_id = $_POST['kelas_id'] ?? 1;
    $jawaban = $_POST['jawaban'] ?? [];
} else {
    $siswa_id = $input['siswa_id'] ?? 0;
    $kelas_id = $input['kelas_id'] ?? 1;
    $jawaban = $input['jawaban'] ?? [];
}

// Validasi input
if (empty($siswa_id)) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa tidak ditemukan'
    ]);
    exit;
}

if (empty($jawaban) || !is_array($jawaban)) {
    echo json_encode([
        'success' => false,
        'message' => 'Tidak ada jawaban yang diberikan'
    ]);
    exit;
}

// Hitung skor
$benar = 0;
$total = count($jawaban);

foreach ($jawaban as $soal_id => $jawaban_siswa) {
    $query = "SELECT jawaban_benar FROM soal WHERE id = ?";
    $stmt = $koneksi->prepare($query);
    $stmt->bind_param("i", $soal_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($row = $result->fetch_assoc()) {
        if (strtolower(trim($jawaban_siswa)) === strtolower(trim($row['jawaban_benar']))) {
            $benar++;
        }
    }
}

$skor = round(($benar / $total) * 100, 0);

// Cek apakah sudah pernah submit sebelumnya (update atau insert)
$query_cek = "SELECT id FROM quiz_attempts WHERE siswa_id = ? AND kelas_id = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("ii", $siswa_id, $kelas_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

$detail_jawaban = json_encode($jawaban);

if ($result_cek->num_rows > 0) {
    // Update data yang sudah ada
    $query = "UPDATE quiz_attempts SET skor = ?, detail_jawaban = ? WHERE siswa_id = ? AND kelas_id = ?";
    $stmt = $koneksi->prepare($query);
    $stmt->bind_param("dsii", $skor, $detail_jawaban, $siswa_id, $kelas_id);
} else {
    // Insert data baru
    $query = "INSERT INTO quiz_attempts (siswa_id, kelas_id, skor, detail_jawaban) VALUES (?, ?, ?, ?)";
    $stmt = $koneksi->prepare($query);
    $stmt->bind_param("iids", $siswa_id, $kelas_id, $skor, $detail_jawaban);
}

if ($stmt->execute()) {
    echo json_encode([
        'success' => true,
        'message' => 'Quiz berhasil disubmit',
        'data' => [
            'skor' => $skor,
            'benar' => $benar,
            'total' => $total
        ]
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal menyimpan hasil quiz: ' . $stmt->error
    ]);
}
exit;
?>