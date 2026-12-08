<?php
// Database connection (XAMPP defaults)
$host   = "localhost";
$user   = "root";
$pass   = "";
$dbname = "sizzle";

mysqli_report(MYSQLI_REPORT_OFF);
$conn = @new mysqli($host, $user, $pass, $dbname);
if ($conn->connect_error) {
    header('Content-Type: application/json');
    die(json_encode(["status" => "error", "success" => 0, "message" => "Database connection failed"]));
}
$conn->set_charset("utf8mb4");

/**
 * Build the public URL of this API folder from the incoming request, so image
 * links work from the Android emulator (10.0.2.2), a phone (LAN IP) or Chrome
 * (localhost) without editing anything.
 */
function api_base_url() {
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $host   = $_SERVER['HTTP_HOST'] ?? 'localhost';
    $dir    = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/');
    return "$scheme://$host$dir";
}

/** Turn whatever is stored in menu_items.image_url into a full, loadable URL. */
function full_image_url($stored) {
    $stored = trim((string)$stored);
    if ($stored === '') return '';
    // Already a full URL (e.g. saved by upload_image.php as http://localhost/...):
    // keep the path but swap in the host this request came from.
    if (preg_match('#^https?://#i', $stored)) {
        $path = parse_url($stored, PHP_URL_PATH) ?: '';
        $host = parse_url($stored, PHP_URL_HOST);
        if (in_array($host, ['localhost', '127.0.0.1', '10.0.2.2'], true)) {
            $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
            return $scheme . '://' . ($_SERVER['HTTP_HOST'] ?? 'localhost') . $path;
        }
        return $stored;
    }
    $stored = ltrim(str_replace('\\', '/', $stored), '/');
    // "burger.jpg" -> uploads/burger.jpg ; "uploads/burger.jpg" stays as is
    if (stripos($stored, 'uploads/') !== 0) $stored = 'uploads/' . $stored;
    return api_base_url() . '/' . rawurlencode_path($stored);
}

function rawurlencode_path($p) {
    return implode('/', array_map('rawurlencode', explode('/', $p)));
}

function cors_headers() {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') { http_response_code(200); exit(); }
}
/**
 * Inserts a row using only the columns that really exist in the table, and
 * reports clearly if a required column has no value. This lets the script work
 * with your existing `orders` / `order_items` tables whatever their column names.
 */
function insert_row($conn, $table, $values) {
    $cols = []; $vals = [];
    $res = $conn->query("SHOW COLUMNS FROM `$table`");
    while ($c = $res->fetch_assoc()) {
        $f = $c['Field'];
        if (array_key_exists($f, $values)) {
            $cols[] = "`$f`"; $vals[] = (string)$values[$f];
        } elseif ($c['Null'] === 'NO' && $c['Default'] === null && stripos($c['Extra'], 'auto_increment') === false
                  && stripos($c['Extra'], 'GENERATED') === false) {
            throw new Exception("Table `$table` has a required column `$f` that the app does not fill in. Tell the developer.");
        }
    }
    if (!$cols) throw new Exception("No matching columns in `$table`");
    $sql = "INSERT INTO `$table` (" . implode(',', $cols) . ") VALUES (" . implode(',', array_fill(0, count($cols), '?')) . ")";
    $st = $conn->prepare($sql);
    $st->bind_param(str_repeat('s', count($vals)), ...$vals);
    $st->execute();
    return $conn->insert_id;
}


function table_columns($conn, $table) {
    $out = [];
    $r = $conn->query("SHOW COLUMNS FROM `$table`");
    if ($r) while ($c = $r->fetch_assoc()) $out[] = $c['Field'];
    return $out;
}
function pick_col($cols, $candidates) {
    foreach ($candidates as $c) if (in_array($c, $cols, true)) return $c;
    return null;
}
/** Any uncaught PHP/SQL error becomes JSON the app can show. */
function json_errors() {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    set_exception_handler(function ($e) {
        http_response_code(500);
        echo json_encode(["status" => "error", "success" => 0, "message" => "Server error: " . $e->getMessage()]);
        exit;
    });
}
?>
