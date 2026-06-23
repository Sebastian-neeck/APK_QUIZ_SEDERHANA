<?php
// config.php - File koneksi database

$host = 'localhost';
$username = 'root';
$password = ''; // Kosongkan jika default XAMPP
$database = 'db_quiz_keuangan';

// Buat koneksi
$koneksi = new mysqli($host, $username, $password, $database);

// Cek koneksi
if ($koneksi->connect_error) {
    die(json_encode([
        'success' => false,
        'message' => 'Koneksi database gagal: ' . $koneksi->connect_error
    ]));
}

// Set charset ke UTF-8
$koneksi->set_charset("utf8mb4");

// Fungsi helper untuk response JSON
function sendResponse($success, $message, $data = null) {
    $response = [
        'success' => $success,
        'message' => $message
    ];
    if ($data !== null) {
        $response['data'] = $data;
    }
    echo json_encode($response);
    exit;
}
?>