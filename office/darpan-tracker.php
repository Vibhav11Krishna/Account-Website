<?php
session_start();
include('../db.php');

if (!isset($_SESSION['user']) || $_SESSION['user']['role'] != 'admin') {
    header("Location: ../Register.php");
    exit();
}

$adminName = $_SESSION['user']['name'] ?? 'Admin Executive';
$lookupId = isset($_SESSION['user']['id']) ? (int)$_SESSION['user']['id'] : 0;
$lookupIdent = trim((string)($_SESSION['user']['identifier'] ?? ($_SESSION['user']['email'] ?? '')));

$certUploadDir = __DIR__ . '/../uploads/certificates/darpan/';
$certWebBase = '../uploads/certificates/darpan/';

if (isset($conn) && $conn instanceof mysqli) {
    if ($lookupId > 0) {
        $stmtAdmin = $conn->prepare("SELECT `name` FROM `users` WHERE `id` = ? LIMIT 1");
        if ($stmtAdmin) {
            $stmtAdmin->bind_param("i", $lookupId);
            $stmtAdmin->execute();
            $resAdmin = $stmtAdmin->get_result();
            $rowAdmin = $resAdmin->fetch_assoc();
            if ($rowAdmin && !empty($rowAdmin['name'])) {
                $adminName = $rowAdmin['name'];
            }
            $stmtAdmin->close();
        }
    } elseif ($lookupIdent !== '') {
        $stmtAdmin = $conn->prepare("SELECT `name` FROM `users` WHERE `identifier` = ? LIMIT 1");
        if ($stmtAdmin) {
            $stmtAdmin->bind_param("s", $lookupIdent);
            $stmtAdmin->execute();
            $resAdmin = $stmtAdmin->get_result();
            $rowAdmin = $resAdmin->fetch_assoc();
            if ($rowAdmin && !empty($rowAdmin['name'])) {
                $adminName = $rowAdmin['name'];
            }
            $stmtAdmin->close();
        }
    }

    $conn->query("CREATE TABLE IF NOT EXISTS `darpan_clients` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `org_name` VARCHAR(255) NOT NULL,
        `pan` VARCHAR(20) DEFAULT '',
        `mobile` VARCHAR(25) DEFAULT '',
        `email` VARCHAR(150) DEFAULT '',
        `portal_user_id` VARCHAR(100) DEFAULT '',
        `portal_password` VARCHAR(255) DEFAULT '',
        `reg_no` VARCHAR(100) DEFAULT '',
        `certificate_file` VARCHAR(255) DEFAULT NULL,
        `remarks` TEXT DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_org_name` (`org_name`),
        KEY `idx_pan` (`pan`),
        KEY `idx_reg_no` (`reg_no`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");

    // Ensure certificate_file exists on pre-existing tables
    $colCheck = $conn->query("SHOW COLUMNS FROM `darpan_clients` LIKE 'certificate_file'");
    if ($colCheck && $colCheck->num_rows === 0) {
        $conn->query("ALTER TABLE `darpan_clients` ADD COLUMN `certificate_file` VARCHAR(255) DEFAULT NULL AFTER `reg_no`");
    }
    if ($colCheck) {
        $colCheck->free();
    }
}
$initials = strtoupper(substr(trim((string)$adminName), 0, 1) ?: 'A');

$flashMsg = '';
$flashType = 'success';

function normalizeHeaderKey($h) {
    $h = strtolower(trim((string)$h));
    $h = preg_replace('/^\xEF\xBB\xBF/', '', $h);
    return preg_replace('/[^a-z0-9]/', '', $h);
}

function uploadDarpanCertificate($fieldName, $targetDir, &$errorMsg) {
    $errorMsg = '';
    if (!isset($_FILES[$fieldName]) || ($_FILES[$fieldName]['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
        return null;
    }

    $file = $_FILES[$fieldName];
    if (($file['error'] ?? UPLOAD_ERR_OK) !== UPLOAD_ERR_OK) {
        $errorMsg = 'Certificate upload failed.';
        return false;
    }

    $maxBytes = 5 * 1024 * 1024; // 5 MB
    if (($file['size'] ?? 0) > $maxBytes) {
        $errorMsg = 'Certificate file must be 5 MB or smaller.';
        return false;
    }

    $ext = strtolower(pathinfo((string)($file['name'] ?? ''), PATHINFO_EXTENSION));
    $allowed = ['pdf', 'jpg', 'jpeg', 'png', 'webp'];
    if (!in_array($ext, $allowed, true)) {
        $errorMsg = 'Only PDF, JPG, JPEG, PNG, or WEBP certificates are allowed.';
        return false;
    }

    if (!is_dir($targetDir) && !mkdir($targetDir, 0755, true) && !is_dir($targetDir)) {
        $errorMsg = 'Unable to create certificate upload directory.';
        return false;
    }

    $safeName = 'darpan_' . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
    $destPath = rtrim($targetDir, '/\\') . DIRECTORY_SEPARATOR . $safeName;

    if (!move_uploaded_file($file['tmp_name'], $destPath)) {
        $errorMsg = 'Failed to save uploaded certificate.';
        return false;
    }

    return $safeName;
}

// Import CSV Rows into darpan_clients (all in one flat table)
if (isset($_POST['import_csv']) && isset($_FILES['csv_file'])) {
    $fileErr = $_FILES['csv_file']['error'] ?? UPLOAD_ERR_NO_FILE;
    $tmpPath = $_FILES['csv_file']['tmp_name'] ?? '';
    $origName = strtolower((string)($_FILES['csv_file']['name'] ?? ''));

    if ($fileErr === UPLOAD_ERR_OK && is_uploaded_file($tmpPath) && pathinfo($origName, PATHINFO_EXTENSION) === 'csv') {
        $handle = fopen($tmpPath, 'r');
        if ($handle !== false) {
            $headerMap = null;
            $importedCount = 0;
            $skippedCount = 0;

            $stmtIns = $conn->prepare("INSERT INTO `darpan_clients` (`org_name`, `pan`, `mobile`, `email`, `portal_user_id`, `portal_password`, `reg_no`, `remarks`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");

            while (($row = fgetcsv($handle, 0, ',')) !== false) {
                if (count($row) === 1 && trim((string)$row[0]) === '') {
                    continue;
                }
                $nonEmpty = array_filter($row, function ($v) { return trim((string)$v) !== ''; });
                if (empty($nonEmpty)) {
                    continue;
                }

                if ($headerMap === null) {
                    $tempMap = [];
                    foreach ($row as $colIdx => $colName) {
                        $key = normalizeHeaderKey($colName);
                        if (in_array($key, ['name', 'orgname', 'organizationname', 'trustname', 'clientname'], true)) {
                            $tempMap['name'] = $colIdx;
                        } elseif ($key === 'pan') {
                            $tempMap['pan'] = $colIdx;
                        } elseif (in_array($key, ['mob', 'mobile', 'mobileno', 'phone', 'contact'], true)) {
                            $tempMap['mobile'] = $colIdx;
                        } elseif (in_array($key, ['emailid', 'email', 'mail'], true)) {
                            $tempMap['email'] = $colIdx;
                        } elseif (in_array($key, ['userid', 'user', 'portaluserid', 'loginid'], true)) {
                            $tempMap['user_id'] = $colIdx;
                        } elseif (in_array($key, ['password', 'pass', 'portalpassword'], true)) {
                            $tempMap['password'] = $colIdx;
                        } elseif (in_array($key, ['regno', 'registrationno', 'regnumber', 'darpanregno'], true)) {
                            $tempMap['reg_no'] = $colIdx;
                        } elseif (in_array($key, ['remarks', 'remark', 'note', 'notes'], true)) {
                            $tempMap['remarks'] = $colIdx;
                        }
                    }

                    if (isset($tempMap['name'])) {
                        $headerMap = $tempMap;
                        continue;
                    }
                    $headerMap = [
                        'name' => 1,
                        'pan' => 2,
                        'mobile' => 3,
                        'email' => 4,
                        'user_id' => 5,
                        'password' => 6,
                        'reg_no' => 7
                    ];
                }

                $orgName = trim((string)($row[$headerMap['name']] ?? ''));
                if ($orgName === '') {
                    $skippedCount++;
                    continue;
                }

                $pan = strtoupper(trim((string)($row[$headerMap['pan']] ?? '')));
                $mobile = trim((string)($row[$headerMap['mobile']] ?? ''));
                $email = trim((string)($row[$headerMap['email']] ?? ''));
                $portalUserId = trim((string)($row[$headerMap['user_id']] ?? ''));
                $portalPassword = trim((string)($row[$headerMap['password']] ?? ''));
                $regNo = trim((string)($row[$headerMap['reg_no']] ?? ''));
                $remarks = isset($headerMap['remarks']) ? trim((string)($row[$headerMap['remarks']] ?? '')) : '';

                if ($stmtIns) {
                    $stmtIns->bind_param("ssssssss", $orgName, $pan, $mobile, $email, $portalUserId, $portalPassword, $regNo, $remarks);
                    if ($stmtIns->execute()) {
                        $importedCount++;
                    } else {
                        $skippedCount++;
                    }
                }
            }

            if ($stmtIns) {
                $stmtIns->close();
            }
            fclose($handle);

            $flashMsg = "Imported {$importedCount} Darpan record(s)" . ($skippedCount > 0 ? " ({$skippedCount} blank/skipped)." : ".");
            $flashType = "success";
        }
    } else {
        $flashMsg = "Please choose a valid .csv file to import.";
        $flashType = "error";
    }
}

// Add or Update Darpan Client
if (isset($_POST['save_darpan_client'])) {
    $id = isset($_POST['id']) ? (int)$_POST['id'] : 0;
    $org_name = trim((string)($_POST['org_name'] ?? ''));
    $pan = strtoupper(trim((string)($_POST['pan'] ?? '')));
    $mobile = trim((string)($_POST['mobile'] ?? ''));
    $email = trim((string)($_POST['email'] ?? ''));
    $portal_user_id = trim((string)($_POST['portal_user_id'] ?? ''));
    $portal_password = trim((string)($_POST['portal_password'] ?? ''));
    $reg_no = trim((string)($_POST['reg_no'] ?? ''));
    $remarks = trim((string)($_POST['remarks'] ?? ''));
    $existingCert = trim((string)($_POST['existing_certificate'] ?? ''));
    $removeCert = !empty($_POST['remove_certificate']);

    $uploadError = '';
    $uploadedCert = uploadDarpanCertificate('certificate_file', $certUploadDir, $uploadError);

    if ($uploadError !== '') {
        $flashMsg = $uploadError;
        $flashType = 'error';
    } elseif ($org_name !== '') {
        if ($uploadedCert !== null) {
            $certificate_file = $uploadedCert;
            if ($existingCert !== '') {
                $oldPath = $certUploadDir . basename($existingCert);
                if (is_file($oldPath)) {
                    @unlink($oldPath);
                }
            }
        } elseif ($removeCert) {
            $certificate_file = null;
            if ($existingCert !== '') {
                $oldPath = $certUploadDir . basename($existingCert);
                if (is_file($oldPath)) {
                    @unlink($oldPath);
                }
            }
        } else {
            $certificate_file = ($existingCert !== '') ? basename($existingCert) : null;
        }

        if ($id > 0) {
            $stmt = $conn->prepare("UPDATE `darpan_clients` SET `org_name` = ?, `pan` = ?, `mobile` = ?, `email` = ?, `portal_user_id` = ?, `portal_password` = ?, `reg_no` = ?, `certificate_file` = ?, `remarks` = ? WHERE `id` = ?");
            if ($stmt) {
                $stmt->bind_param("sssssssssi", $org_name, $pan, $mobile, $email, $portal_user_id, $portal_password, $reg_no, $certificate_file, $remarks, $id);
                $stmt->execute();
                $stmt->close();
            }
        } else {
            $stmt = $conn->prepare("INSERT INTO `darpan_clients` (`org_name`, `pan`, `mobile`, `email`, `portal_user_id`, `portal_password`, `reg_no`, `certificate_file`, `remarks`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            if ($stmt) {
                $stmt->bind_param("sssssssss", $org_name, $pan, $mobile, $email, $portal_user_id, $portal_password, $reg_no, $certificate_file, $remarks);
                $stmt->execute();
                $stmt->close();
            }
        }
        header("Location: darpan-tracker.php");
        exit();
    }
}

// Delete Darpan Client
if (isset($_GET['delete'])) {
    $delId = (int)$_GET['delete'];
    if ($delId > 0) {
        $stmtGet = $conn->prepare("SELECT `certificate_file` FROM `darpan_clients` WHERE `id` = ? LIMIT 1");
        $certToDelete = '';
        if ($stmtGet) {
            $stmtGet->bind_param("i", $delId);
            $stmtGet->execute();
            $resGet = $stmtGet->get_result();
            if ($rowGet = $resGet->fetch_assoc()) {
                $certToDelete = (string)($rowGet['certificate_file'] ?? '');
            }
            $stmtGet->close();
        }

        $stmtDel = $conn->prepare("DELETE FROM `darpan_clients` WHERE `id` = ?");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            if ($stmtDel->execute() && $certToDelete !== '') {
                $filePath = $certUploadDir . basename($certToDelete);
                if (is_file($filePath)) {
                    @unlink($filePath);
                }
            }
            $stmtDel->close();
        }
    }
    header("Location: darpan-tracker.php");
    exit();
}

$records = [];
$listAll = [];
$listRegNo = [];
$listCreds = [];
$listPan = [];
$listCert = [];

if (isset($conn) && $conn instanceof mysqli) {
    $res = $conn->query("SELECT * FROM `darpan_clients` ORDER BY `id` ASC");
    if ($res) {
        while ($row = $res->fetch_assoc()) {
            $records[] = $row;
            $listAll[] = $row;
            if (trim((string)($row['reg_no'] ?? '')) !== '') $listRegNo[] = $row;
            if (trim((string)($row['portal_user_id'] ?? '')) !== '' || trim((string)($row['portal_password'] ?? '')) !== '') $listCreds[] = $row;
            if (trim((string)($row['pan'] ?? '')) !== '') $listPan[] = $row;
            if (trim((string)($row['certificate_file'] ?? '')) !== '') $listCert[] = $row;
        }
        $res->free();
    }
}

$totalClients = count($listAll);
$withRegNo = count($listRegNo);
$withCreds = count($listCreds);
$withPan = count($listPan);
$withCert = count($listCert);
?>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Darpan Clients | KKA Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --navy-dark: #051b34;
            --navy: #0b3c74;
            --navy-light: #155297;
            --orange: #ff8c00;
            --sidebar-bg: #062241;
            --sidebar-hover: rgba(255, 255, 255, 0.06);
            --bg: #f3f6fc;
            --card-bg: #ffffff;
            --text-main: #0f172a;
            --text-muted: #64748b;
            --danger: #ef4444;
            --danger-bg: #fef2f2;
            --success: #10b981;
            --border: #e2e8f0;
            --shadow-sm: 0 2px 8px rgba(11, 60, 116, 0.04);
            --shadow-md: 0 10px 25px -5px rgba(11, 60, 116, 0.08);
            --shadow-lg: 0 20px 30px -10px rgba(11, 60, 116, 0.12);
        }

        * {
            box-sizing: border-box;
        }

        body {
            display: flex;
            margin: 0;
            background: var(--bg);
            font-family: 'Plus Jakarta Sans', sans-serif;
            color: var(--text-main);
            min-height: 100vh;
        }

        .sidebar {
            width: 280px;
            background: var(--sidebar-bg);
            color: white;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            padding: 24px 18px;
            display: flex;
            flex-direction: column;
            border-right: 3px solid var(--orange);
            overflow-y: auto;
            scrollbar-width: thin;
            scrollbar-color: var(--orange) rgba(255, 255, 255, 0.06);
            z-index: 100;
        }

        .sidebar::-webkit-scrollbar {
            width: 6px;
        }

        .sidebar::-webkit-scrollbar-track {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 999px;
        }

        .sidebar::-webkit-scrollbar-thumb {
            background: linear-gradient(180deg, #ff9d2e, var(--orange));
            border-radius: 999px;
        }

        .sidebar::-webkit-scrollbar-thumb:hover {
            background: #ff7b00;
        }

        .brand-header {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 0 8px 20px 8px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            margin-bottom: 20px;
        }

        .brand-logo {
            width: 38px;
            height: 38px;
            background: linear-gradient(135deg, var(--orange), #d97706);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 18px;
            flex-shrink: 0;
        }

        .brand-header h2 {
            font-size: 15px;
            color: #ffffff;
            margin: 0;
            font-weight: 700;
            line-height: 1.3;
        }

        .sidebar-profile {
            background: rgba(255, 255, 255, 0.04);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 14px;
            padding: 12px 14px;
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 20px;
        }

        .profile-avatar-wrapper {
            position: relative;
            flex-shrink: 0;
        }

        .sidebar-avatar {
            width: 42px;
            height: 42px;
            border-radius: 12px;
            background: linear-gradient(135deg, var(--navy-light), var(--navy));
            border: 2px solid var(--orange);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 18px;
            font-weight: 700;
        }

        .online-status {
            width: 10px;
            height: 10px;
            background: var(--success);
            border: 2px solid var(--sidebar-bg);
            border-radius: 50%;
            position: absolute;
            bottom: -2px;
            right: -2px;
        }

        .profile-info {
            min-width: 0;
        }

        .profile-info strong {
            display: block;
            font-size: 13px;
            color: #ffffff;
            font-weight: 600;
            white-space: nowrap;
        }

        .profile-info span {
            display: block;
            font-size: 10.5px;
            color: var(--orange);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            white-space: nowrap;
        }

        .sidebar-nav-title {
            font-size: 10px;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: rgba(255, 255, 255, 0.4);
            margin: 10px 0 8px 10px;
            font-weight: 700;
        }

        .sidebar a {
            color: rgba(255, 255, 255, 0.75);
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 14px;
            margin-bottom: 4px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 500;
            transition: all 0.2s;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background: var(--sidebar-hover);
            color: white;
            border-left: 3px solid var(--orange);
            padding-left: 17px;
        }

        .sidebar a.active {
            background: rgba(255, 140, 0, 0.12);
            color: #ffffff;
            font-weight: 600;
        }

        .dropdown-content {
            display: none;
            background: rgba(255, 140, 0, 0.08);
            margin: 2px 0 6px 10px;
            border-radius: 10px;
            padding: 4px 0;
            border-left: 2px solid var(--orange);
        }

        .dropdown-content a {
            padding: 9px 14px;
            font-size: 12.5px;
            margin-bottom: 0;
            border-radius: 0;
        }

        .dropdown-content a:hover,
        .dropdown-content a.active {
            border-left: none;
            background: rgba(255, 140, 0, 0.16);
            color: var(--orange);
            padding-left: 14px;
        }

        .show-menu {
            display: block !important;
        }

        .rotate-chevron {
            transform: rotate(180deg);
        }

        .main {
            margin-left: 280px;
            padding: 0;
            width: calc(100% - 280px);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        .admin-top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(12px);
            padding: 14px 40px;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 90;
            box-shadow: var(--shadow-sm);
            gap: 16px;
        }

        .brand-section h1 {
            margin: 0;
            font-size: 20px;
            color: var(--text-main);
            font-weight: 800;
        }

        .welcome-text {
            font-size: 12.5px;
            color: var(--text-muted);
            margin-top: 1px;
            font-weight: 500;
        }

        .header-right-group {
            display: flex;
            align-items: center;
            gap: 14px;
            flex-shrink: 0;
        }

        .header-clock {
            display: flex;
            align-items: center;
            gap: 10px;
            background: #ffffff;
            padding: 7px 14px;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
        }

        .clock-icon i {
            color: var(--orange);
            font-size: 15px;
        }

        .clock-display {
            display: flex;
            flex-direction: column;
        }

        .clock-display span {
            font-size: 9px;
            text-transform: uppercase;
            color: var(--text-muted);
            font-weight: 700;
        }

        .clock-display strong {
            font-size: 12px;
            color: var(--text-main);
            font-weight: 700;
        }

        .header-user-pill {
            display: flex;
            align-items: center;
            gap: 10px;
            background: #ffffff;
            padding: 5px 6px 5px 12px;
            border-radius: 30px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
        }

        .header-user-name {
            font-size: 12.5px;
            font-weight: 700;
            color: var(--navy);
        }

        .header-logout-icon {
            width: 30px;
            height: 30px;
            border-radius: 50%;
            background: var(--danger-bg);
            color: var(--danger);
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            font-size: 12.5px;
            transition: all 0.2s;
        }

        .header-logout-icon:hover {
            background: var(--danger);
            color: white;
        }

        .content-body {
            padding: 32px 40px;
            flex: 1;
            width: 100%;
        }

        /* Clickable Top Summary Boxes */
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 18px;
            margin-bottom: 24px;
        }

        .summary-card {
            background: var(--card-bg);
            border: 1px solid var(--border);
            border-radius: 18px;
            padding: 20px;
            box-shadow: var(--shadow-sm);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
            cursor: pointer;
            transition: all 0.2s;
        }

        .summary-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
            border-color: var(--orange);
        }

        .summary-label {
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            color: var(--text-muted);
            letter-spacing: 0.5px;
        }

        .summary-value {
            font-size: 26px;
            font-weight: 800;
            color: var(--navy);
            margin-top: 4px;
        }

        .summary-sub {
            font-size: 11px;
            color: var(--navy-light);
            font-weight: 600;
            margin-top: 4px;
        }

        .summary-icon {
            width: 46px;
            height: 46px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            flex-shrink: 0;
        }

        .flash-banner {
            padding: 12px 18px;
            border-radius: 12px;
            margin-bottom: 18px;
            font-size: 13px;
            font-weight: 600;
            border: 1px solid transparent;
        }

        .flash-success {
            background: #dcfce7;
            color: #166534;
            border-color: #86efac;
        }

        .flash-error {
            background: #fee2e2;
            color: #991b1b;
            border-color: #fca5a5;
        }

        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }

        #darpanSearch {
            width: 100%;
            max-width: 420px;
            padding: 11px 16px;
            border-radius: 12px;
            border: 1.5px solid var(--border);
            font-family: inherit;
            font-size: 13.5px;
            background: var(--card-bg);
            outline: none;
            box-shadow: var(--shadow-sm);
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        #darpanSearch:focus {
            border-color: var(--navy);
            box-shadow: 0 0 0 3px rgba(11, 60, 116, 0.08);
        }

        .toolbar-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .btn-primary {
            padding: 11px 18px;
            background: linear-gradient(135deg, var(--navy), var(--navy-light));
            color: #fff;
            border: none;
            border-radius: 10px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: var(--shadow-sm);
            transition: transform 0.15s, box-shadow 0.2s;
        }

        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: var(--shadow-md);
        }

        .btn-secondary {
            padding: 11px 16px;
            background: #ffffff;
            color: var(--navy);
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: var(--shadow-sm);
            transition: all 0.15s;
        }

        .btn-secondary:hover {
            border-color: var(--orange);
            color: var(--orange);
        }

        /* Upgraded Data Table */
        .table-wrap {
            background: var(--card-bg);
            border-radius: 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-md);
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            min-width: 1060px;
        }

        .data-table th {
            padding: 15px 16px;
            background: linear-gradient(180deg, var(--navy-dark), var(--navy));
            color: #ffffff;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.7px;
            text-align: left;
            border-bottom: 2.5px solid var(--orange);
            position: sticky;
            top: 0;
            z-index: 5;
            white-space: nowrap;
        }

        .data-table td {
            padding: 14px 16px;
            border-bottom: 1px solid #eef2f7;
            font-size: 13px;
            vertical-align: middle;
            transition: background-color 0.15s ease;
        }

        .data-table tbody tr.clickable-row {
            cursor: pointer;
        }

        .data-table tbody tr.clickable-row:nth-child(even) td {
            background: #fafcff;
        }

        .data-table tbody tr.clickable-row:hover td {
            background: #fff7ed;
        }

        .data-table tbody tr.clickable-row:hover td:first-child {
            box-shadow: inset 3px 0 0 var(--orange);
        }

        .data-table tbody tr:last-child td {
            border-bottom: none;
        }

        .sn-pill {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 26px;
            height: 26px;
            padding: 0 7px;
            border-radius: 8px;
            background: #f1f5f9;
            color: var(--text-muted);
            font-size: 11.5px;
            font-weight: 700;
        }

        .org-title {
            font-weight: 700;
            color: var(--navy);
            font-size: 13.5px;
            line-height: 1.35;
        }

        .org-sub {
            font-size: 11px;
            color: var(--text-muted);
            margin-top: 2px;
        }

        .chip-code {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 9px;
            border-radius: 7px;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 11.5px;
            font-weight: 600;
            background: #f1f5f9;
            color: #1e293b;
            border: 1px solid #e2e8f0;
            white-space: nowrap;
        }

        .chip-reg {
            background: #eff6ff;
            color: #1d4ed8;
            border-color: #bfdbfe;
        }

        .chip-user {
            background: #fff7ed;
            color: #c2410c;
            border-color: #fed7aa;
        }

        .copy-btn {
            background: transparent;
            border: none;
            color: inherit;
            opacity: 0.65;
            cursor: pointer;
            padding: 0 2px;
            font-size: 11px;
        }

        .copy-btn:hover {
            opacity: 1;
        }

        .contact-line {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 12.5px;
            color: var(--text-main);
            white-space: nowrap;
        }

        .contact-line i {
            color: var(--text-muted);
            font-size: 11px;
            width: 13px;
        }

        .muted-dash {
            color: #94a3b8;
            font-weight: 600;
        }

        .action-cell {
            white-space: nowrap;
        }

        .btn-sm {
            padding: 6px 10px;
            border-radius: 8px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 600;
            border: none;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            margin-right: 4px;
            transition: all 0.15s;
        }

        .btn-edit {
            background: #e0e7ff;
            color: #3730a3;
        }

        .btn-edit:hover {
            background: #3730a3;
            color: #fff;
        }

        .btn-del {
            background: #fee2e2;
            color: #b91c1c;
        }

        .btn-del:hover {
            background: #b91c1c;
            color: #fff;
        }

        .pwd-box {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #f8fafc;
            border: 1px solid var(--border);
            padding: 4px 8px;
            border-radius: 7px;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 11.5px;
            white-space: nowrap;
        }

        .pwd-toggle {
            background: none;
            border: none;
            color: var(--text-muted);
            cursor: pointer;
            padding: 0 2px;
            font-size: 12px;
        }

        .pwd-toggle:hover {
            color: var(--navy);
        }

        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background: rgba(15, 23, 42, 0.5);
            backdrop-filter: blur(4px);
            overflow-y: auto;
        }

        .modal-content {
            background: #fff;
            margin: 5% auto;
            padding: 28px;
            width: 92%;
            max-width: 560px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
        }

        .modal-content-wide {
            max-width: 820px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
        }

        .form-full {
            grid-column: 1 / -1;
        }

        .form-group label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: var(--text-muted);
            text-transform: uppercase;
            margin-bottom: 5px;
        }

        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 10px 12px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            background: #f8fafc;
            font-family: inherit;
            font-size: 13px;
        }

        .detail-box {
            background: #f8fafc;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 16px;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
            margin-top: 14px;
        }

        .detail-item-label {
            font-size: 10.5px;
            font-weight: 700;
            text-transform: uppercase;
            color: var(--text-muted);
        }

        .detail-item-val {
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-main);
            margin-top: 3px;
            word-break: break-word;
        }

        .summary-list-wrap {
            margin-top: 14px;
            max-height: 420px;
            overflow: auto;
            border: 1px solid var(--border);
            border-radius: 12px;
        }

        .summary-modal-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12.5px;
        }

        .summary-modal-table th {
            background: #f1f5f9;
            color: var(--navy);
            padding: 10px 12px;
            text-align: left;
            font-size: 11px;
            text-transform: uppercase;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
        }

        .summary-modal-table td {
            padding: 10px 12px;
            border-bottom: 1px solid var(--border);
        }

        .summary-modal-table tr.summary-row {
            cursor: pointer;
        }

        .summary-modal-table tr.summary-row:hover {
            background: #f8fafc;
        }

        .toast-copy {
            position: fixed;
            bottom: 24px;
            right: 24px;
            background: var(--navy-dark);
            color: #fff;
            padding: 10px 16px;
            border-radius: 10px;
            border-left: 4px solid var(--orange);
            font-size: 12.5px;
            font-weight: 600;
            box-shadow: var(--shadow-lg);
            z-index: 2000;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.2s ease;
        }

        .toast-copy.show {
            opacity: 1;
        }

        @media (max-width: 1024px) {
            .admin-top-bar {
                padding: 14px 20px;
            }
            .content-body {
                padding: 24px 20px;
            }
            .form-grid,
            .detail-box {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>
    <aside class="sidebar">
        <div class="brand-header">
            <div class="brand-logo"><i class="fas fa-shield-alt"></i></div>
            <h2>Karunesh Kumar &amp; Associates</h2>
        </div>

        <div class="sidebar-profile">
            <div class="profile-avatar-wrapper">
                <div class="sidebar-avatar"><?php echo htmlspecialchars($initials); ?></div>
                <div class="online-status"></div>
            </div>
            <div class="profile-info">
                <strong><?php echo htmlspecialchars($adminName); ?></strong>
                <span>System Administrator</span>
            </div>
        </div>

        <div class="sidebar-nav-title">Main Menu</div>
        <a href="admin-dashboard.php"><i class="fas fa-chart-pie"></i> Dashboard</a>
        <a href="admin-profile.php"><i class="fas fa-user-cog"></i> Admin Profile</a>

        <div class="dropdown-container">
            <a href="javascript:void(0)" class="dropdown-btn" onclick="toggleMenu('billingMenu', 'billChev')">
                <i class="fas fa-file-invoice-dollar"></i> Billing
                <i class="fas fa-chevron-down" id="billChev" style="margin-left:auto; font-size:11px; transition:0.3s;"></i>
            </a>
            <div class="dropdown-content" id="billingMenu">
                <a href="quotations.php">Quotations</a>
                <a href="invoices.php">Invoices</a>
                <a href="receipts.php">Receipts</a>
                <a href="outstanding.php">Outstanding</a>
            </div>
        </div>

        <div class="dropdown-container">
            <a href="javascript:void(0)" class="dropdown-btn" onclick="toggleMenu('vaultMenu', 'vaultChev')">
                <i class="fas fa-folder-open"></i> Documents
                <i class="fas fa-chevron-down" id="vaultChev" style="margin-left:auto; font-size:11px; transition:0.3s;"></i>
            </a>
            <div class="dropdown-content" id="vaultMenu">
                <a href="admin-review.php">Quality Control</a>
                <a href="Master-Vault.php">Services</a>
                <a href="client-documents.php">Client Documents</a>
            </div>
        </div>

        <div class="dropdown-container">
            <a href="javascript:void(0)" class="dropdown-btn" onclick="toggleMenu('reportsMenu', 'repChev')">
                <i class="fas fa-file-contract"></i> Reports
                <i class="fas fa-chevron-down" id="repChev" style="margin-left:auto; font-size:11px; transition:0.3s;"></i>
            </a>
            <div class="dropdown-content" id="reportsMenu">
                <a href="dsc-register.php">DSC Register</a>
                <a href="daily-work-report.php">Daily Work Report</a>
                <a href="service-report.php">Service Report</a>
                <a href="revenue-analytics.php">Revenue Analytics</a>
                <a href="Client-Revenue.php">Client Revenue</a>
                <a href="attendance.php">Attendance</a>
            </div>
        </div>

        <div class="sidebar-nav-title" style="margin-top:15px;">Management</div>
        <a href="assign-work.php"><i class="fas fa-tasks"></i> Assign Work</a>

        <div class="dropdown-container">
            <a href="javascript:void(0)" class="dropdown-btn" onclick="toggleMenu('clientMenu', 'clientChev')">
                <i class="fas fa-users"></i> Manage Clients
                <i class="fas fa-chevron-down" id="clientChev" style="margin-left:auto; font-size:11px; transition:0.3s;"></i>
            </a>
            <div class="dropdown-content" id="clientMenu">
                <a href="manage-clients.php">Clients</a>
                <a href="client-groups.php">Client Groups</a>
                <a href="client-services.php">Services</a>
                <a href="client-upload-docs.php">Clients Uploads</a>
            </div>
        </div>

        <a href="manage-employees.php"><i class="fas fa-user-tie"></i> Manage Employees</a>

        <div class="sidebar-nav-title" style="margin-top:15px;">Compliance &amp; Trackers</div>
        <a href="gst-compliance.php"><i class="fas fa-file-invoice-dollar"></i> GST Compliance</a>
        <a href="gst-tracker.php"><i class="fas fa-file-invoice-dollar"></i> GST Clients</a>
        <a href="itr-tracker.php"><i class="fas fa-receipt"></i> ITR Compliance</a>
        <a href="msme-tracker.php"><i class="fas fa-industry"></i> MSME Clients</a>
        <a href="darpan-tracker.php" class="active"><i class="fas fa-handshake"></i> Darpan Clients</a>
         <a href="gem-portal.php"><i class="fas fa-shopping-bag"></i> GeM Portal</a>
        <a href="all-messages.php"><i class="fas fa-inbox"></i> Web Inbox</a>
        <a href="../logout.php" style="margin-top:auto; color:#fca5a5;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

   <div class="main">
        <header class="admin-top-bar">
            <div class="brand-section">
                <h1>Darpan Clients</h1>
                <div class="welcome-text">All Darpan client records in one list — click summary boxes or rows to inspect</div>
            </div>

            <div class="header-right-group">
                <div class="header-clock">
                    <div class="clock-icon"><i class="fas fa-clock"></i></div>
                    <div class="clock-display">
                        <span id="liveDate">Loading Date...</span>
                        <strong id="liveTime">00:00:00</strong>
                    </div>
                </div>

                <div class="header-user-pill">
                    <span class="header-user-name"><?php echo htmlspecialchars($adminName); ?></span>
                    <a href="../logout.php" class="header-logout-icon" title="Logout">
                        <i class="fas fa-power-off"></i>
                    </a>
                </div>
            </div>
        </header>

        <div class="content-body">
            <?php if ($flashMsg !== ''): ?>
                <div class="flash-banner <?php echo $flashType === 'error' ? 'flash-error' : 'flash-success'; ?>">
                    <?php echo htmlspecialchars($flashMsg); ?>
                </div>
            <?php endif; ?>

            <!-- Clickable Top Summary Boxes -->
            <div class="summary-grid">
                <div class="summary-card" onclick="openSummaryModal('all')">
                    <div>
                        <div class="summary-label">Total Darpan Clients</div>
                        <div class="summary-value"><?php echo (int)$totalClients; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#e0e7ff; color:#1d4ed8;">
                        <i class="fas fa-building"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('reg_no')">
                    <div>
                        <div class="summary-label">With Reg. No.</div>
                        <div class="summary-value"><?php echo (int)$withRegNo; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#dcfce7; color:#15803d;">
                        <i class="fas fa-id-badge"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('creds')">
                    <div>
                        <div class="summary-label">Portal Credentials Saved</div>
                        <div class="summary-value"><?php echo (int)$withCreds; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#ffedd5; color:#c2410c;">
                        <i class="fas fa-key"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('pan')">
                    <div>
                        <div class="summary-label">PAN Added</div>
                        <div class="summary-value"><?php echo (int)$withPan; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#f3e8ff; color:#7e22ce;">
                        <i class="fas fa-address-card"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('cert')">
                    <div>
                        <div class="summary-label">Certificates Uploaded</div>
                        <div class="summary-value"><?php echo (int)$withCert; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#dcfce7; color:#15803d;">
                        <i class="fas fa-file-pdf"></i>
                    </div>
                </div>
            </div>

            <!-- Search + CSV Import + Add -->
            <div class="toolbar">
                <input type="text" id="darpanSearch" onkeyup="filterDarpan()" placeholder="Search name, PAN, mobile, email, user ID, reg no...">
                <div class="toolbar-actions">
                    <button type="button" class="btn-secondary" onclick="openCsvModal()">
                        <i class="fas fa-file-csv"></i> Import CSV
                    </button>
                    <button type="button" class="btn-primary" onclick="openAddModal()">
                        <i class="fas fa-plus"></i> Add Darpan Client
                    </button>
                </div>
            </div>

            <!-- Combined Table (All Records Together) -->
            <div class="table-wrap">
                <table class="data-table" id="darpanTable">
                    <thead>
                        <tr>
                            <th>SN.</th>
                            <th>Name</th>
                            <th>PAN</th>
                            <th>Contact</th>
                            <th>User ID</th>
                            <th>Password</th>
                            <th>Reg. No.</th>
                            <th>Certificate</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody>
                        <?php if (!empty($records)): ?>
                            <?php foreach ($records as $idx =>$row):
                                $panVal = trim((string)($row['pan'] ?? ''));
                                $mobVal = trim((string)($row['mobile'] ?? ''));
                                $emailVal = trim((string)($row['email'] ?? ''));
                                $userVal = trim((string)($row['portal_user_id'] ?? ''));
                                $pwdVal = (string)($row['portal_password'] ?? '');
                                $regVal = trim((string)($row['reg_no'] ?? ''));
                                $remVal = trim((string)($row['remarks'] ?? ''));
                                $certVal = trim((string)($row['certificate_file'] ?? ''));
                                $rowJson = json_encode($row, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP);
                            ?>
                                <tr class="clickable-row" onclick='openInfoModal(<?php echo $rowJson; ?>)'>
                                    <td><span class="sn-pill"><?php echo $idx + 1; ?></span></td>
                                    <td>
                                        <div class="org-title"><?php echo htmlspecialchars($row['org_name']); ?></div>
                                        <?php if ($remVal !== ''): ?>
                                            <div class="org-sub"><?php echo htmlspecialchars($remVal); ?></div>
                                        <?php endif; ?>
                                    </td>
                                    <td>
                                        <?php if ($panVal !== ''): ?>
                                            <span class="chip-code"><?php echo htmlspecialchars($panVal); ?></span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td>
                                        <?php if ($mobVal !== '' || $emailVal !== ''): ?>
                                            <?php if ($mobVal !== ''): ?>
                                                <div class="contact-line"><i class="fas fa-phone"></i><span><?php echo htmlspecialchars($mobVal); ?></span></div>
                                            <?php endif; ?>
                                            <?php if ($emailVal !== ''): ?>
                                                <div class="contact-line" style="margin-top:2px;"><i class="fas fa-envelope"></i><span><?php echo htmlspecialchars($emailVal); ?></span></div>
                                            <?php endif; ?>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($userVal !== ''): ?>
                                            <span class="chip-code chip-user">
                                                <?php echo htmlspecialchars($userVal); ?>
                                                <button type="button" class="copy-btn" onclick="copyText(<?php echo json_encode($userVal); ?>, 'User ID copied')" title="Copy User ID">
                                                    <i class="fas fa-copy"></i>
                                                </button>
                                            </span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($pwdVal !== ''): ?>
                                            <span class="pwd-box">
                                                <span class="pwd-mask" data-pwd="<?php echo htmlspecialchars($pwdVal, ENT_QUOTES); ?>">••••••••</span>
                                                <button type="button" class="pwd-toggle" onclick="togglePwd(this)" title="Show/Hide Password">
                                                    <i class="fas fa-eye"></i>
                                                </button>
                                            </span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($regVal !== ''): ?>
                                            <span class="chip-code chip-reg">
                                                <?php echo htmlspecialchars($regVal); ?>
                                                <button type="button" class="copy-btn" onclick="copyText(<?php echo json_encode($regVal); ?>, 'Reg. No. copied')" title="Copy Reg. No.">
                                                    <i class="fas fa-copy"></i>
                                                </button>
                                            </span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($certVal !== ''): ?>
                                            <a href="<?php echo htmlspecialchars($certWebBase . rawurlencode(basename($certVal))); ?>" target="_blank" class="btn-sm" style="background:#dcfce7; color:#15803d; text-decoration:none; display:inline-flex; align-items:center; gap:5px;">
                                                <i class="fas fa-file-pdf"></i> View
                                            </a>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td class="action-cell" onclick="event.stopPropagation();">
                                        <button type="button" class="btn-sm btn-edit" onclick='openEditModal(<?php echo $rowJson; ?>)'>
                                            <i class="fas fa-pen"></i> Edit
                                        </button>
                                        <a href="darpan-tracker.php?delete=<?php echo (int)$row['id']; ?>" class="btn-sm btn-del" onclick="return confirm('Delete this Darpan client record?');">
                                            <i class="fas fa-trash"></i> Delete
                                        </a>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        <?php else: ?>
                            <tr>
                                <td colspan="9" style="text-align:center; padding:34px; color:var(--text-muted); font-weight:600;">
                                    No Darpan client records found. Click <strong>Add Darpan Client</strong> or <strong>Import CSV</strong> to add records.
                                </td>
                            </tr>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div id="copyToast" class="toast-copy">Copied</div>

    <!-- Summary Box Filtered List Modal -->
    <div id="summaryModal" class="modal">
        <div class="modal-content modal-content-wide">
            <div style="display:flex; justify-content:space-between; align-items:center; gap:12px;">
                <div>
                    <div style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--orange);">Summary Breakdown</div>
                    <h3 id="summaryModalTitle" style="margin:4px 0 0 0; color:var(--navy); font-weight:800;"></h3>
                </div>
                <button type="button" onclick="closeModal('summaryModal')" style="background:#f1f5f9; border:none; width:32px; height:32px; border-radius:8px; cursor:pointer; font-weight:700;">✕</button>
            </div>

            <div class="summary-list-wrap">
                <table class="summary-modal-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Name</th>
                            <th>PAN</th>
                            <th>Mob</th>
                            <th>User ID</th>
                            <th>Reg. No.</th>
                            <th>Certificate</th>
                        </tr>
                    </thead>
                    <tbody id="summaryModalBody"></tbody>
                </table>
            </div>

            <div style="margin-top:16px; display:flex; justify-content:flex-end;">
                <button type="button" onclick="closeModal('summaryModal')" class="btn-secondary">Close</button>
            </div>
        </div>
    </div>

    <!-- Click-to-View Information Modal -->
    <div id="infoModal" class="modal">
        <div class="modal-content">
            <div style="display:flex; justify-content:space-between; align-items:flex-start; gap:12px;">
                <div>
                    <div style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--orange);">Darpan Client Details</div>
                    <h3 id="info_org_name" style="margin:4px 0 0 0; color:var(--navy); font-weight:800;"></h3>
                </div>
                <button type="button" onclick="closeModal('infoModal')" style="background:#f1f5f9; border:none; width:32px; height:32px; border-radius:8px; cursor:pointer; font-weight:700;">✕</button>
            </div>

            <div class="detail-box">
                <div>
                    <div class="detail-item-label">PAN</div>
                    <div class="detail-item-val" id="info_pan">-</div>
                </div>
                <div>
                    <div class="detail-item-label">Mobile</div>
                    <div class="detail-item-val" id="info_mobile">-</div>
                </div>
                <div style="grid-column: 1 / -1;">
                    <div class="detail-item-label">Email ID</div>
                    <div class="detail-item-val" id="info_email">-</div>
                </div>
                <div>
                    <div class="detail-item-label">User ID</div>
                    <div class="detail-item-val" id="info_user_id">-</div>
                </div>
                <div>
                    <div class="detail-item-label">Password</div>
                    <div class="detail-item-val" id="info_password">-</div>
                </div>
                <div style="grid-column: 1 / -1;">
                    <div class="detail-item-label">Reg. No.</div>
                    <div class="detail-item-val" id="info_reg_no">-</div>
                </div>
                <div style="grid-column: 1 / -1;">
                    <div class="detail-item-label">Certificate</div>
                    <div class="detail-item-val" id="info_certificate">-</div>
                </div>
                <div style="grid-column: 1 / -1;">
                    <div class="detail-item-label">Remarks</div>
                    <div class="detail-item-val" id="info_remarks">-</div>
                </div>
            </div>

            <div style="margin-top:18px; display:flex; gap:10px; justify-content:flex-end;">
                <button type="button" id="infoEditBtn" class="btn-primary">
                    <i class="fas fa-pen"></i> Edit Details
                </button>
                <button type="button" onclick="closeModal('infoModal')" class="btn-secondary">Close</button>
            </div>
        </div>
    </div>

    <!-- Add / Edit Form Modal -->
    <div id="darpanModal" class="modal">
        <div class="modal-content">
            <h3 id="modalTitle" style="margin-top:0; color:var(--navy); font-weight:800;">Add Darpan Client</h3>
            <form method="POST" enctype="multipart/form-data">
                <input type="hidden" name="id" id="f_id" value="0">
                <input type="hidden" name="existing_certificate" id="f_existing_certificate" value="">
                <div class="form-grid">
                    <div class="form-group form-full">
                        <label>Name (Organization / Trust / Foundation)</label>
                        <input type="text" name="org_name" id="f_org_name" required placeholder="e.g. Gurudev Foundation">
                    </div>
                    <div class="form-group">
                        <label>PAN</label>
                        <input type="text" name="pan" id="f_pan" placeholder="e.g. ABDTS0739C">
                    </div>
                    <div class="form-group">
                        <label>Mob</label>
                        <input type="text" name="mobile" id="f_mobile" placeholder="e.g. 7739066731">
                    </div>
                    <div class="form-group form-full">
                        <label>Email ID</label>
                        <input type="email" name="email" id="f_email" placeholder="e.g. contact@example.com">
                    </div>
                    <div class="form-group">
                        <label>User ID</label>
                        <input type="text" name="portal_user_id" id="f_portal_user_id" placeholder="Darpan Portal User ID">
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="text" name="portal_password" id="f_portal_password" placeholder="Darpan Portal Password">
                    </div>
                    <div class="form-group form-full">
                        <label>Reg. No.</label>
                        <input type="text" name="reg_no" id="f_reg_no" placeholder="e.g. BR/2025/0489316">
                    </div>
                    <div class="form-group form-full">
                        <label>Certificate (PDF / JPG / PNG / WEBP — max 5 MB)</label>
                        <input type="file" name="certificate_file" id="f_certificate_file" accept=".pdf,.jpg,.jpeg,.png,.webp">
                        <div id="f_cert_preview" style="display:none; margin-top:6px; font-size:12px;">
                            <a id="f_cert_link" href="#" target="_blank" style="color:var(--navy); font-weight:600; text-decoration:none;">
                                <i class="fas fa-external-link-alt"></i> View current certificate
                            </a>
                            <label style="display:inline-flex; align-items:center; gap:5px; margin-left:12px; font-weight:500; cursor:pointer; color:#b91c1c;">
                                <input type="checkbox" name="remove_certificate" id="f_remove_certificate" value="1"> Remove
                            </label>
                        </div>
                    </div>
                    <div class="form-group form-full">
                        <label>Remarks (Optional)</label>
                        <textarea name="remarks" id="f_remarks" rows="2" placeholder="Notes or status..."></textarea>
                    </div>
                </div>
                <div style="margin-top:18px; display:flex; gap:10px;">
                    <button type="submit" name="save_darpan_client" class="btn-primary" style="flex:1; justify-content:center;">Save Record</button>
                    <button type="button" onclick="closeModal('darpanModal')" class="btn-secondary">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Import CSV Modal -->
    <div id="csvModal" class="modal">
        <div class="modal-content">
            <h3 style="margin-top:0; color:var(--navy); font-weight:800;">Import Darpan Clients from CSV</h3>
            <p style="font-size:12.5px; color:var(--text-muted); margin-top:4px;">
                Save your Excel/sheet as <strong>CSV (.csv)</strong> with columns: <code>SN., Name, PAN, Mob, Email ID, User ID, Password, Reg. No.</code>. All rows will be added into one combined list.
            </p>
            <form method="POST" enctype="multipart/form-data">
                <div class="form-group" style="margin:16px 0 20px 0;">
                    <label>Select CSV File</label>
                    <input type="file" name="csv_file" accept=".csv,text/csv" required>
                </div>
                <div style="display:flex; gap:10px;">
                    <button type="submit" name="import_csv" class="btn-primary" style="flex:1; justify-content:center;">
                        <i class="fas fa-upload"></i> Import Records
                    </button>
                    <button type="button" onclick="closeModal('csvModal')" class="btn-secondary">Cancel</button>
                </div>
            </form>
        </div>
    </div>

<script>
        const CERT_WEB_BASE = <?php echo json_encode($certWebBase); ?>;

        const SUMMARY_DATA = {
            all: {
                title: "All Darpan Clients",
                rows: <?php echo json_encode($listAll, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            reg_no: {
                title: "Clients With Reg. No.",
                rows: <?php echo json_encode($listRegNo, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            creds: {
                title: "Clients With Portal Credentials Saved",
                rows: <?php echo json_encode($listCreds, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            pan: {
                title: "Clients With PAN Added",
                rows: <?php echo json_encode($listPan, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            cert: {
                title: "Clients With Certificate Uploaded",
                rows: <?php echo json_encode($listCert, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            }
        };

        let currentSelectedRow = null;
        let toastTimer = null;

        function escapeHtml(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#039;');
        }

        function copyText(val, message) {
            if (!val) return;
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(val).catch(() => {});
            } else {
                const ta = document.createElement('textarea');
                ta.value = val;
                document.body.appendChild(ta);
                ta.select();
                document.execCommand('copy');
                document.body.removeChild(ta);
            }
            const toast = document.getElementById('copyToast');
            if (toast) {
                toast.textContent = message || 'Copied';
                toast.classList.add('show');
                clearTimeout(toastTimer);
                toastTimer = setTimeout(() => toast.classList.remove('show'), 1600);
            }
        }

        function openSummaryModal(type) {
            const bucket = SUMMARY_DATA[type] || SUMMARY_DATA.all;
            document.getElementById('summaryModalTitle').textContent = `${bucket.title} (${bucket.rows.length})`;
            const tbody = document.getElementById('summaryModalBody');
            tbody.innerHTML = '';

            if (!bucket.rows.length) {
                tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:20px; color:#64748b;">No matching records found.</td></tr>';
            } else {
                bucket.rows.forEach((row, idx) => {
                    const tr = document.createElement('tr');
                    tr.className = 'summary-row';
                    const certHtml = row.certificate_file
                        ? `<a href="${CERT_WEB_BASE}${encodeURIComponent(row.certificate_file)}" target="_blank" onclick="event.stopPropagation();" style="color:#15803d; font-weight:700; text-decoration:none;"><i class="fas fa-file-pdf"></i> View</a>`
                        : '—';
                    tr.innerHTML = `
                        <td>${idx + 1}</td>
                        <td style="font-weight:700; color:#0b3c74;">${escapeHtml(row.org_name)}</td>
                        <td>${escapeHtml(row.pan)}</td>
                        <td>${escapeHtml(row.mobile)}</td>
                        <td>${escapeHtml(row.portal_user_id)}</td>
                        <td>${escapeHtml(row.reg_no)}</td>
                        <td>${certHtml}</td>
                    `;
                    tr.onclick = function() {
                        closeModal('summaryModal');
                        openInfoModal(row);
                    };
                    tbody.appendChild(tr);
                });
            }

            document.getElementById('summaryModal').style.display = 'block';
        }

        function updateClock() {
            const now = new Date();
            const dateEl = document.getElementById('liveDate');
            const timeEl = document.getElementById('liveTime');
            if (dateEl) {
                dateEl.textContent = now.toLocaleDateString('en-IN', {
                    weekday: 'short',
                    day: '2-digit',
                    month: 'short',
                    year: 'numeric'
                });
            }
            if (timeEl) {
                timeEl.textContent = now.toLocaleTimeString('en-IN', { hour12: true });
            }
        }
        updateClock();
        setInterval(updateClock, 1000);

        function filterDarpan() {
            const q = (document.getElementById('darpanSearch').value || '').toUpperCase();
            const rows = document.querySelectorAll('#darpanTable tbody tr.clickable-row');
            rows.forEach((tr) => {
                const text = tr.innerText.toUpperCase();
                tr.style.display = text.indexOf(q) > -1 ? '' : 'none';
            });
        }

        function openInfoModal(row) {
            currentSelectedRow = row;
            document.getElementById('info_org_name').textContent = row.org_name || '-';
            document.getElementById('info_pan').textContent = row.pan || '-';
            document.getElementById('info_mobile').textContent = row.mobile || '-';
            document.getElementById('info_email').textContent = row.email || '-';
            document.getElementById('info_user_id').textContent = row.portal_user_id || '-';
            document.getElementById('info_password').textContent = row.portal_password || '-';
            document.getElementById('info_reg_no').textContent = row.reg_no || '-';
            document.getElementById('info_remarks').textContent = row.remarks || '-';

            const certEl = document.getElementById('info_certificate');
            if (row.certificate_file) {
                certEl.innerHTML = `<a href="${CERT_WEB_BASE}${encodeURIComponent(row.certificate_file)}" target="_blank" style="color:#15803d; font-weight:700; text-decoration:none;"><i class="fas fa-file-pdf"></i> View Certificate</a>`;
            } else {
                certEl.textContent = '-';
            }

            document.getElementById('infoEditBtn').onclick = function() {
                closeModal('infoModal');
                openEditModal(currentSelectedRow);
            };

            document.getElementById('infoModal').style.display = 'block';
        }

        function openAddModal() {
            document.getElementById('modalTitle').textContent = 'Add Darpan Client';
            document.getElementById('f_id').value = '0';
            document.getElementById('f_org_name').value = '';
            document.getElementById('f_pan').value = '';
            document.getElementById('f_mobile').value = '';
            document.getElementById('f_email').value = '';
            document.getElementById('f_portal_user_id').value = '';
            document.getElementById('f_portal_password').value = '';
            document.getElementById('f_reg_no').value = '';
            document.getElementById('f_remarks').value = '';
            document.getElementById('f_existing_certificate').value = '';
            document.getElementById('f_certificate_file').value = '';
            document.getElementById('f_remove_certificate').checked = false;
            document.getElementById('f_cert_preview').style.display = 'none';
            document.getElementById('darpanModal').style.display = 'block';
        }

        function openEditModal(row) {
            if (!row) return;
            document.getElementById('modalTitle').textContent = 'Edit Darpan Client';
            document.getElementById('f_id').value = row.id || 0;
            document.getElementById('f_org_name').value = row.org_name || '';
            document.getElementById('f_pan').value = row.pan || '';
            document.getElementById('f_mobile').value = row.mobile || '';
            document.getElementById('f_email').value = row.email || '';
            document.getElementById('f_portal_user_id').value = row.portal_user_id || '';
            document.getElementById('f_portal_password').value = row.portal_password || '';
            document.getElementById('f_reg_no').value = row.reg_no || '';
            document.getElementById('f_remarks').value = row.remarks || '';
            document.getElementById('f_existing_certificate').value = row.certificate_file || '';
            document.getElementById('f_certificate_file').value = '';
            document.getElementById('f_remove_certificate').checked = false;

            const certPreview = document.getElementById('f_cert_preview');
            if (row.certificate_file) {
                document.getElementById('f_cert_link').href = CERT_WEB_BASE + encodeURIComponent(row.certificate_file);
                certPreview.style.display = 'block';
            } else {
                certPreview.style.display = 'none';
            }

            document.getElementById('darpanModal').style.display = 'block';
        }

        function openCsvModal() {
            document.getElementById('csvModal').style.display = 'block';
        }

        function closeModal(modalId) {
            const el = document.getElementById(modalId);
            if (el) el.style.display = 'none';
        }

        function togglePwd(btn) {
            const span = btn.previousElementSibling;
            const icon = btn.querySelector('i');
            if (!span) return;
            const realPwd = span.getAttribute('data-pwd') || '';
            if (span.textContent === '••••••••') {
                span.textContent = realPwd;
                if (icon) { icon.classList.remove('fa-eye'); icon.classList.add('fa-eye-slash'); }
            } else {
                span.textContent = '••••••••';
                if (icon) { icon.classList.remove('fa-eye-slash'); icon.classList.add('fa-eye'); }
            }
        }

        window.onclick = function(event) {
            ['summaryModal', 'infoModal', 'darpanModal', 'csvModal'].forEach((id) => {
                const m = document.getElementById(id);
                if (event.target === m) {
                    m.style.display = 'none';
                }
            });
        };

        function toggleMenu(menuId, chevronId) {
            const menu = document.getElementById(menuId);
            const chevron = document.getElementById(chevronId);
            menu.classList.toggle('show-menu');
            if (chevron) chevron.classList.toggle('rotate-chevron');
        }
    </script>

</body>

</html>
