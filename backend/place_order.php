<?php
ini_set('display_errors', 0);
header('Content-Type: application/json; charset=UTF-8');
require_once 'db_connect.php';
cors_headers();
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
set_exception_handler(function ($e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Server error: " . $e->getMessage()]);
    exit;
});
register_shutdown_function(function () {
    $err = error_get_last();
    if ($err && in_array($err['type'], [E_ERROR, E_PARSE, E_CORE_ERROR, E_COMPILE_ERROR])) {
        http_response_code(500);
        echo json_encode(["status" => "error", "message" => "PHP error: " . $err['message']]);
    }
});

function fail($msg, $code = 400) { http_response_code($code); echo json_encode(["status" => "error", "message" => $msg]); exit; }

$d = json_decode(file_get_contents("php://input"), true);
if (!$d) fail("No data received");

$name    = trim($d['customer_name'] ?? '');
$phone   = trim($d['phone'] ?? '');
$address = trim($d['address'] ?? '');
$notes   = trim($d['notes'] ?? '');
$payment = trim($d['payment_method'] ?? 'Cash on Delivery');
$userId  = (int)($d['user_id'] ?? 0);
$items   = $d['items'] ?? [];

if ($name === '' || $phone === '' || $address === '') fail("Name, phone and delivery address are required");
if (!is_array($items) || count($items) === 0) fail("Your cart is empty");

// Prices are re-read from the database — never trust totals sent by the app.
$subtotal = 0; $lines = [];
$q = $conn->prepare("SELECT item_name, price FROM menu_items WHERE item_id = ?");
foreach ($items as $it) {
    $id  = (int)($it['id'] ?? 0);
    $qty = max(1, min(50, (int)($it['quantity'] ?? 1)));
    $q->bind_param("i", $id);
    $q->execute();
    $row = $q->get_result()->fetch_assoc();
    if (!$row) fail("Item #$id no longer exists on the menu");
    $price = (float)$row['price'];
    $subtotal += $price * $qty;
    $lines[] = [$id, $row['item_name'], $price, $qty];
}
$deliveryFee = 150.00;                 // keep in sync with CartController.deliveryFee
$total = $subtotal + $deliveryFee;

$conn->begin_transaction();
try {
    $orderId = insert_row($conn, 'orders', [
        'user_id' => $userId,
        'customer_name' => $name,
        'phone' => $phone, 'customer_phone' => $phone,
        'address' => $address, 'delivery_address' => $address,
        'notes' => $notes,
        'payment_method' => $payment,
        'subtotal' => $subtotal,
        'delivery_fee' => $deliveryFee,
        'total' => $total, 'total_amount' => $total,
        'status' => 'Pending',
        'order_type' => 'delivery',
    ]);

    foreach ($lines as [$id, $n, $p, $qty]) {
        insert_row($conn, 'order_items', [
            'order_id' => $orderId,
            'item_id' => $id, 'menu_item_id' => $id,
            'item_name' => $n, 'name' => $n,
            'price' => $p, 'unit_price' => $p,
            'quantity' => $qty, 'qty' => $qty,
            'subtotal' => $p * $qty, 'line_total' => $p * $qty, 'total_price' => $p * $qty, 'total' => $p * $qty,
        ]);
    }
    $conn->commit();
    echo json_encode(["status" => "success", "message" => "Order placed", "order_id" => $orderId, "total" => $total]);
} catch (Throwable $e) {
    $conn->rollback();
    fail("Could not save order: " . $e->getMessage(), 500);
}
$conn->close();
?>
