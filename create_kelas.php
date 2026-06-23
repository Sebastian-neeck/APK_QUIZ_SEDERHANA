<?php
// create_kelas.php - Buat kelas baru
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Ambil data dari request
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    $nama_kelas = $_POST['nama_kelas'] ?? '';
    $deskripsi = $_POST['deskripsi'] ?? '';
    $guru_id = $_POST['guru_id'] ?? 0;
} else {
    $nama_kelas = $input['nama_kelas'] ?? '';
    $deskripsi = $input['deskripsi'] ?? '';
    $guru_id = $input['guru_id'] ?? 0;
}

// Validasi input
if (empty($nama_kelas) || empty($guru_id)) {
    echo json_encode([
        'success' => false,
        'message' => 'Nama kelas dan ID guru wajib diisi'
    ]);
    exit;
}

// Cek apakah guru valid
$query_cek = "SELECT id FROM users WHERE id = ? AND role = 'guru'";
$stmt_cek = $koneksi->prepare($query_cek);
$stmt_cek->bind_param("i", $guru_id);
$stmt_cek->execute();
$result_cek = $stmt_cek->get_result();

if ($result_cek->num_rows === 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Guru tidak valid'
    ]);
    exit;
}

// Generate kode akses unik (6 karakter)
function generateKodeAkses($length = 6) {
    $characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    $charactersLength = strlen($characters);
    $randomString = '';
    for ($i = 0; $i < $length; $i++) {
        $randomString .= $characters[rand(0, $charactersLength - 1)];
    }
    return $randomString;
}

// Cek apakah kode akses sudah digunakan
do {
    $kode_akses = generateKodeAkses();
    $query_cek_kode = "SELECT id FROM classes WHERE kode_akses = ?";
    $stmt_cek_kode = $koneksi->prepare($query_cek_kode);
    $stmt_cek_kode->bind_param("s", $kode_akses);
    $stmt_cek_kode->execute();
    $result_cek_kode = $stmt_cek_kode->get_result();
} while ($result_cek_kode->num_rows > 0);

// Insert kelas
$query = "INSERT INTO classes (nama_kelas, deskripsi, kode_akses, guru_id) 
          VALUES (?, ?, ?, ?)";
$stmt = $koneksi->prepare($query);
$stmt->bind_param("sssi", $nama_kelas, $deskripsi, $kode_akses, $guru_id);

if ($stmt->execute()) {
    $kelas_id = $koneksi->insert_id;
    
    echo json_encode([
        'success' => true,
        'message' => 'Kelas berhasil dibuat',
        'data' => [
            'id' => $kelas_id,
            'nama_kelas' => $nama_kelas,
            'deskripsi' => $deskripsi,
            'kode_akses' => $kode_akses,
            'guru_id' => $guru_id
        ]
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Gagal membuat kelas: ' . $stmt->error
    ]);
}
exit;
?>