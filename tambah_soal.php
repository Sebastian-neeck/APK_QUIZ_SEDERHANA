<?php
// tambah_soal.php - API Tambah Soal per Kelas
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $pertanyaan = $_POST['pertanyaan'] ?? '';
    $opsi_a = $_POST['opsi_a'] ?? '';
    $opsi_b = $_POST['opsi_b'] ?? '';
    $opsi_c = $_POST['opsi_c'] ?? '';
    $opsi_d = $_POST['opsi_d'] ?? '';
    $jawaban_benar = $_POST['jawaban_benar'] ?? '';
    $kelas_id = $_POST['kelas_id'] ?? null;
    $guru_id = $_POST['guru_id'] ?? 0;
} else {
    $pertanyaan = $input['pertanyaan'] ?? '';
    $opsi_a = $input['opsi_a'] ?? '';
    $opsi_b = $input['opsi_b'] ?? '';
    $opsi_c = $input['opsi_c'] ?? '';
    $opsi_d = $input['opsi_d'] ?? '';
    $jawaban_benar = $input['jawaban_benar'] ?? '';
    $kelas_id = $input['kelas_id'] ?? null;
    $guru_id = $input['guru_id'] ?? 0;
}

// Validasi input
if (empty($pertanyaan) || empty($opsi_a) || empty($opsi_b) || 
    empty($opsi_c) || empty($opsi_d) || empty($jawaban_benar)) {
    sendResponse(false, 'Semua field harus diisi');
}

// Validasi jawaban benar harus a/b/c/d
if (!in_array(strtolower($jawaban_benar), ['a', 'b', 'c', 'd'])) {
    sendResponse(false, 'Jawaban benar harus a, b, c, atau d');
}

// 🔥 VALIDASI KELAS_ID HARUS DIISI
if (empty($kelas_id)) {
    sendResponse(false, 'Pilih kelas terlebih dahulu');
}

// Cek apakah guru ini valid
$query_cek_guru = "SELECT id FROM users WHERE id = ? AND role = 'guru'";
$stmt_cek = $koneksi->prepare($query_cek_guru);
$stmt_cek->bind_param("i", $guru_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows === 0) {
    sendResponse(false, 'Guru tidak valid');
}

// 🔥 CEK APAKAH KELAS MILIK GURU INI
$query_cek_kelas = "SELECT id FROM classes WHERE id = ? AND guru_id = ?";
$stmt_cek_kelas = $koneksi->prepare($query_cek_kelas);
$stmt_cek_kelas->bind_param("ii", $kelas_id, $guru_id);
$stmt_cek_kelas->execute();
$result_cek_kelas = $stmt_cek_kelas->get_result();

if ($result_cek_kelas->num_rows === 0) {
    sendResponse(false, 'Kelas tidak ditemukan atau bukan milik Anda');
}

// Insert soal ke database dengan kelas_id
$query = "INSERT INTO soal (pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, kelas_id) 
          VALUES (?, ?, ?, ?, ?, ?, ?)";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("ssssssi", $pertanyaan, $opsi_a, $opsi_b, $opsi_c, $opsi_d, $jawaban_benar, $kelas_id);

if ($stmt->execute()) {
    sendResponse(true, 'Soal berhasil ditambahkan ke kelas', ['id' => $koneksi->insert_id]);
} else {
    sendResponse(false, 'Gagal menambahkan soal: ' . $stmt->error);
}
?>