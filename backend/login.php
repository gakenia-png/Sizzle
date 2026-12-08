<?php
header('Content-Type: application/json');
require_once 'db_connect.php';
cors_headers();

$data     = json_decode(file_get_contents("php://input"));
$email    = trim($data->email ?? '');
$password = $data->password ?? '';

if (!$data) { echo json_encode(["status" => "error", "message" => "No data received"]); exit; }

$stmt = $conn->prepare("SELECT id, email, password FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$row = $stmt->get_result()->fetch_assoc();

if (!$row) {
    echo json_encode(["status" => "error", "message" => "User does not exist"]);
} else {
    // Accepts hashed passwords (password_hash) and the existing plain-text ones.
    $ok = password_verify($password, $row['password']) || $password === $row['password'];
    echo $ok
        ? json_encode(["status" => "success", "message" => "Login successful", "user_id" => (int)$row['id'], "email" => $row['email']])
        : json_encode(["status" => "error", "message" => "Incorrect password"]);
}
$stmt->close();
$conn->close();
?>
