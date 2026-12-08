<?php
ini_set('display_errors', 0);
header('Content-Type: application/json; charset=UTF-8');
require_once 'db_connect.php';
cors_headers();
json_errors();

$uid = (int)($_GET['user_id'] ?? 0);
if ($uid <= 0) { echo json_encode(["status" => "error", "message" => "Not logged in"]); exit; }

$st = $conn->prepare("SELECT * FROM users WHERE id = ?");
$st->bind_param("i", $uid);
$st->execute();
$u = $st->get_result()->fetch_assoc();
if (!$u) { echo json_encode(["status" => "error", "message" => "User not found"]); exit; }

$name = $u['name'] ?? '';
$phone = $u['phone'] ?? '';
$address = $u['address'] ?? '';

// If the profile has no phone/address yet, reuse the details from the latest order.
if ($phone === '' || $address === '') {
    $oc = table_columns($conn, 'orders');
    $idC = pick_col($oc, ['order_id', 'id']);
    $pC = pick_col($oc, ['phone', 'customer_phone']);
    $aC = pick_col($oc, ['address', 'delivery_address']);
    $q = $conn->prepare("SELECT * FROM orders WHERE user_id = ? ORDER BY `$idC` DESC LIMIT 1");
    $q->bind_param("i", $uid);
    $q->execute();
    if ($o = $q->get_result()->fetch_assoc()) {
        if ($phone === ''   && $pC) $phone = $o[$pC] ?? '';
        if ($address === '' && $aC) $address = $o[$aC] ?? '';
        if ($name === '') $name = $o['customer_name'] ?? '';
    }
}
echo json_encode(["status" => "success", "data" => [
    "id" => (int)$u['id'], "email" => $u['email'] ?? '',
    "name" => $name, "phone" => $phone, "address" => $address,
]]);
$conn->close();
?>
