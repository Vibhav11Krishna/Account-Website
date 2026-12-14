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

    $conn->query("CREATE TABLE IF NOT EXISTS `gem_portal_clients` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `org_name` VARCHAR(255) NOT NULL DEFAULT '',
        `gem_id` VARCHAR(190) NOT NULL DEFAULT '',
        `gem_password` VARCHAR(255) NOT NULL DEFAULT '',
        `remarks` TEXT DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_org_name` (`org_name`),
        KEY `idx_gem_id` (`gem_id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");
}
$initials = strtoupper(substr(trim((string)$adminName), 0, 1) ?: 'A');

$flashMsg = '';
$flashType = 'success';

function normalizeGemHeaderKey($h) {
    $h = strtolower(trim((string)$h));
    $h = preg_replace('/^\xEF\xBB\xBF/', '', $h);
    return preg_replace('/[^a-z0-9]/', '', $h);
}

// Import CSV Rows into gem_portal_clients (NAME, ID, PASS, optional REMARKS)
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

            $stmtIns = $conn->prepare("INSERT INTO `gem_portal_clients` (`org_name`, `gem_id`, `gem_password`, `remarks`) VALUES (?, ?, ?, ?)");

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
                        $key = normalizeGemHeaderKey($colName);
                        if (in_array($key, ['name', 'orgname', 'organizationname', 'companyname', 'clientname', 'firmname'], true)) {
                            $tempMap['name'] = $colIdx;
                        } elseif (in_array($key, ['id', 'gemid', 'userid', 'loginid', 'portalid'], true)) {
                            $tempMap['gem_id'] = $colIdx;
                        } elseif (in_array($key, ['pass', 'password', 'gempassword', 'pwd'], true)) {
                            $tempMap['gem_password'] = $colIdx;
                        } elseif (in_array($key, ['remarks', 'remark', 'note', 'notes'], true)) {
                            $tempMap['remarks'] = $colIdx;
                        }
                    }

                    if (isset($tempMap['name']) || isset($tempMap['gem_id'])) {
                        $headerMap = $tempMap;
                        continue;
                    }
                    $headerMap = [
                        'name' => 0,
                        'gem_id' => 1,
                        'gem_password' => 2,
                        'remarks' => 3
                    ];
                }

                $orgName = isset($headerMap['name']) ? trim((string)($row[$headerMap['name']] ?? '')) : '';
                $gemId = isset($headerMap['gem_id']) ? trim((string)($row[$headerMap['gem_id']] ?? '')) : '';
                $gemPassword = isset($headerMap['gem_password']) ? trim((string)($row[$headerMap['gem_password']] ?? '')) : '';
                $remarks = isset($headerMap['remarks']) ? trim((string)($row[$headerMap['remarks']] ?? '')) : '';

                if ($orgName === '' && $gemId === '' && $gemPassword === '') {
                    $skippedCount++;
                    continue;
                }

                if ($stmtIns) {
                    $stmtIns->bind_param("ssss", $orgName, $gemId, $gemPassword, $remarks);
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

            $flashMsg = "Imported {$importedCount} GeM Portal record(s)" . ($skippedCount > 0 ? " ({$skippedCount} blank/skipped)." : ".");
            $flashType = "success";
        }
    } else {
        $flashMsg = "Please choose a valid .csv file to import.";
        $flashType = "error";
    }
}

