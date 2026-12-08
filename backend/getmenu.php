<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
header("Content-Type: application/json; charset=UTF-8");
require "db_connect.php";
cors_headers();

// SELECT * so this keeps working whether or not you have a `category` column.
$result = $conn->query("SELECT * FROM menu_items");
if (!$result) {
    echo json_encode(["success" => 0, "message" => "SQL Error: " . $conn->error]);
    exit();
}

// Used only when the table has no `category` column.
function guess_category($name, $desc) {
    $t = strtolower($name . ' ' . $desc);
    $map = [
        'Drinks'   => ['juice', 'soda', 'coke', 'pepsi', 'fanta', 'sprite', 'water', 'tea', 'coffee', 'smoothie', 'drink', 'shake'],
        'Desserts' => ['cake', 'chocolate', 'ice cream', 'brownie', 'cookie', 'dessert', 'pudding', 'donut'],
        'Burgers'  => ['burger', 'sandwich', 'wrap'],
        'Snacks'   => ['fries', 'chips', 'samosa', 'wings', 'nuggets', 'bhajia', 'salad', 'mandazi'],
        'Mains'    => ['chicken', 'pilau', 'rice', 'beef', 'pizza', 'pasta', 'ugali', 'steak', 'fish', 'biryani'],
    ];
    foreach ($map as $cat => $words) {
        foreach ($words as $w) if (strpos($t, $w) !== false) return $cat;
    }
    return 'Mains';
}

$items = [];
while ($row = $result->fetch_assoc()) {
    $name = $row['item_name'] ?? ($row['name'] ?? '');
    $desc = $row['description'] ?? '';
    $items[] = [
        "id"          => (int)($row['item_id'] ?? ($row['id'] ?? 0)),
        "name"        => $name,
        "description" => $desc,
        "price"       => (float)($row['price'] ?? 0),
        "image_url"   => full_image_url($row['image_url'] ?? ''),
        "rating"      => isset($row['rating']) ? (float)$row['rating'] : 4.5,
        "category"    => !empty($row['category']) ? $row['category'] : guess_category($name, $desc),
    ];
}

echo json_encode([
    "success" => 1,
    "message" => count($items) ? "Menu fetched successfully" : "No menu items found",
    "data"    => $items,
]);
$conn->close();
?>
