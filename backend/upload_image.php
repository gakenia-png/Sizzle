<?php
header('Content-Type: application/json');
require_once 'db_connect.php';
cors_headers();

if (!isset($_FILES['image'])) {
    echo json_encode(["status" => "error", "message" => "No image found"]); exit;
}
$file = $_FILES['image'];
if ($file['error'] !== 0) {
    echo json_encode(["status" => "error", "message" => "There was an error uploading your file"]); exit;
}

$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
if (!in_array($ext, ['jpg', 'jpeg', 'png', 'gif', 'webp'], true)) {
    echo json_encode(["status" => "error", "message" => "Only jpg, png, gif or webp images are allowed"]); exit;
}

$dir = __DIR__ . '/uploads/';
if (!is_dir($dir)) mkdir($dir, 0777, true);

$newName = uniqid('', true) . '.' . $ext;
if (move_uploaded_file($file['tmp_name'], $dir . $newName)) {
    echo json_encode([
        "status"    => "success",
        "message"   => "Upload successful",
        "image_url" => api_base_url() . "/uploads/" . $newName,   // full URL
        "path"      => "uploads/" . $newName,                      // store THIS in menu_items.image_url
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to move file"]);
}
?>