// Add or Update GeM Portal Record
if (isset($_POST['save_gem_record'])) {
    $id = isset($_POST['id']) ? (int)$_POST['id'] : 0;
    $org_name = trim((string)($_POST['org_name'] ?? ''));
    $gem_id = trim((string)($_POST['gem_id'] ?? ''));
    $gem_password = trim((string)($_POST['gem_password'] ?? ''));
    $remarks = trim((string)($_POST['remarks'] ?? ''));

    if ($org_name !== '' || $gem_id !== '' || $gem_password !== '') {
        if ($id > 0) {
            $stmt = $conn->prepare("UPDATE `gem_portal_clients` SET `org_name` = ?, `gem_id` = ?, `gem_password` = ?, `remarks` = ? WHERE `id` = ?");
            if ($stmt) {
                $stmt->bind_param("ssssi", $org_name, $gem_id, $gem_password, $remarks, $id);
                $stmt->execute();
                $stmt->close();
            }
        } else {
            $stmt = $conn->prepare("INSERT INTO `gem_portal_clients` (`org_name`, `gem_id`, `gem_password`, `remarks`) VALUES (?, ?, ?, ?)");
            if ($stmt) {
                $stmt->bind_param("ssss", $org_name, $gem_id, $gem_password, $remarks);
                $stmt->execute();
                $stmt->close();
            }
        }
    }
    header("Location: gem-portal.php");
    exit();
}

// Delete GeM Portal Record
if (isset($_GET['delete'])) {
    $delId = (int)$_GET['delete'];
    if ($delId > 0) {
        $stmtDel = $conn->prepare("DELETE FROM `gem_portal_clients` WHERE `id` = ?");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            $stmtDel->execute();
            $stmtDel->close();
        }
    }
    header("Location: gem-portal.php");
    exit();
}

$records = [];
$listAll = [];
$listWithId = [];
$listWithPass = [];
$listWithRemarks = [];

if (isset($conn) && $conn instanceof mysqli) {
    $res = $conn->query("SELECT * FROM `gem_portal_clients` ORDER BY `id` ASC");
    if ($res) {
        while ($row = $res->fetch_assoc()) {
            $records[] = $row;
            $listAll[] = $row;
            if (trim((string)($row['gem_id'] ?? '')) !== '') $listWithId[] = $row;
            if (trim((string)($row['gem_password'] ?? '')) !== '') $listWithPass[] = $row;
            if (trim((string)($row['remarks'] ?? '')) !== '') $listWithRemarks[] = $row;
        }
        $res->free();
    }
}

