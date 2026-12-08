<?php
header('Content-Type: application/json');
require_once 'db_connect.php';
cors_headers();

$flag = ['success' => 0, 'data' => []];
$user_id = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

if ($user_id > 0) {
    $stmt = $conn->prepare("SELECT * FROM orders WHERE user_id = ? ORDER BY 1 DESC");
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $res = $stmt->get_result();
} else {
    $res = $conn->query("SELECT * FROM orders ORDER BY 1 DESC");
}
if ($res) {
    $flag['success'] = 1;
    while ($row = $res->fetch_assoc()) $flag['data'][] = $row;
} else {
    $flag['message'] = $conn->error;
}
echo json_encode($flag);
$conn->close();
?>
