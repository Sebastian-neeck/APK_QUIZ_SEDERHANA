<?php
// get_leaderboard.php - Ambil data leaderboard per kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');

require_once 'config.php';

// Ambil parameter
$kelas_id = $_GET['kelas_id'] ?? $_POST['kelas_id'] ?? null;
$limit = $_GET['limit'] ?? $_POST['limit'] ?? 20;

// 🔥 VALIDASI: WAJIB ADA KELAS_ID
if ($kelas_id === null || $kelas_id === '') {
    echo json_encode([
        'success' => false,
        'message' => 'Pilih kelas terlebih dahulu'
    ]);
    exit;
}

// Cek apakah ada data quiz di kelas ini
$query_cek = "SELECT COUNT(*) as total FROM quiz_attempts WHERE kelas_id = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("i", $kelas_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();
$row_cek = $result_cek->fetch_assoc();

if ($row_cek['total'] == 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Belum ada siswa yang mengerjakan quiz di kelas ini'
    ]);
    exit;
}

// Query leaderboard per kelas
$query = "SELECT 
            u.id, 
            u.nama_lengkap, 
            u.username,
            u.nisn,
            MAX(qa.skor) as skor_tertinggi,
            AVG(qa.skor) as skor_rata_rata,
            COUNT(qa.id) as jumlah_attempt
          FROM quiz_attempts qa
          JOIN users u ON qa.siswa_id = u.id
          WHERE qa.kelas_id = ? AND u.role = 'siswa'
          GROUP BY u.id, u.nama_lengkap, u.username, u.nisn
          ORDER BY skor_tertinggi DESC, skor_rata_rata DESC
          LIMIT ?";

$stmt = $koneksi->prepare($query);
$stmt->bind_param("ii", $kelas_id, $limit);
$stmt->execute();
$result = $stmt->get_result();

$leaderboard = [];
$rank = 1;
while ($row = $result->fetch_assoc()) {
    $row['rank'] = $rank++;
    $row['skor_tertinggi'] = round($row['skor_tertinggi'], 0);
    $row['skor_rata_rata'] = round($row['skor_rata_rata'], 0);
    $leaderboard[] = $row;
}

if (count($leaderboard) === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Belum ada data leaderboard untuk kelas ini'
    ]);
    exit;
}

echo json_encode([
    'success' => true,
    'message' => 'Leaderboard berhasil diambil',
    'data' => $leaderboard
]);
exit;
?>