$totalCount = count($listAll);
$withIdCount = count($listWithId);
$withPassCount = count($listWithPass);
$withRemarksCount = count($listWithRemarks);
?>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>GeM Portal | KKA Admin</title>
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

        #gemSearch {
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

        #gemSearch:focus {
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
            min-width: 820px;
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
            padding: 4px 10px;
            border-radius: 7px;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 12px;
            font-weight: 600;
            background: #fff7ed;
            color: #c2410c;
            border: 1px solid #fed7aa;
            white-space: nowrap;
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

        .pwd-box {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #f8fafc;
            border: 1px solid var(--border);
            padding: 4px 9px;
            border-radius: 7px;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 12px;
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
            max-width: 540px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
        }

        .modal-content-wide {
            max-width: 780px;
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
        <a href="darpan-tracker.php"><i class="fas fa-handshake"></i> Darpan Clients</a>
        <a href="gem-portal.php" class="active"><i class="fas fa-shopping-bag"></i> GeM Portal</a>
        <a href="all-messages.php"><i class="fas fa-inbox"></i> Web Inbox</a>
        <a href="../logout.php" style="margin-top:auto; color:#fca5a5;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <div class="main">
        <header class="admin-top-bar">
            <div class="brand-section">
                <h1>GeM Portal</h1>
                <div class="welcome-text">GeM Portal credentials list — click summary boxes or rows to inspect</div>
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

            <!-- Clickable Summary Boxes -->
            <div class="summary-grid">
                <div class="summary-card" onclick="openSummaryModal('all')">
                    <div>
                        <div class="summary-label">Total GeM Records</div>
                        <div class="summary-value"><?php echo (int)$totalCount; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#e0e7ff; color:#1d4ed8;">
                        <i class="fas fa-shopping-bag"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('with_id')">
                    <div>
                        <div class="summary-label">Portal ID Added</div>
                        <div class="summary-value"><?php echo (int)$withIdCount; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#ffedd5; color:#c2410c;">
                        <i class="fas fa-id-card"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('with_pass')">
                    <div>
                        <div class="summary-label">Password Saved</div>
                        <div class="summary-value"><?php echo (int)$withPassCount; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#dcfce7; color:#15803d;">
                        <i class="fas fa-key"></i>
                    </div>
                </div>

                <div class="summary-card" onclick="openSummaryModal('with_remarks')">
                    <div>
                        <div class="summary-label">With Remarks</div>
                        <div class="summary-value"><?php echo (int)$withRemarksCount; ?></div>
                        <div class="summary-sub">Click to view list</div>
                    </div>
                    <div class="summary-icon" style="background:#f3e8ff; color:#7e22ce;">
                        <i class="fas fa-sticky-note"></i>
                    </div>
                </div>
            </div>

            <!-- Search + CSV Import + Add -->
            <div class="toolbar">
                <input type="text" id="gemSearch" onkeyup="filterGem()" placeholder="Search name, ID, password, remarks...">
                <div class="toolbar-actions">
                    <button type="button" class="btn-secondary" onclick="openCsvModal()">
                        <i class="fas fa-file-csv"></i> Import CSV
                    </button>
                    <button type="button" class="btn-primary" onclick="openAddModal()">
                        <i class="fas fa-plus"></i> Add GeM Record
                    </button>
                </div>
            </div>

            <!-- Main Table -->
            <div class="table-wrap">
                <table class="data-table" id="gemTable">
                    <thead>
                        <tr>
                            <th>SN.</th>
                            <th>NAME</th>
                            <th>ID</th>
                            <th>PASS</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php if (!empty($records)): ?>
                            <?php foreach ($records as $idx => $row):
                                $nameVal = trim((string)($row['org_name'] ?? ''));
                                $idVal = trim((string)($row['gem_id'] ?? ''));
                                $passVal = (string)($row['gem_password'] ?? '');
                                $remVal = trim((string)($row['remarks'] ?? ''));
                                $rowJson = json_encode($row, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP);
                            ?>
                                <tr class="clickable-row" onclick='openInfoModal(<?php echo $rowJson; ?>)'>
                                    <td><span class="sn-pill"><?php echo $idx + 1; ?></span></td>
                                    <td>
                                        <div class="org-title">
                                            <?php if ($nameVal !== ''): ?>
                                                <?php echo htmlspecialchars($nameVal); ?>
                                            <?php else: ?>
                                                <span class="muted-dash">—</span>
                                            <?php endif; ?>
                                        </div>
                                        <?php if ($remVal !== ''): ?>
                                            <div class="org-sub"><?php echo htmlspecialchars($remVal); ?></div>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($idVal !== ''): ?>
                                            <span class="chip-code">
                                                <?php echo htmlspecialchars($idVal); ?>
                                                <button type="button" class="copy-btn" onclick="copyText(<?php echo json_encode($idVal); ?>, 'ID copied')" title="Copy ID">
                                                    <i class="fas fa-copy"></i>
                                                </button>
                                            </span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td onclick="event.stopPropagation();">
                                        <?php if ($passVal !== ''): ?>
                                            <span class="pwd-box">
                                                <span class="pwd-mask" data-pwd="<?php echo htmlspecialchars($passVal, ENT_QUOTES); ?>">••••••••</span>
                                                <button type="button" class="pwd-toggle" onclick="togglePwd(this)" title="Show/Hide Password">
                                                    <i class="fas fa-eye"></i>
                                                </button>
                                                <button type="button" class="copy-btn" onclick="copyText(<?php echo json_encode($passVal); ?>, 'Password copied')" title="Copy Password">
                                                    <i class="fas fa-copy"></i>
                                                </button>
                                            </span>
                                        <?php else: ?>
                                            <span class="muted-dash">—</span>
                                        <?php endif; ?>
                                    </td>
                                    <td class="action-cell" onclick="event.stopPropagation();">
                                        <button type="button" class="btn-sm btn-edit" onclick='openEditModal(<?php echo $rowJson; ?>)'>
                                            <i class="fas fa-pen"></i> Edit
                                        </button>
                                        <a href="gem-portal.php?delete=<?php echo (int)$row['id']; ?>" class="btn-sm btn-del" onclick="return confirm('Delete this GeM Portal record?');">
                                            <i class="fas fa-trash"></i> Delete
                                        </a>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        <?php else: ?>
                            <tr>
                                <td colspan="5" style="text-align:center; padding:34px; color:var(--text-muted); font-weight:600;">
                                    No GeM Portal records found. Click <strong>Add GeM Record</strong> or <strong>Import CSV</strong> to add records.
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
                            <th>NAME</th>
                            <th>ID</th>
                            <th>PASS</th>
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

    <!-- Click-to-View Detail Modal -->
    <div id="infoModal" class="modal">
        <div class="modal-content">
            <div style="display:flex; justify-content:space-between; align-items:flex-start; gap:12px;">
                <div>
                    <div style="font-size:11px; font-weight:700; text-transform:uppercase; color:var(--orange);">GeM Portal Details</div>
                    <h3 id="info_org_name" style="margin:4px 0 0 0; color:var(--navy); font-weight:800;"></h3>
                </div>
                <button type="button" onclick="closeModal('infoModal')" style="background:#f1f5f9; border:none; width:32px; height:32px; border-radius:8px; cursor:pointer; font-weight:700;">✕</button>
            </div>

            <div class="detail-box">
                <div>
                    <div class="detail-item-label">ID</div>
                    <div class="detail-item-val" id="info_gem_id">-</div>
                </div>
                <div>
                    <div class="detail-item-label">Password</div>
                    <div class="detail-item-val" id="info_gem_password">-</div>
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
    <div id="gemModal" class="modal">
        <div class="modal-content">
            <h3 id="modalTitle" style="margin-top:0; color:var(--navy); font-weight:800;">Add GeM Record</h3>
            <form method="POST">
                <input type="hidden" name="id" id="f_id" value="0">
                <div class="form-grid">
                    <div class="form-group form-full">
                        <label>NAME</label>
                        <input type="text" name="org_name" id="f_org_name" placeholder="e.g. SAMRIDDHI ENGINEERING & INFRATECH">
                    </div>
                    <div class="form-group">
                        <label>ID</label>
                        <input type="text" name="gem_id" id="f_gem_id" placeholder="e.g. Samriddhi_001 or email">
                    </div>
                    <div class="form-group">
                        <label>PASS</label>
                        <input type="text" name="gem_password" id="f_gem_password" placeholder="GeM Portal Password">
                    </div>
                    <div class="form-group form-full">
                        <label>Remarks (Optional)</label>
                        <textarea name="remarks" id="f_remarks" rows="2" placeholder="Notes or status..."></textarea>
                    </div>
                </div>
                <div style="margin-top:18px; display:flex; gap:10px;">
                    <button type="submit" name="save_gem_record" class="btn-primary" style="flex:1; justify-content:center;">Save Record</button>
                    <button type="button" onclick="closeModal('gemModal')" class="btn-secondary">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Import CSV Modal -->
    <div id="csvModal" class="modal">
        <div class="modal-content">
            <h3 style="margin-top:0; color:var(--navy); font-weight:800;">Import GeM Portal Records from CSV</h3>
            <p style="font-size:12.5px; color:var(--text-muted); margin-top:4px;">
                Save your sheet as <strong>CSV (.csv)</strong> with columns: <code>NAME, ID, PASS</code> (optional <code>REMARKS</code>).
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
        const SUMMARY_DATA = {
            all: {
                title: "All GeM Portal Records",
                rows: <?php echo json_encode($listAll, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            with_id: {
                title: "Records With Portal ID Added",
                rows: <?php echo json_encode($listWithId, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            with_pass: {
                title: "Records With Password Saved",
                rows: <?php echo json_encode($listWithPass, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
            },
            with_remarks: {
                title: "Records With Remarks",
                rows: <?php echo json_encode($listWithRemarks, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP); ?>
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
                tbody.innerHTML = '<tr><td colspan="4" style="text-align:center; padding:20px; color:#64748b;">No matching records found.</td></tr>';
            } else {
                bucket.rows.forEach((row, idx) => {
                    const tr = document.createElement('tr');
                    tr.className = 'summary-row';
                    const nm = row.org_name ? escapeHtml(row.org_name) : '<span style="color:#94a3b8;">—</span>';
                    tr.innerHTML = `
                        <td>${idx + 1}</td>
                        <td style="font-weight:700; color:#0b3c74;">${nm}</td>
                        <td>${escapeHtml(row.gem_id || '—')}</td>
                        <td>${escapeHtml(row.gem_password || '—')}</td>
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

        function filterGem() {
            const q = (document.getElementById('gemSearch').value || '').toUpperCase();
            const rows = document.querySelectorAll('#gemTable tbody tr.clickable-row');
            rows.forEach((tr) => {
                const text = tr.innerText.toUpperCase();
                tr.style.display = text.indexOf(q) > -1 ? '' : 'none';
            });
        }

        function openInfoModal(row) {
            currentSelectedRow = row;
            document.getElementById('info_org_name').textContent = row.org_name || row.gem_id || 'GeM Record';
            document.getElementById('info_gem_id').textContent = row.gem_id || '-';
            document.getElementById('info_gem_password').textContent = row.gem_password || '-';
            document.getElementById('info_remarks').textContent = row.remarks || '-';

            document.getElementById('infoEditBtn').onclick = function() {
                closeModal('infoModal');
                openEditModal(currentSelectedRow);
            };

            document.getElementById('infoModal').style.display = 'block';
        }

        function openAddModal() {
            document.getElementById('modalTitle').textContent = 'Add GeM Record';
            document.getElementById('f_id').value = '0';
            document.getElementById('f_org_name').value = '';
            document.getElementById('f_gem_id').value = '';
            document.getElementById('f_gem_password').value = '';
            document.getElementById('f_remarks').value = '';
            document.getElementById('gemModal').style.display = 'block';
        }

        function openEditModal(row) {
            if (!row) return;
            document.getElementById('modalTitle').textContent = 'Edit GeM Record';
            document.getElementById('f_id').value = row.id || 0;
            document.getElementById('f_org_name').value = row.org_name || '';
            document.getElementById('f_gem_id').value = row.gem_id || '';
            document.getElementById('f_gem_password').value = row.gem_password || '';
            document.getElementById('f_remarks').value = row.remarks || '';
            document.getElementById('gemModal').style.display = 'block';
        }

        function openCsvModal() {
            document.getElementById('csvModal').style.display = 'block';
        }

        function closeModal(modalId) {
            const el = document.getElementById(modalId);
            if (el) el.style.display = 'none';
        }

        function togglePwd(btn) {
            const box = btn.closest('.pwd-box');
            const span = box ? box.querySelector('.pwd-mask') : null;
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
            ['summaryModal', 'infoModal', 'gemModal', 'csvModal'].forEach((id) => {
                const m = document.getElementById(id);
                if (event.target === m) {
                    m.style.display = 'none';
                }
            });
        };

        function toggleMenu(menuId, chevronId) {
            const menu = document.getElementById(menuId);
            const chevron = document.getElementById(chevronId);
            if (menu) menu.classList.toggle('show-menu');
            if (chevron) chevron.classList.toggle('rotate-chevron');
        }
    </script>
</body>

</html>
