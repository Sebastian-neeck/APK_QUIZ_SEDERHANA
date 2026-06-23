<?php
// join_kelas.php - Siswa bergabung ke kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $siswa_id = $_POST['siswa_id'] ?? 0;
    $kode_akses = $_POST['kode_akses'] ?? '';
} else {
    $siswa_id = $input['siswa_id'] ?? 0;
    $kode_akses = $input['kode_akses'] ?? '';
}

// Validasi input
if (empty($siswa_id) || empty($kode_akses)) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa dan kode akses wajib diisi'
    ]);
    exit;
}

// Cek apakah siswa valid
$query_cek_siswa = "SELECT id, role FROM users WHERE id = ? AND role = 'siswa'";
$stmt_cek_siswa = $koneksi->prepare($query_cek_siswa);
$stmt_cek_siswa->bind_param("i", $siswa_id);
$stmt_cek_siswa->execute();
$result_cek_siswa = $stmt_cek_siswa->get_result();

if ($result_cek_siswa->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'ID siswa tidak valid'
    ]);
    exit;
}

// Cari kelas berdasarkan kode akses
$query_kelas = "SELECT id, nama_kelas, guru_id FROM classes WHERE kode_akses = ?";
$stmt_kelas = $koneksi->prepare($query_kelas);
$stmt_kelas->bind_param("s", $kode_akses);
$stmt_kelas->execute();
$result_kelas = $stmt_kelas->get_result();

if ($result_kelas->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Kode akses tidak valid'
    ]);
    exit;
}

$kelas = $result_kelas->fetch_assoc();
$kelas_id = $kelas['id'];

// Cek apakah siswa sudah terdaftar di kelas ini
$query_cek = "SELECT id FROM class_enrollments WHERE siswa_id = ? AND kelas_id = ?";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("ii", $siswa_id, $kelas_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows > 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Anda sudah terdaftar di kelas ini'
    ]);
    exit;
}

// Daftarkan siswa ke kelas
$query_enroll = "INSERT INTO class_enrollments (siswa_id, kelas_id) VALUES (?, ?)";
$stmt_enroll = $koneksi->prepare($query_enroll);
$stmt_enroll->bind_param("ii", $siswa_id, $kelas_id);

if ($stmt_enroll->execute()) {
    echo json_encode([
        'success' => true,
        'message' => 'Berhasil bergabung ke kelas!',
        'data' => [
            'kelas_id' => $kelas_id,
            'nama_kelas' => $kelas['nama_kelas'],
            'kode_akses' => $kode_akses
        ]
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal bergabung: ' . $stmt_enroll->error
    ]);
}
exit;
?>