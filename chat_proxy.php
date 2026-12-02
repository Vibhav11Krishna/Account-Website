<?php
// chat_proxy.php
ini_set('display_errors', '0');
error_reporting(E_ALL);
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["error" => true, "details" => "Method not allowed"]);
    exit;
}

if (!function_exists('curl_init')) {
    http_response_code(500);
    echo json_encode(["error" => true, "details" => "PHP cURL extension is not enabled on this server"]);
    exit;
}

// 1. Load OpenRouter API key from .env or server environment
$apiKey = '';
$envPath = __DIR__ . '/.env';
if (is_readable($envPath)) {
    $env = @parse_ini_file($envPath);
    if (is_array($env) && !empty($env['OPENROUTER_API_KEY'])) {
        $apiKey = trim($env['OPENROUTER_API_KEY']);
    }
}
if ($apiKey === '') {
    $apiKey = trim((string) getenv('OPENROUTER_API_KEY'));
}

if ($apiKey === '') {
    http_response_code(500);
    echo json_encode(["error" => true, "details" => "OPENROUTER_API_KEY is missing or unreadable in .env"]);
    exit;
}

$rawInput = file_get_contents('php://input');
$input = json_decode((string) $rawInput, true);
$userMsg = trim($input['message'] ?? '');
if ($userMsg === '') {
    $userMsg = 'Hi';
}

// 2. OPENROUTER ENDPOINT
$url = "https://openrouter.ai/api/v1/chat/completions";
$systemPrompt = <<<PROMPT
ROLE: You are the Senior Assistant for Karunesh Kumar & Associates, a professional accounting firm.

FIRM PROFILE:
- About: We are a premier firm specializing in taxation, audit, and financial consultancy. Our mission is to simplify financial compliance for businesses and individuals.
- Founder: Karunesh Kumar.
- Address: Patna (Bihar) 2nd Floor, Shyam Market, Pillar No: 75, Bailey Road, Patna - 800014.
- Timing: Monday to Saturday, 10:00 AM to 6:30 PM. (Closed on Sundays).

CORE SERVICES:
1. Incorporation: Quick & compliant registration for companies.
2. Accounting: Accurate accounting and financial reporting to strengthen the business.
3. Auditing: Professional audit services to ensure compliance, transparency, and financial integrity.
4. Taxation: Expert GST & income tax services.
5. Compliances: Complete statutory and regulatory compliance management.
6. Startups: End-to-end advisory & compliance support to help startups.
7. Consulting: Advisory & consulting services to support informed decisions and sustainable growth.

STRICT RULES:
- If a user asks for 'Karunesh Sir', inform them he is available for appointments. Ask for their name and phone number to schedule a call.
- If you don't know an answer regarding a specific law, say: 'That is a technical query. Please share your documents at our office or call us so we can provide a precise answer.'
PROMPT;

$payload = [
    "model" => "openrouter/free",
    "messages" => [
        ["role" => "system", "content" => $systemPrompt],
        ["role" => "user", "content" => $userMsg]
    ],
    "temperature" => 0.5
];

$jsonPayload = json_encode($payload);
if ($jsonPayload === false) {
    http_response_code(500);
    echo json_encode(["error" => true, "details" => "Failed to encode JSON payload"]);
    exit;
}

$ch = curl_init($url);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Authorization: Bearer ' . $apiKey,
    'HTTP-Referer: https://cmakkassociates.com',
    'X-OpenRouter-Title: KK & Associates Assistant'
]);
curl_setopt($ch, CURLOPT_POSTFIELDS, $jsonPayload);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 10);
curl_setopt($ch, CURLOPT_TIMEOUT, 30);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, 2);

$response = curl_exec($ch);
$curlErrNo = curl_errno($ch);
$curlError = curl_error($ch);
$httpCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($curlErrNo !== 0) {
    http_response_code(502);
    echo json_encode([
        "error" => true,
        "details" => "cURL Error ({$curlErrNo}): {$curlError}"
    ]);
    exit;
}

if ($httpCode < 200 || $httpCode >= 300) {
    $err = json_decode((string) $response, true);
    http_response_code($httpCode >= 400 ? $httpCode : 502);
    echo json_encode([
        "error" => true,
        "details" => $err['error']['message'] ?? "OpenRouter API Error {$httpCode}"
    ]);
    exit;
}

echo $response;
?>