<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');

include 'koneksi.php';

$user_id   = isset($_POST['user_id']) ? trim($_POST['user_id']) : '';
$fcm_token = isset($_POST['fcm_token']) ? trim($_POST['fcm_token']) : '';

if ($user_id === '' || $fcm_token === '') {
    echo json_encode(['success' => false, 'message' => 'user_id dan fcm_token wajib diisi']);
    exit;
}

$sql = "INSERT INTO tb_fcm_token (user_id, fcm_token)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE fcm_token = VALUES(fcm_token), updated_at = CURRENT_TIMESTAMP";

$stmt = $conn->prepare($sql);
$stmt->bind_param('ss', $user_id, $fcm_token);

if ($stmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Token FCM berhasil disimpan']);
} else {
    echo json_encode(['success' => false, 'message' => 'Gagal menyimpan token: ' . $conn->error]);
}

$stmt->close();
$conn->close();
?>
