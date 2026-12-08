<?php
ini_set('display_errors', 0);
header('Content-Type: application/json; charset=UTF-8');
require_once 'db_connect.php';
cors_headers();
json_errors();

$uid = (int)($_GET['user_id'] ?? 0);
if ($uid <= 0) { echo json_encode(["success" => 1, "data" => []]); exit; }

$oc = table_columns($conn, 'orders');
$ic = table_columns($conn, 'order_items');
$idC   = pick_col($oc, ['order_id', 'id']);
$totC  = pick_col($oc, ['total', 'total_amount']);
$stC   = pick_col($oc, ['order_status', 'status']);
$dateC = pick_col($oc, ['created_at']);
$addrC = pick_col($oc, ['delivery_address', 'address']);
$phoneC= pick_col($oc, ['phone', 'customer_phone']);

$st = $conn->prepare("SELECT * FROM orders WHERE user_id = ? ORDER BY `$idC` DESC");
$st->bind_param("i", $uid);
$st->execute();
$res = $st->get_result();

$orders = []; $ids = [];
while ($r = $res->fetch_assoc()) {
    $oid = (int)$r[$idC];
    $ids[] = $oid;
    $orders[$oid] = [
        "id"         => $oid,
        "status"     => $stC ? (string)$r[$stC] : 'pending',
        "total"      => $totC ? (float)$r[$totC] : 0,
        "delivery_fee" => isset($r['delivery_fee']) ? (float)$r['delivery_fee'] : 0,
        "created_at" => $dateC ? $r[$dateC] : '',
        "address"    => $addrC ? $r[$addrC] : '',
        "phone"      => $phoneC ? $r[$phoneC] : '',
        "customer_name"  => $r['customer_name'] ?? '',
        "payment_method" => $r['payment_method'] ?? '',
        "items"      => [],
    ];
}

if ($ids) {
    // menu lookup for names / photos
    $menu = [];
    $m = $conn->query("SELECT * FROM menu_items");
    while ($r = $m->fetch_assoc()) $menu[(int)($r['item_id'] ?? $r['id'])] = $r;

    $iidC = pick_col($ic, ['item_id', 'menu_item_id']);
    $inmC = pick_col($ic, ['item_name', 'name']);
    $iprC = pick_col($ic, ['price', 'unit_price']);
    $iqyC = pick_col($ic, ['quantity', 'qty']);
    $oidC = pick_col($ic, ['order_id']);

    $in = implode(',', array_map('intval', $ids));
    $q = $conn->query("SELECT * FROM order_items WHERE `$oidC` IN ($in)");
    while ($r = $q->fetch_assoc()) {
        $mid  = $iidC ? (int)$r[$iidC] : 0;
        $menuRow = $menu[$mid] ?? [];
        $orders[(int)$r[$oidC]]['items'][] = [
            "id"        => $mid,
            "name"      => ($inmC ? $r[$inmC] : null) ?: ($menuRow['item_name'] ?? 'Item'),
            "price"     => $iprC ? (float)$r[$iprC] : (float)($menuRow['price'] ?? 0),
            "quantity"  => $iqyC ? (int)$r[$iqyC] : 1,
            "image_url" => full_image_url($menuRow['image_url'] ?? ''),
        ];
    }
}
echo json_encode(["success" => 1, "data" => array_values($orders)]);
$conn->close();
?>
