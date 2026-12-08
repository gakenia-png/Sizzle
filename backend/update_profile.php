<?php
ini_set('display_errors', 0);
header('Content-Type: application/json; charset=UTF-8');
require_once 'db_connect.php';
cors_headers();
json_errors();

$d = json_decode(file_get_contents("php://input"), true);
$uid = (int)($d['user_id'] ?? 0);
if ($uid <= 0) { echo json_encode(["status" => "error", "message" => "Not logged in"]); exit; }

$cols = table_columns($conn, 'users');
$set = []; $vals = [];
foreach (['name', 'phone', 'address'] as $f) {
    if (isset($d[$f]) && in_array($f, $cols, true)) { $set[] = "`$f` = ?"; $vals[] = trim($d[$f]); }
}
if (!$set) {
    echo json_encode(["status" => "error", "message" => "The users table has no name/phone/address columns. Run setup_profile.sql first."]);
    exit;
}
$vals[] = $uid;
$st = $conn->prepare("UPDATE users SET " . implode(', ', $set) . " WHERE id = ?");
$st->bind_param(str_repeat('s', count($vals) - 1) . 'i', ...$vals);
$st->execute();
echo json_encode(["status" => "success", "message" => "Profile updated"]);
$conn->close();
?>
