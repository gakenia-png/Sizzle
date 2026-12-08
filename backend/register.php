<?php
header('Content-Type: application/json');
require_once 'db_connect.php';
cors_headers();

$data     = json_decode(file_get_contents("php://input"));
$email    = trim($data->email ?? '');
$password = $data->password ?? '';
$name     = trim($data->name ?? '');

if ($email === '' || $password === '') {
    echo json_encode(["status" => "error", "message" => "Email and password cannot be empty"]);
    exit;
}

$check = $conn->prepare("SELECT id FROM users WHERE email = ?");
$check->bind_param("s", $email);
$check->execute();
$check->store_result();

if ($check->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "This email is already registered"]);
} else {
    // Stored as plain text to match your existing login data. login.php already
    // accepts password_hash() values, so you can switch to hashing later.
    try {
        $newId = insert_row($conn, 'users', ["email" => $email, "password" => $password, "name" => $name]);
        echo json_encode(["status" => "success", "message" => "Registration successful", "user_id" => (int)$newId]);
    } catch (Throwable $e) {
        echo json_encode(["status" => "error", "message" => "Registration failed: " . $e->getMessage()]);
    }
}
$check->close();
$conn->close();
?>
