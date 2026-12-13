<?php
session_start();
include('../db.php');
date_default_timezone_set('Asia/Kolkata');

if (!isset($_SESSION['user']) || ($_SESSION['user']['role'] ?? '') !== 'admin') {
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
            if (($rowAdmin = $resAdmin->fetch_assoc()) && !empty($rowAdmin['name'])) {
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
            if (($rowAdmin = $resAdmin->fetch_assoc()) && !empty($rowAdmin['name'])) {
                $adminName = $rowAdmin['name'];
            }
            $stmtAdmin->close();
        }
    }

    $conn->query("CREATE TABLE IF NOT EXISTS `gst_client_records` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `record_code` VARCHAR(32) DEFAULT NULL,
        `return_ay` VARCHAR(20) NOT NULL DEFAULT '2026-27',
        `sl_no` VARCHAR(32) DEFAULT NULL,
        `client_name` VARCHAR(255) NOT NULL DEFAULT '',
        `trade_name` VARCHAR(255) NOT NULL DEFAULT '',
        `appl_date` VARCHAR(100) NOT NULL DEFAULT '',
        `trn_no` VARCHAR(100) NOT NULL DEFAULT '',
        `arn_no` VARCHAR(100) NOT NULL DEFAULT '',
        `email_id` VARCHAR(255) NOT NULL DEFAULT '',
        `mobile_no` VARCHAR(50) NOT NULL DEFAULT '',
        `gstin` VARCHAR(32) NOT NULL DEFAULT '',
        `gst_type` VARCHAR(100) NOT NULL DEFAULT '',
        `app_14a` VARCHAR(100) NOT NULL DEFAULT '',
        `portal_id` VARCHAR(150) NOT NULL DEFAULT '',
        `portal_password` VARCHAR(255) NOT NULL DEFAULT '',
        `eway_bill` VARCHAR(150) NOT NULL DEFAULT '',
        `password_2` VARCHAR(255) NOT NULL DEFAULT '',
        `notes_remarks` TEXT DEFAULT NULL,
        `created_by` VARCHAR(255) DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_return_ay` (`return_ay`),
        KEY `idx_gstin` (`gstin`),
        KEY `idx_trn_no` (`trn_no`),
        KEY `idx_arn_no` (`arn_no`),
        KEY `idx_sl_no` (`sl_no`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");
}

$initials = strtoupper(substr(trim((string)$adminName), 0, 1) ?: 'A');

function cleanUtf8($val): string {
    if (!is_string($val)) {
        if ($val === null) return '';
        $val = (string)$val;
    }
    $val = preg_replace('/^\xEF\xBB\xBF/', '', $val) ?? $val;
    if (function_exists('mb_convert_encoding')) {
        $val = mb_convert_encoding($val, 'UTF-8', 'UTF-8');
    }
    if (function_exists('iconv')) {
        $converted = @iconv('UTF-8', 'UTF-8//IGNORE', $val);
        if ($converted !== false) {
            $val = $converted;
        }
    }
    return trim($val);
}

function normalizeYear(string $raw, string $fallback = '2026-27'): string {
    $val = strtoupper(cleanUtf8($raw));
    if ($val === 'ALL') {
        return 'ALL';
    }
    if (preg_match('/^(20\d{2})\s*[-–\/]\s*(\d{2})$/', $val, $m)) {
        return $m[1] . '-' . $m[2];
    }
    if (preg_match('/^(20\d{2})\s*[-–\/]\s*(20\d{2})$/', $val, $m)) {
        return $m[1] . '-' . substr($m[2], -2);
    }
    if (preg_match('/^(\d{2})\s*[-–\/]\s*(\d{2})$/', $val, $m)) {
        return '20' . $m[1] . '-' . $m[2];
    }
    if (preg_match('/^(20\d{2})$/', $val, $m)) {
        $yr = (int)$m[1];
        return sprintf('%d-%02d', $yr, ($yr + 1) % 100);
    }
    if (preg_match('/^(\d{2})$/', $val, $m)) {
        $yr = 2000 + (int)$m[1];
        return sprintf('%d-%02d', $yr, ($yr + 1) % 100);
    }
    return $fallback;
}

function normalizeHeader(string $h): string {
    $h = strtolower(cleanUtf8($h));
    return preg_replace('/[^a-z0-9]+/', '_', $h) ?? '';
}

function readSpreadsheetRows(string $filePath, string $ext): array {
    $ext = strtolower($ext);
    $rows = [];

    if ($ext !== 'xlsx') {
        $handle = fopen($filePath, 'rb');
        if (!$handle) {
            throw new RuntimeException('Unable to open uploaded file.');
        }
        while (($rawCols = fgetcsv($handle)) !== false) {
            $rows[] = array_map('cleanUtf8', $rawCols);
        }
        fclose($handle);
        return $rows;
    }

    if (!class_exists('ZipArchive')) {
        throw new RuntimeException('ZipArchive is not enabled in PHP; please save the Excel file as CSV UTF-8 (.csv).');
    }

    $zip = new ZipArchive();
    if ($zip->open($filePath) !== true) {
        throw new RuntimeException('Unable to read the .xlsx archive.');
    }

    $sharedStrings = [];
    $ssXml = $zip->getFromName('xl/sharedStrings.xml');
    if ($ssXml !== false) {
        $sx = @simplexml_load_string($ssXml);
        if ($sx) {
            foreach ($sx->si as $si) {
                $text = '';
                if (isset($si->t)) {
                    $text .= (string)$si->t;
                }
                foreach ($si->r as $run) {
                    $text .= (string)$run->t;
                }
                $sharedStrings[] = cleanUtf8($text);
            }
        }
    }

    $sheetXml = $zip->getFromName('xl/worksheets/sheet1.xml');
    $zip->close();
    if ($sheetXml === false) {
        throw new RuntimeException('Worksheet 1 not found inside the Excel file.');
    }

    $sh = @simplexml_load_string($sheetXml);
    if (!$sh || !isset($sh->sheetData->row)) {
        return $rows;
    }

    $colToIndex = static function (string $cellRef): int {
        if (!preg_match('/^([A-Z]+)/i', $cellRef, $m)) {
            return 0;
        }
        $letters = strtoupper($m[1]);
        $idx = 0;
        for ($i = 0, $len = strlen($letters); $i < $len; $i++) {
            $idx = $idx * 26 + (ord($letters[$i]) - 64);
        }
        return max(0, $idx - 1);
    };

    foreach ($sh->sheetData->row as $rowNode) {
        $line = [];
        foreach ($rowNode->c as $cell) {
            $ref = (string)($cell['r'] ?? '');
            $colIdx = $colToIndex($ref);
            $type = (string)($cell['t'] ?? '');
            $val = '';

            if ($type === 's') {
                $sIdx = (int)($cell->v ?? -1);
                $val = $sharedStrings[$sIdx] ?? '';
            } elseif ($type === 'inlineStr' && isset($cell->is->t)) {
                $val = (string)$cell->is->t;
            } else {
                $val = (string)($cell->v ?? '');
            }

            $line[$colIdx] = cleanUtf8($val);
        }

        if (!empty($line)) {
            ksort($line);
            $maxIdx = max(array_keys($line));
            $dense = [];
            for ($c = 0; $c <= $maxIdx; $c++) {
                $dense[] = $line[$c] ?? '';
            }
            $rows[] = $dense;
        }
    }

    return $rows;
}

function redirectWithFlash(string $yr, string $success = '', string $error = ''): void {
    if ($success !== '') {
        $_SESSION['gst_flash_success'] = $success;
    }
    if ($error !== '') {
        $_SESSION['gst_flash_error'] = $error;
    }
    header("Location: gst-tracker.php?yr=" . urlencode($yr));
    exit();
}

$defaultYearsDesc = ['2027-28', '2026-27', '2025-26', '2024-25'];
$selectedYear = normalizeYear((string)($_GET['yr'] ?? ($_GET['ay'] ?? ($_POST['return_ay'] ?? 'ALL'))), 'ALL');

$flashSuccess = (string)($_SESSION['gst_flash_success'] ?? '');
$flashError   = (string)($_SESSION['gst_flash_error'] ?? '');
unset($_SESSION['gst_flash_success'], $_SESSION['gst_flash_error']);

// Export CSV for Selected Year or All Years (sorted Year descending)
if (isset($_GET['download_gst']) && $_GET['download_gst'] === '1') {
    $exportRows = [];
    if (isset($conn) && $conn instanceof mysqli) {
        if ($selectedYear === 'ALL') {
            $resExp = $conn->query("SELECT * FROM `gst_client_records` ORDER BY `return_ay` DESC, `id` ASC");
            if ($resExp) {
                while ($r = $resExp->fetch_assoc()) {
                    $exportRows[] = $r;
                }
            }
        } else {
            $stmtExp = $conn->prepare("SELECT * FROM `gst_client_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
            if ($stmtExp) {
                $stmtExp->bind_param("s", $selectedYear);
                $stmtExp->execute();
                $resExp = $stmtExp->get_result();
                if ($resExp) {
                    while ($r = $resExp->fetch_assoc()) {
                        $exportRows[] = $r;
                    }
                }
                $stmtExp->close();
            }
        }
    }

    $fileLabel = $selectedYear === 'ALL' ? 'all_years_desc' : preg_replace('/[^a-zA-Z0-9_-]/', '', $selectedYear);
    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="gst_clients_' . $fileLabel . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, [
        'Sl No.', 'NAME', 'TRADE NAME', 'APPL. DATE', 'TRN NO', 'ARN NO',
        'EMAIL ID', 'MOBILE NO.', 'GSTIN', 'TYPE', '14A App.',
        'ID', 'Password', 'EWAY BILL', 'PASSWORD2', 'YEAR', 'Remarks'
    ]);
    foreach ($exportRows as $r) {
        fputcsv($out, [
            $r['sl_no'] ?? '',
            $r['client_name'] ?? '',
            $r['trade_name'] ?? '',
            $r['appl_date'] ?? '',
            $r['trn_no'] ?? '',
            $r['arn_no'] ?? '',
            $r['email_id'] ?? '',
            $r['mobile_no'] ?? '',
            $r['gstin'] ?? '',
            $r['gst_type'] ?? '',
            $r['app_14a'] ?? '',
            $r['portal_id'] ?? '',
            $r['portal_password'] ?? '',
            $r['eway_bill'] ?? '',
            $r['password_2'] ?? '',
            $r['return_ay'] ?? '',
            $r['notes_remarks'] ?? '',
        ]);
    }
    fclose($out);
    exit();
}

// Delete Single Record by ID
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['delete_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $delId = (int)($_POST['delete_id'] ?? 0);
    if ($delId > 0) {
        $stmtDel = $conn->prepare("DELETE FROM `gst_client_records` WHERE `id` = ? LIMIT 1");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            if ($stmtDel->execute() && $stmtDel->affected_rows > 0) {
                $stmtDel->close();
                redirectWithFlash($selectedYear, "Deleted GST client record #{$delId}.");
            }
            $stmtDel->close();
        }
        redirectWithFlash($selectedYear, '', "Could not delete record #{$delId}.");
    }
}

// Add Row Manually
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['add_manual_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackYr = $selectedYear === 'ALL' ? '2026-27' : $selectedYear;
    $rowYr      = normalizeYear((string)($_POST['return_ay'] ?? $fallbackYr), $fallbackYr);
    $slNo       = cleanUtf8($_POST['sl_no'] ?? '');
    $name       = strtoupper(cleanUtf8($_POST['client_name'] ?? ''));
    $tradeName  = strtoupper(cleanUtf8($_POST['trade_name'] ?? ''));
    $applDate   = cleanUtf8($_POST['appl_date'] ?? '');
    $trnNo      = strtoupper(cleanUtf8($_POST['trn_no'] ?? ''));
    $arnNo      = strtoupper(cleanUtf8($_POST['arn_no'] ?? ''));
    $emailId    = strtolower(cleanUtf8($_POST['email_id'] ?? ''));
    $mobileNo   = cleanUtf8($_POST['mobile_no'] ?? '');
    $gstin      = strtoupper(cleanUtf8($_POST['gstin'] ?? ''));
    $gstType    = strtoupper(cleanUtf8($_POST['gst_type'] ?? ''));
    $app14a     = cleanUtf8($_POST['app_14a'] ?? '');
    $portalId   = cleanUtf8($_POST['portal_id'] ?? '');
    $portalPwd  = cleanUtf8($_POST['portal_password'] ?? '');
    $ewayBill   = cleanUtf8($_POST['eway_bill'] ?? '');
    $password2  = cleanUtf8($_POST['password_2'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');

    $hasVal = (
        $slNo !== '' || $name !== '' || $tradeName !== '' || $applDate !== '' ||
        $trnNo !== '' || $arnNo !== '' || $emailId !== '' || $mobileNo !== '' ||
        $gstin !== '' || $gstType !== '' || $app14a !== '' || $portalId !== '' ||
        $portalPwd !== '' || $ewayBill !== '' || $password2 !== '' || $notes !== ''
    );
    $targetYr = $selectedYear === 'ALL' ? 'ALL' : $rowYr;

    if (!$hasVal) {
        redirectWithFlash($targetYr, '', "Enter at least one field before saving.");
    } else {
        $stmtIns = $conn->prepare("
            INSERT INTO `gst_client_records`
            (`return_ay`, `sl_no`, `client_name`, `trade_name`, `appl_date`, `trn_no`, `arn_no`,
             `email_id`, `mobile_no`, `gstin`, `gst_type`, `app_14a`, `portal_id`,
             `portal_password`, `eway_bill`, `password_2`, `notes_remarks`, `created_by`)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        if ($stmtIns) {
            $stmtIns->bind_param(
                "ssssssssssssssssss",
                $rowYr, $slNo, $name, $tradeName, $applDate, $trnNo, $arnNo,
                $emailId, $mobileNo, $gstin, $gstType, $app14a, $portalId,
                $portalPwd, $ewayBill, $password2, $notes, $adminName
            );
            if ($stmtIns->execute()) {
                $stmtIns->close();
                redirectWithFlash($targetYr, "Saved GST client record for {$rowYr}.");
            }
            $errMsg = $stmtIns->error;
            $stmtIns->close();
            redirectWithFlash($targetYr, '', "Could not save entry: " . htmlspecialchars($errMsg));
        }
    }
}

// Import CSV / XLSX File (supports year column or selected year)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['import_gst_csv'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackYr = $selectedYear === 'ALL' ? '2026-27' : $selectedYear;
    $impYr = normalizeYear((string)($_POST['return_ay'] ?? $fallbackYr), $fallbackYr);
    $targetYr = $selectedYear === 'ALL' ? 'ALL' : $impYr;

    if (!isset($_FILES['sheet_file']) || ($_FILES['sheet_file']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        redirectWithFlash($targetYr, '', "Please choose or drop a valid CSV or Excel (.xlsx) file to import.");
    } else {
        $tmpPath = (string)$_FILES['sheet_file']['tmp_name'];
        $origName = (string)$_FILES['sheet_file']['name'];
        $ext = strtolower(pathinfo($origName, PATHINFO_EXTENSION));

        if (!in_array($ext, ['csv', 'txt', 'xlsx'], true)) {
            redirectWithFlash($targetYr, '', "Only .csv and .xlsx files are allowed for import.");
        } else {
            try {
                $allRows = readSpreadsheetRows($tmpPath, $ext);
                $colMap = [
                    'sl_no'           => 0,
                    'client_name'     => 1,
                    'trade_name'      => 2,
                    'appl_date'       => 3,
                    'trn_no'          => 4,
                    'arn_no'          => 5,
                    'email_id'        => 6,
                    'mobile_no'       => 7,
                    'gstin'           => 8,
                    'gst_type'        => 9,
                    'app_14a'         => 10,
                    'portal_id'       => 11,
                    'portal_password' => 12,
                    'eway_bill'       => 13,
                    'password_2'      => 14,
                    'return_ay'       => -1,
                    'notes_remarks'   => -1,
                ];

                $headerFound = false;
                $insertedCount = 0;

                $stmtImp = $conn->prepare("
                    INSERT INTO `gst_client_records`
                    (`return_ay`, `sl_no`, `client_name`, `trade_name`, `appl_date`, `trn_no`, `arn_no`,
                     `email_id`, `mobile_no`, `gstin`, `gst_type`, `app_14a`, `portal_id`,
                     `portal_password`, `eway_bill`, `password_2`, `notes_remarks`, `created_by`)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                ");

                foreach ($allRows as $cols) {
                    if (trim(implode('', $cols)) === '') {
                        continue;
                    }

                    if (!$headerFound) {
                        $normCells = array_map('normalizeHeader', $cols);
                        $hasGstMarker = in_array('gstin', $normCells, true)
                            || in_array('trn_no', $normCells, true)
                            || in_array('arn_no', $normCells, true)
                            || in_array('trade_name', $normCells, true);

                        if ($hasGstMarker) {
                            $headerFound = true;
                            foreach ($normCells as $idx => $key) {
                                if (in_array($key, ['sl_no', 's_no', 'sno', 'sr_no', 'sl'], true)) {
                                    $colMap['sl_no'] = $idx;
                                } elseif (in_array($key, ['name', 'client_name', 'applicant_name'], true)) {
                                    $colMap['client_name'] = $idx;
                                } elseif (in_array($key, ['trade_name', 'enterprise_name', 'firm_name'], true)) {
                                    $colMap['trade_name'] = $idx;
                                } elseif (in_array($key, ['appl_date', 'application_date', 'date'], true)) {
                                    $colMap['appl_date'] = $idx;
                                } elseif (in_array($key, ['trn_no', 'trn'], true)) {
                                    $colMap['trn_no'] = $idx;
                                } elseif (in_array($key, ['arn_no', 'arn'], true)) {
                                    $colMap['arn_no'] = $idx;
                                } elseif (in_array($key, ['email_id', 'email', 'e_mail', 'mail'], true)) {
                                    $colMap['email_id'] = $idx;
                                } elseif (in_array($key, ['mobile_no', 'mobile', 'phone', 'contact'], true)) {
                                    $colMap['mobile_no'] = $idx;
                                } elseif (in_array($key, ['gstin', 'gst_no', 'gst_number'], true)) {
                                    $colMap['gstin'] = $idx;
                                } elseif (in_array($key, ['type', 'gst_type', 'registration_type'], true)) {
                                    $colMap['gst_type'] = $idx;
                                } elseif (in_array($key, ['14a_app', 'app_14a', '14a'], true)) {
                                    $colMap['app_14a'] = $idx;
                                } elseif (in_array($key, ['id', 'user_id', 'login_id', 'portal_id'], true)) {
                                    $colMap['portal_id'] = $idx;
                                } elseif (in_array($key, ['password', 'portal_password', 'pwd'], true)) {
                                    $colMap['portal_password'] = $idx;
                                } elseif (in_array($key, ['eway_bill', 'e_way_bill', 'eway'], true)) {
                                    $colMap['eway_bill'] = $idx;
                                } elseif (in_array($key, ['password2', 'password_2', 'pwd2'], true)) {
                                    $colMap['password_2'] = $idx;
                                } elseif (in_array($key, ['year', 'fy', 'ay', 'financial_year', 'assessment_year', 'return_ay'], true)) {
                                    $colMap['return_ay'] = $idx;
                                } elseif (in_array($key, ['remarks', 'notes', 'note'], true)) {
                                    $colMap['notes_remarks'] = $idx;
                                }
                            }
                        }
                        continue;
                    }

                    $getC = static fn(string $f): string => ($colMap[$f] >= 0 && isset($cols[$colMap[$f]])) ? $cols[$colMap[$f]] : '';
                    $slNo       = $getC('sl_no');
                    $name       = strtoupper($getC('client_name'));
                    $tradeName  = strtoupper($getC('trade_name'));
                    $applDate   = $getC('appl_date');
                    $trnNo      = strtoupper($getC('trn_no'));
                    $arnNo      = strtoupper($getC('arn_no'));
                    $emailId    = strtolower($getC('email_id'));
                    $mobileNo   = $getC('mobile_no');
                    $gstin      = strtoupper($getC('gstin'));
                    $gstType    = strtoupper($getC('gst_type'));
                    $app14a     = $getC('app_14a');
                    $portalId   = $getC('portal_id');
                    $portalPwd  = $getC('portal_password');
                    $ewayBill   = $getC('eway_bill');
                    $password2  = $getC('password_2');
                    $rawYearCol = $getC('return_ay');
                    $notes      = $getC('notes_remarks');

                    $derivedYr = $rawYearCol !== '' ? normalizeYear($rawYearCol, $impYr) : $impYr;

                    if (
                        $slNo === '' && $name === '' && $tradeName === '' && $applDate === '' &&
                        $trnNo === '' && $arnNo === '' && $emailId === '' && $mobileNo === '' &&
                        $gstin === '' && $gstType === '' && $app14a === '' && $portalId === '' &&
                        $portalPwd === '' && $ewayBill === '' && $password2 === '' && $notes === ''
                    ) {
                        continue;
                    }

                    if ($stmtImp) {
                        $stmtImp->bind_param(
                            "ssssssssssssssssss",
                            $derivedYr, $slNo, $name, $tradeName, $applDate, $trnNo, $arnNo,
                            $emailId, $mobileNo, $gstin, $gstType, $app14a, $portalId,
                            $portalPwd, $ewayBill, $password2, $notes, $adminName
                        );
                        if ($stmtImp->execute()) {
                            $insertedCount++;
                        }
                    }
                }

                if ($stmtImp) {
                    $stmtImp->close();
                }
                redirectWithFlash($targetYr, "Imported {$insertedCount} GST client record(s) from {$origName}.");
            } catch (Throwable $ex) {
                redirectWithFlash($targetYr, '', htmlspecialchars(cleanUtf8($ex->getMessage())));
            }
        }
    }
}

// Full Row Edit Save
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['add_manual_row'] ?? '') !== '1' && ($_POST['update_full_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackYr = $selectedYear === 'ALL' ? '2026-27' : $selectedYear;
    $rowId      = (int)($_POST['row_id'] ?? 0);
    $rowYr      = normalizeYear((string)($_POST['return_ay'] ?? $fallbackYr), $fallbackYr);
    $slNo       = cleanUtf8($_POST['sl_no'] ?? '');
    $name       = strtoupper(cleanUtf8($_POST['client_name'] ?? ''));
    $tradeName  = strtoupper(cleanUtf8($_POST['trade_name'] ?? ''));
    $applDate   = cleanUtf8($_POST['appl_date'] ?? '');
    $trnNo      = strtoupper(cleanUtf8($_POST['trn_no'] ?? ''));
    $arnNo      = strtoupper(cleanUtf8($_POST['arn_no'] ?? ''));
    $emailId    = strtolower(cleanUtf8($_POST['email_id'] ?? ''));
    $mobileNo   = cleanUtf8($_POST['mobile_no'] ?? '');
    $gstin      = strtoupper(cleanUtf8($_POST['gstin'] ?? ''));
    $gstType    = strtoupper(cleanUtf8($_POST['gst_type'] ?? ''));
    $app14a     = cleanUtf8($_POST['app_14a'] ?? '');
    $portalId   = cleanUtf8($_POST['portal_id'] ?? '');
    $portalPwd  = cleanUtf8($_POST['portal_password'] ?? '');
    $ewayBill   = cleanUtf8($_POST['eway_bill'] ?? '');
    $password2  = cleanUtf8($_POST['password_2'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');

    if ($rowId > 0) {
        $stmtUpd = $conn->prepare("
            UPDATE `gst_client_records`
            SET `return_ay` = ?, `sl_no` = ?, `client_name` = ?, `trade_name` = ?,
                `appl_date` = ?, `trn_no` = ?, `arn_no` = ?, `email_id` = ?,
                `mobile_no` = ?, `gstin` = ?, `gst_type` = ?, `app_14a` = ?,
                `portal_id` = ?, `portal_password` = ?, `eway_bill` = ?,
                `password_2` = ?, `notes_remarks` = ?
            WHERE `id` = ?
            LIMIT 1
        ");
        if ($stmtUpd) {
            $stmtUpd->bind_param(
                "sssssssssssssssssi",
                $rowYr, $slNo, $name, $tradeName, $applDate, $trnNo, $arnNo,
                $emailId, $mobileNo, $gstin, $gstType, $app14a, $portalId,
                $portalPwd, $ewayBill, $password2, $notes, $rowId
            );
            if ($stmtUpd->execute()) {
                $stmtUpd->close();
                redirectWithFlash($selectedYear, "Saved updated GST client record #{$rowId}.");
            }
            $errMsg = $stmtUpd->error;
            $stmtUpd->close();
            redirectWithFlash($selectedYear, '', "Could not update row: " . htmlspecialchars($errMsg));
        }
    }
}

$yearOptionsSet = [];
foreach ($defaultYearsDesc as $dy) {
    $yearOptionsSet[$dy] = true;
}
if ($selectedYear !== 'ALL') {
    $yearOptionsSet[$selectedYear] = true;
}

$records = [];
if (isset($conn) && $conn instanceof mysqli) {
    $yrRes = $conn->query("SELECT DISTINCT `return_ay` FROM `gst_client_records` WHERE `return_ay` != ''");
    if ($yrRes) {
        while ($rYr = $yrRes->fetch_assoc()) {
            $norm = normalizeYear((string)($rYr['return_ay'] ?? ''), '');
            if ($norm !== '' && $norm !== 'ALL') {
                $yearOptionsSet[$norm] = true;
            }
        }
    }

    if ($selectedYear === 'ALL') {
        $resRec = $conn->query("SELECT * FROM `gst_client_records` ORDER BY `return_ay` DESC, `id` ASC");
        if ($resRec) {
            while ($row = $resRec->fetch_assoc()) {
                $cleanRow = [];
                foreach ($row as $k => $v) {
                    $cleanRow[$k] = cleanUtf8($v);
                }
                $cleanRow['return_ay'] = normalizeYear($cleanRow['return_ay'], '2026-27');
                $cleanRow['id'] = (int)($row['id'] ?? 0);
                $records[] = $cleanRow;
            }
        }
    } else {
        $stmtRec = $conn->prepare("SELECT * FROM `gst_client_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
        if ($stmtRec) {
            $stmtRec->bind_param("s", $selectedYear);
            $stmtRec->execute();
            $resRec = $stmtRec->get_result();
            if ($resRec) {
                while ($row = $resRec->fetch_assoc()) {
                    $cleanRow = [];
                    foreach ($row as $k => $v) {
                        $cleanRow[$k] = cleanUtf8($v);
                    }
                    $cleanRow['return_ay'] = normalizeYear($cleanRow['return_ay'], $selectedYear);
                    $cleanRow['id'] = (int)($row['id'] ?? 0);
                    $records[] = $cleanRow;
                }
            }
            $stmtRec->close();
        }
    }
}

$yearList = array_keys($yearOptionsSet);
usort($yearList, static function (string $a, string $b): int {
    $yrA = (int)substr($a, 0, 4);
    $yrB = (int)substr($b, 0, 4);
    if ($yrA !== $yrB) {
        return $yrB <=> $yrA;
    }
    return strcmp($b, $a);
});

usort($records, static function (array $a, array $b): int {
    $ayA = (string)($a['return_ay'] ?? '');
    $ayB = (string)($b['return_ay'] ?? '');
    $yrA = (int)substr($ayA, 0, 4);
    $yrB = (int)substr($ayB, 0, 4);
    if ($yrA !== $yrB) {
        return $yrB <=> $yrA;
    }
    $cmp = strcmp($ayB, $ayA);
    if ($cmp !== 0) {
        return $cmp;
    }
    return ((int)($a['id'] ?? 0)) <=> ((int)($b['id'] ?? 0));
});

$totalRecords = count($records);
$gstinCount = 0;
$missingGstinCount = 0;
$trnArnCount = 0;
$portalCredCount = 0;
$ewayBillCount = 0;

foreach ($records as &$rec) {
    $hasGstin = ($rec['gstin'] !== '');
    $hasTrnArn = ($rec['trn_no'] !== '' || $rec['arn_no'] !== '');
    $hasPortal = ($rec['portal_id'] !== '' || $rec['portal_password'] !== '');
    $hasEway = ($rec['eway_bill'] !== '' || $rec['password_2'] !== '');

    $rec['_has_gstin'] = $hasGstin ? 1 : 0;
    $rec['_has_trn_arn'] = $hasTrnArn ? 1 : 0;
    $rec['_has_portal'] = $hasPortal ? 1 : 0;
    $rec['_has_eway'] = $hasEway ? 1 : 0;

    if ($hasGstin) $gstinCount++; else $missingGstinCount++;
    if ($hasTrnArn) $trnArnCount++;
    if ($hasPortal) $portalCredCount++;
    if ($hasEway) $ewayBillCount++;
}
unset($rec);

$gstinPct = $totalRecords > 0 ? number_format(($gstinCount / $totalRecords) * 100, 1) : '0.0';
$trnArnPct = $totalRecords > 0 ? number_format(($trnArnCount / $totalRecords) * 100, 1) : '0.0';
$portalPct = $totalRecords > 0 ? number_format(($portalCredCount / $totalRecords) * 100, 1) : '0.0';
$ewayPct = $totalRecords > 0 ? number_format(($ewayBillCount / $totalRecords) * 100, 1) : '0.0';
$modalDefaultYear = $selectedYear === 'ALL' ? '2026-27' : $selectedYear;

$recordsJson = json_encode(
    $records,
    JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
    | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
);
if (!is_string($recordsJson) || $recordsJson === '') {
    $recordsJson = '[]';
}

$modalDefaultYearJson = json_encode(
    cleanUtf8($modalDefaultYear),
    JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
    | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
);
if (!is_string($modalDefaultYearJson) || $modalDefaultYearJson === '') {
    $modalDefaultYearJson = '"2026-27"';
}
?>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>GST Clients Tracker | KKA Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        :root {
            --navy-dark: #051b34;
            --navy: #0b3c74;
            --navy-light: #155297;
            --orange: #ff8c00;
            --orange-glow: rgba(255, 140, 0, 0.15);
            --sidebar-bg: #062241;
            --sidebar-hover: rgba(255, 255, 255, 0.06);
            --bg: #f3f6fc;
            --card-bg: #ffffff;
            --text-main: #0f172a;
            --text-muted: #64748b;
            --danger: #ef4444;
            --danger-bg: #fef2f2;
            --success: #10b981;
            --success-bg: #ecfdf5;
            --border: #e2e8f0;
            --shadow-sm: 0 2px 8px rgba(11, 60, 116, 0.04);
            --shadow-md: 0 10px 25px -5px rgba(11, 60, 116, 0.08);
            --shadow-lg: 0 20px 30px -10px rgba(11, 60, 116, 0.14);
        }

        * { box-sizing: border-box; }

        body {
            display: flex;
            margin: 0;
            background: var(--bg);
            font-family: 'Plus Jakarta Sans', sans-serif;
            color: var(--text-main);
            min-height: 100vh;
        }

        /* ================= SIDEBAR ================= */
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
            scrollbar-color: var(--orange) var(--sidebar-bg);
            z-index: 100;
        }

        .sidebar::-webkit-scrollbar { width: 5px; }
        .sidebar::-webkit-scrollbar-thumb { background-color: var(--orange); border-radius: 10px; }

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
            box-shadow: 0 4px 12px rgba(255, 140, 0, 0.3);
        }

        .brand-header h2 { font-size: 15px; color: #ffffff; margin: 0; font-weight: 700; line-height: 1.3; }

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

        .profile-avatar-wrapper { position: relative; flex-shrink: 0; }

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

        .profile-info strong { display: block; font-size: 13px; color: #ffffff; font-weight: 600; }
        .profile-info span { font-size: 11px; color: var(--orange); font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }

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

        .sidebar a:hover, .sidebar a.active {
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
            background: rgba(0, 0, 0, 0.15);
            margin: 2px 0 6px 10px;
            border-radius: 10px;
            padding: 4px 0;
            border-left: 2px solid rgba(255, 140, 0, 0.3);
        }

        .dropdown-content a { padding: 9px 14px; font-size: 12.5px; margin-bottom: 0; border-radius: 0; }
        .dropdown-content a:hover, .dropdown-content a.active { border-left: none; background: rgba(255, 255, 255, 0.05); color: var(--orange); padding-left: 14px; }
        .show-menu { display: block !important; }
        .rotate-chevron { transform: rotate(180deg); }

        /* ================= MAIN WORKSPACE ================= */
        .main { margin-left: 280px; width: calc(100% - 280px); min-height: 100vh; display: flex; flex-direction: column; }

        .admin-top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(12px);
            padding: 14px 40px;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 90;
            box-shadow: var(--shadow-sm);
        }

        .brand-section h1 { margin: 0; font-size: 20px; color: var(--text-main); font-weight: 800; }
        .welcome-text { font-size: 12.5px; color: var(--text-muted); margin-top: 1px; font-weight: 500; }
        .header-right-group { display: flex; align-items: center; gap: 16px; }

        .header-clock {
            display: flex;
            align-items: center;
            gap: 10px;
            background: #ffffff;
            padding: 8px 16px;
            border-radius: 12px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
        }

        .clock-icon i { color: var(--orange); font-size: 16px; }
        .clock-display { display: flex; flex-direction: column; }
        .clock-display span { font-size: 9.5px; text-transform: uppercase; color: var(--text-muted); font-weight: 700; }
        .clock-display strong { font-size: 12.5px; color: var(--text-main); font-weight: 700; }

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

        .header-user-name { font-size: 12.5px; font-weight: 700; color: var(--navy); }

        .header-logout-icon {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--danger-bg);
            color: var(--danger);
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            font-size: 13px;
            transition: all 0.2s;
        }

        .header-logout-icon:hover { background: var(--danger); color: white; transform: scale(1.05); }

        .content-body { padding: 28px 36px; flex: 1; }

        .alert-success {
            background: var(--success-bg);
            border: 1px solid #a7f3d0;
            color: #065f46;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 20px;
        }

        .alert-error {
            background: var(--danger-bg);
            border: 1px solid #fecaca;
            color: #991b1b;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 20px;
        }

        /* ================= CLICKABLE TOP METRICS CARDS ================= */
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 16px;
            margin-bottom: 22px;
        }

        .metric-card {
            background: var(--card-bg);
            padding: 18px 20px;
            border-radius: 18px;
            box-shadow: var(--shadow-sm);
            border: 1.5px solid var(--border);
            transition: all 0.22s;
            position: relative;
            overflow: hidden;
            cursor: pointer;
            text-align: left;
            font-family: inherit;
            user-select: none;
        }

        .metric-card::before { content: ''; position: absolute; top: 0; left: 0; width: 4px; height: 100%; }
        .metric-card.card-navy::before { background: var(--navy); }
        .metric-card.card-active::before { background: var(--success); }
        .metric-card.card-expiring::before { background: var(--orange); }
        .metric-card.card-expired::before { background: var(--danger); }
        .metric-card.card-eway::before { background: #7c3aed; }

        .metric-card:hover { transform: translateY(-3px); box-shadow: var(--shadow-md); border-color: var(--navy); }

        .metric-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; }

        .metric-card span.metric-label {
            font-size: 10.5px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.65px;
            font-weight: 700;
        }

        .metric-icon-box {
            width: 38px;
            height: 38px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 15px;
        }

        .card-navy .metric-icon-box { background: rgba(11, 60, 116, 0.1); color: var(--navy); }
        .card-active .metric-icon-box { background: var(--success-bg); color: var(--success); }
        .card-expiring .metric-icon-box { background: var(--orange-glow); color: var(--orange); }
        .card-expired .metric-icon-box { background: var(--danger-bg); color: var(--danger); }
        .card-eway .metric-icon-box { background: #f3e8ff; color: #7c3aed; }

        .metric-card h2 { margin: 0; font-size: 22px; color: var(--text-main); font-weight: 800; letter-spacing: -0.4px; }

        .metric-sub {
            font-size: 11.5px;
            color: var(--navy);
            margin-top: 6px;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        /* ================= TOOLBAR & IMPORT CARD ================= */
        .toolbar-card {
            background: var(--card-bg);
            padding: 16px 20px;
            border-radius: 16px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }

        .year-select {
            padding: 10px 14px;
            border-radius: 10px;
            border: 1.5px solid var(--border);
            background: #f8fafc;
            color: var(--navy);
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            outline: none;
            cursor: pointer;
        }

        .year-select:focus { border-color: var(--navy); background: #ffffff; }

        .search-wrapper { position: relative; flex-grow: 1; min-width: 220px; }

        .search-wrapper i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-muted);
            font-size: 14px;
        }

        .search-input {
            width: 100%;
            padding: 11px 16px 11px 40px;
            border-radius: 10px;
            border: 1.5px solid var(--border);
            background: #f8fafc;
            font-family: inherit;
            font-size: 13px;
            outline: none;
            transition: all 0.2s;
        }

        .search-input:focus {
            border-color: var(--navy);
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(11, 60, 116, 0.1);
        }

        .btn-export {
            background: var(--success-bg);
            color: #047857;
            border: 1.5px solid #a7f3d0;
            padding: 11px 16px;
            border-radius: 10px;
            cursor: pointer;
            font-family: inherit;
            font-weight: 700;
            font-size: 13px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: all 0.2s;
            white-space: nowrap;
        }

        .btn-export:hover { background: var(--success); color: white; border-color: var(--success); }

        .btn-add-primary {
            background: var(--navy);
            color: white;
            border: none;
            padding: 11px 18px;
            border-radius: 10px;
            cursor: pointer;
            font-family: inherit;
            font-weight: 700;
            font-size: 13px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
            box-shadow: 0 4px 12px rgba(11, 60, 116, 0.2);
            white-space: nowrap;
        }

        .btn-add-primary:hover { background: var(--orange); transform: translateY(-1px); }

        .import-bar {
            background: var(--card-bg);
            border: 1.5px dashed #cbd5e1;
            border-radius: 16px;
            padding: 14px 20px;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
            flex-wrap: wrap;
            box-shadow: var(--shadow-sm);
        }

        .import-bar.dragover { border-color: var(--orange); background: var(--orange-glow); }

        .file-input-styled {
            padding: 8px 12px;
            border-radius: 10px;
            border: 1px solid var(--border);
            background: #f8fafc;
            font-size: 12.5px;
            font-family: inherit;
        }

        /* ================= TABLE CARD & DESIGN ================= */
        .card-table {
            background: var(--card-bg);
            border-radius: 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
        }

        .table-scroll { overflow-x: auto; }

        table.gst-table { width: 100%; border-collapse: separate; border-spacing: 0; white-space: nowrap; }

        table.gst-table thead tr.db-summary-row th {
            background: linear-gradient(90deg, var(--navy-dark), var(--navy));
            color: #ffffff;
            padding: 12px 14px;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 2px solid var(--orange);
            letter-spacing: 0.2px;
        }

        table.gst-table thead tr.col-header-row th {
            text-align: left;
            padding: 14px 14px;
            background: #f8fafc;
            color: var(--navy);
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            font-weight: 800;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 5;
        }

        table.gst-table tbody td {
            padding: 13px 14px;
            border-bottom: 1px solid #eef2f6;
            font-size: 13px;
            vertical-align: middle;
            color: var(--text-main);
        }

        table.gst-table tbody tr:nth-child(even) td { background: #fcfdff; }
        table.gst-table tbody tr:hover td { background: #f1f6fc; }

        .gstin-chip {
            background: #eef2ff;
            color: var(--navy);
            padding: 4px 8px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.4px;
        }

        .pill-badge { display: inline-block; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700; }
        .pill-ok { background: var(--success-bg); color: #047857; border: 1px solid #a7f3d0; }
        .pill-missing { background: var(--orange-glow); color: #b45309; border: 1px solid #fed7aa; }

        .action-group { display: inline-flex; align-items: center; gap: 6px; }

        .action-edit-btn {
            background: rgba(11, 60, 116, 0.08);
            color: var(--navy);
            border: none;
            padding: 7px 11px;
            border-radius: 8px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s;
        }

        .action-edit-btn:hover { background: var(--navy); color: #ffffff; }

        .action-delete-btn {
            background: var(--danger-bg);
            color: var(--danger);
            border: none;
            padding: 7px 11px;
            border-radius: 8px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s;
        }

        .action-delete-btn:hover { background: var(--danger); color: #ffffff; }

        /* ================= MODALS ================= */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(4px);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 1000;
            padding: 18px;
        }

        .modal-overlay.open { display: flex; }

        .modal-content {
            background: var(--card-bg);
            width: 100%;
            max-width: 820px;
            max-height: 90vh;
            overflow-y: auto;
            padding: 28px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
            animation: modalPop 0.22s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .modal-content.modal-wide { max-width: 1160px; }

        @keyframes modalPop {
            0% { transform: scale(0.96); opacity: 0; }
            100% { transform: scale(1); opacity: 1; }
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 16px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border);
        }

        .modal-header h3 { margin: 0; font-size: 17px; color: var(--navy); font-weight: 800; display: flex; align-items: center; gap: 10px; }

        .close-modal-btn {
            background: #f1f5f9;
            border: none;
            width: 34px;
            height: 34px;
            border-radius: 50%;
            cursor: pointer;
            color: var(--text-muted);
            font-size: 15px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s;
            flex-shrink: 0;
        }

        .close-modal-btn:hover { background: var(--danger-bg); color: var(--danger); }

        .modal-toolbar { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; margin-bottom: 14px; }

        .modal-count-pill {
            background: rgba(11, 60, 116, 0.08);
            color: var(--navy);
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
        }

        table.modal-data-table { width: 100%; border-collapse: collapse; font-size: 12.5px; white-space: nowrap; }

        table.modal-data-table th {
            background: #f8fafc;
            color: var(--navy);
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            padding: 10px 12px;
            text-align: left;
            border-bottom: 1px solid var(--border);
        }

        table.modal-data-table td { padding: 10px 12px; border-bottom: 1px solid #eef2f6; vertical-align: middle; }
        table.modal-data-table tbody tr:hover td { background: #f8fafc; }

        .form-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }

        .form-group label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: var(--text-muted);
            margin-bottom: 5px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .modal-content input {
            width: 100%;
            padding: 10px 12px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-size: 13px;
            outline: none;
            background: #f8fafc;
            font-family: inherit;
            transition: all 0.2s;
        }

        .modal-content input:focus {
            border-color: var(--navy);
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(11, 60, 116, 0.1);
        }

        .btn-save {
            background: var(--navy);
            color: white;
            padding: 12px 18px;
            border-radius: 10px;
            border: none;
            cursor: pointer;
            font-family: inherit;
            font-weight: 700;
            font-size: 13.5px;
            margin-top: 18px;
            width: 100%;
            box-shadow: 0 4px 12px rgba(11, 60, 116, 0.2);
            transition: all 0.2s;
        }

        .btn-save:hover { background: var(--navy-light); transform: translateY(-1px); }

        @media (max-width: 1360px) { .metrics-grid { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 1100px) {
            .metrics-grid { grid-template-columns: repeat(2, 1fr); }
            .form-grid { grid-template-columns: repeat(2, 1fr); }
        }

        @media (max-width: 900px) {
            .sidebar { position: static; width: 100%; height: auto; }
            .main { margin-left: 0; width: 100%; }
            body { flex-direction: column; }
            .content-body { padding: 20px 16px; }
            .admin-top-bar { padding: 14px 16px; flex-wrap: wrap; gap: 12px; }
            .metrics-grid, .form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>

<body>

    <!-- Sidebar Navigation -->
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
        <a href="gst-compliance.php"><i class="fas fa-file-invoice-dollar"></i> GST Compliance</a>
        <a href="gst-tracker.php?yr=<?php echo urlencode($selectedYear); ?>" class="active"><i class="fas fa-file-invoice-dollar"></i> GST Clients</a>
        <a href="itr-tracker.php"><i class="fas fa-receipt"></i> ITR Compliance</a>
        <a href="msme-tracker.php"><i class="fas fa-industry"></i> MSME Clients</a>
        <a href="all-messages.php"><i class="fas fa-inbox"></i> Web Inbox</a>
        <a href="../logout.php" style="margin-top:auto; color:#fca5a5;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <!-- Main Workspace -->
    <div class="main">
        <header class="admin-top-bar">
            <div class="brand-section">
                <h1>GST Clients Tracker</h1>
                <div class="welcome-text">All-in-One Year-Wise &bull; <?php echo htmlspecialchars($selectedYear === 'ALL' ? 'All Years (Descending)' : 'Year ' . $selectedYear); ?> &bull; <?php echo (int)$totalRecords; ?> Client(s)</div>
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
            <?php if ($flashSuccess !== ''): ?>
                <div class="alert-success"><?php echo $flashSuccess; ?></div>
            <?php endif; ?>
            <?php if ($flashError !== ''): ?>
                <div class="alert-error"><?php echo $flashError; ?></div>
            <?php endif; ?>

            <!-- Top Summary Cards -->
            <div class="metrics-grid">
                <button type="button" class="metric-card card-navy" onclick="openBoxModal('all')">
                    <div class="metric-header">
                        <span class="metric-label">Total GST Clients</span>
                        <div class="metric-icon-box"><i class="fas fa-file-invoice-dollar"></i></div>
                    </div>
                    <h2><?php echo (int)$totalRecords; ?></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> <?php echo htmlspecialchars($selectedYear === 'ALL' ? 'All Years' : $selectedYear); ?></div>
                </button>

                <button type="button" class="metric-card card-active" onclick="openBoxModal('gstin')">
                    <div class="metric-header">
                        <span class="metric-label">GSTIN Allotted</span>
                        <div class="metric-icon-box"><i class="fas fa-check-circle"></i></div>
                    </div>
                    <h2><?php echo (int)$gstinCount; ?> <span style="font-size:13px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($gstinPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Missing GSTIN: <?php echo (int)$missingGstinCount; ?></div>
                </button>

                <button type="button" class="metric-card card-expiring" onclick="openBoxModal('trn_arn')">
                    <div class="metric-header">
                        <span class="metric-label">TRN / ARN Filed</span>
                        <div class="metric-icon-box"><i class="fas fa-hashtag"></i></div>
                    </div>
                    <h2><?php echo (int)$trnArnCount; ?> <span style="font-size:13px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($trnArnPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Application / Reg reference</div>
                </button>

                <button type="button" class="metric-card card-expired" onclick="openBoxModal('portal')">
                    <div class="metric-header">
                        <span class="metric-label">Portal Logins</span>
                        <div class="metric-icon-box"><i class="fas fa-key"></i></div>
                    </div>
                    <h2><?php echo (int)$portalCredCount; ?> <span style="font-size:13px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($portalPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> GST Portal ID / Password</div>
                </button>

                <button type="button" class="metric-card card-eway" onclick="openBoxModal('eway')">
                    <div class="metric-header">
                        <span class="metric-label">E-Way Credentials</span>
                        <div class="metric-icon-box"><i class="fas fa-truck"></i></div>
                    </div>
                    <h2><?php echo (int)$ewayBillCount; ?> <span style="font-size:13px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($ewayPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> E-Way Bill / Password2</div>
                </button>
            </div>

            <!-- Year Filter, Search & Actions Toolbar -->
            <div class="toolbar-card">
                <form method="get" style="display:flex; align-items:center; gap:8px; margin:0;">
                    <label for="yrSelect" style="font-size:12px; font-weight:700; color:var(--navy);">Year:</label>
                    <select id="yrSelect" name="yr" class="year-select" onchange="this.form.submit()">
                        <option value="ALL" <?php echo $selectedYear === 'ALL' ? 'selected' : ''; ?>>All Years</option>
                        <?php foreach ($yearList as $yrOpt): ?>
                            <option value="<?php echo htmlspecialchars($yrOpt); ?>" <?php echo $yrOpt === $selectedYear ? 'selected' : ''; ?>>
                                <?php echo htmlspecialchars($yrOpt); ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </form>

                <div class="search-wrapper">
                    <i class="fas fa-search"></i>
                    <input type="text" id="tableSearch" class="search-input" placeholder="Search Name, Trade Name, TRN, ARN, GSTIN, Email, Mobile, Portal ID, or Year..." oninput="filterRows()">
                </div>

                <a href="gst-tracker.php?yr=<?php echo urlencode($selectedYear); ?>&download_gst=1" class="btn-export">
                    <i class="fas fa-file-excel"></i> Export CSV
                </a>

                <button type="button" onclick="openAddModal()" class="btn-add-primary">
                    <i class="fas fa-plus"></i> Add GST Client
                </button>
            </div>

            <!-- CSV / Excel (.xlsx) Import Bar -->
            <form method="post" enctype="multipart/form-data" id="importForm">
                <input type="hidden" name="import_gst_csv" value="1">
                <input type="hidden" name="return_ay" value="<?php echo htmlspecialchars($modalDefaultYear); ?>">
                <div id="importDropZone" class="import-bar">
                    <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
                        <i class="fas fa-file-import" style="font-size:18px; color:var(--navy);"></i>
                        <span style="font-size:13px; font-weight:700; color:var(--navy);">Import CSV or Excel (.xlsx):</span>
                        <input type="file" id="sheetFileInput" name="sheet_file" accept=".csv,.txt,.xlsx" class="file-input-styled" required>
                    </div>
                    <button type="submit" class="btn-add-primary">
                        <i class="fas fa-upload"></i> Upload &amp; Import
                    </button>
                </div>
            </form>

            <!-- GST Table Card with Top Summary Row -->
            <div class="card-table">
                <div class="table-scroll">
                    <table class="gst-table">
                        <thead>
                            <tr class="db-summary-row">
                                <th>Summary</th>
                                <th>Clients: <?php echo (int)$totalRecords; ?></th>
                                <th>Trades: <?php echo (int)$totalRecords; ?></th>
                                <th>Appl. Date</th>
                                <th>TRN / ARN: <?php echo (int)$trnArnCount; ?></th>
                                <th>ARN No.</th>
                                <th>Email ID</th>
                                <th>Mobile No.</th>
                                <th>GSTIN: <?php echo (int)$gstinCount; ?> (<?php echo htmlspecialchars($gstinPct); ?>%)</th>
                                <th>Type</th>
                                <th>14A App.</th>
                                <th>IDs: <?php echo (int)$portalCredCount; ?></th>
                                <th>Password</th>
                                <th>E-Way: <?php echo (int)$ewayBillCount; ?></th>
                                <th>Password2</th>
                                <th><?php echo htmlspecialchars($selectedYear === 'ALL' ? 'All Years' : $selectedYear); ?></th>
                                <th>Actions</th>
                            </tr>
                            <tr class="col-header-row">
                                <th>Sl No.</th>
                                <th>NAME</th>
                                <th>TRADE NAME</th>
                                <th>APPL. DATE</th>
                                <th>TRN NO</th>
                                <th>ARN NO</th>
                                <th>EMAIL ID</th>
                                <th>MOBILE NO.</th>
                                <th>GSTIN</th>
                                <th>TYPE</th>
                                <th>14A App.</th>
                                <th>ID</th>
                                <th>Password</th>
                                <th>EWAY BILL</th>
                                <th>PASSWORD2</th>
                                <th>YEAR</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php if (empty($records)): ?>
                                <tr>
                                    <td colspan="17" style="text-align:center; padding:28px; color:var(--text-muted); font-weight:600;">
                                        No GST client records in the database for <?php echo htmlspecialchars($selectedYear === 'ALL' ? 'any year' : $selectedYear); ?>. Click "Add GST Client" or upload a CSV/XLSX file.
                                    </td>
                                </tr>
                            <?php else: ?>
                                <?php foreach ($records as $rec): ?>
                                    <?php
                                    $searchHaystack = strtolower(implode(' ', [
                                        $rec['sl_no'], $rec['client_name'], $rec['trade_name'],
                                        $rec['appl_date'], $rec['trn_no'], $rec['arn_no'],
                                        $rec['email_id'], $rec['mobile_no'], $rec['gstin'],
                                        $rec['gst_type'], $rec['app_14a'], $rec['portal_id'],
                                        $rec['eway_bill'], $rec['return_ay'], $rec['notes_remarks']
                                    ]));
                                    ?>
                                    <tr class="gst-data-row" data-search="<?php echo htmlspecialchars($searchHaystack); ?>">
                                        <td><?php echo htmlspecialchars($rec['sl_no']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['client_name']); ?></strong></td>
                                        <td><?php echo htmlspecialchars($rec['trade_name']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['appl_date']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['trn_no']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['arn_no']); ?></td>
                                        <td>
                                            <?php if ($rec['email_id'] !== ''): ?>
                                                <a href="mailto:<?php echo htmlspecialchars($rec['email_id']); ?>" style="color:var(--navy-light); font-weight:600; text-decoration:none;">
                                                    <?php echo htmlspecialchars($rec['email_id']); ?>
                                                </a>
                                            <?php endif; ?>
                                        </td>
                                        <td><strong><?php echo htmlspecialchars($rec['mobile_no']); ?></strong></td>
                                        <td>
                                            <?php if ($rec['gstin'] !== ''): ?>
                                                <span class="gstin-chip"><?php echo htmlspecialchars($rec['gstin']); ?></span>
                                            <?php else: ?>
                                                <span class="pill-badge pill-missing">Missing</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?php echo htmlspecialchars($rec['gst_type']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['app_14a']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['portal_id']); ?></strong></td>
                                        <td><?php echo htmlspecialchars($rec['portal_password']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['eway_bill']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['password_2']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['return_ay']); ?></strong></td>
                                        <td>
                                            <div class="action-group">
                                                <button type="button" class="action-edit-btn" onclick="openEditModalById(<?php echo (int)$rec['id']; ?>)">
                                                    <i class="fas fa-edit"></i> Edit
                                                </button>
                                                <form method="post" style="margin:0;" onsubmit="return confirm('Delete this GST client record permanently?');">
                                                    <input type="hidden" name="delete_row" value="1">
                                                    <input type="hidden" name="delete_id" value="<?php echo (int)$rec['id']; ?>">
                                                    <input type="hidden" name="return_ay" value="<?php echo htmlspecialchars($selectedYear); ?>">
                                                    <button type="submit" class="action-delete-btn">
                                                        <i class="fas fa-trash"></i> Delete
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            <?php endif; ?>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Summary Drilldown Modal -->
    <div id="modalSummary" class="modal-overlay">
        <div class="modal-content modal-wide">
            <div class="modal-header">
                <h3 id="summaryModalTitle"><i class="fas fa-chart-bar"></i> GST Summary</h3>
                <button type="button" class="close-modal-btn" onclick="closeSummaryModal()"><i class="fas fa-times"></i></button>
            </div>
            <div class="modal-toolbar">
                <div id="summaryStatsPills" style="display:flex; gap:8px; flex-wrap:wrap;"></div>
                <input type="text" id="searchSummary" class="search-input" style="max-width:260px;" placeholder="Filter modal rows..." oninput="renderSummaryModal()">
            </div>
            <div class="table-scroll">
                <table class="modal-data-table">
                    <thead>
                        <tr>
                            <th>Sl No.</th>
                            <th>NAME</th>
                            <th>TRADE NAME</th>
                            <th>TRN / ARN</th>
                            <th>GSTIN</th>
                            <th>TYPE</th>
                            <th>ID / Password</th>
                            <th>E-Way / Pass2</th>
                            <th>YEAR</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodySummary"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add / Edit Modal -->
    <div id="gstModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="gstModalTitle"><i class="fas fa-file-invoice-dollar"></i> GST Client Record</h3>
                <button type="button" class="close-modal-btn" onclick="closeGstModal()"><i class="fas fa-times"></i></button>
            </div>

            <form method="post">
                <input type="hidden" id="flagAddRow" name="add_manual_row" value="1">
                <input type="hidden" id="flagUpdateRow" name="update_full_row" value="0">
                <input type="hidden" id="formRowId" name="row_id" value="">

                <div class="form-grid">
                    <div class="form-group">
                        <label>Sl No.</label>
                        <input type="text" name="sl_no" id="f_sl_no">
                    </div>
                    <div class="form-group">
                        <label>NAME</label>
                        <input type="text" name="client_name" id="f_client_name">
                    </div>
                    <div class="form-group">
                        <label>TRADE NAME</label>
                        <input type="text" name="trade_name" id="f_trade_name">
                    </div>
                    <div class="form-group">
                        <label>APPL. DATE</label>
                        <input type="text" name="appl_date" id="f_appl_date">
                    </div>
                    <div class="form-group">
                        <label>TRN NO</label>
                        <input type="text" name="trn_no" id="f_trn_no">
                    </div>
                    <div class="form-group">
                        <label>ARN NO</label>
                        <input type="text" name="arn_no" id="f_arn_no">
                    </div>
                    <div class="form-group">
                        <label>EMAIL ID</label>
                        <input type="text" name="email_id" id="f_email_id">
                    </div>
                    <div class="form-group">
                        <label>MOBILE NO.</label>
                        <input type="text" name="mobile_no" id="f_mobile_no">
                    </div>
                    <div class="form-group">
                        <label>GSTIN</label>
                        <input type="text" name="gstin" id="f_gstin">
                    </div>
                    <div class="form-group">
                        <label>TYPE</label>
                        <input type="text" name="gst_type" id="f_gst_type" placeholder="REGULAR / COMPOSITION">
                    </div>
                    <div class="form-group">
                        <label>14A App.</label>
                        <input type="text" name="app_14a" id="f_app_14a">
                    </div>
                    <div class="form-group">
                        <label>ID</label>
                        <input type="text" name="portal_id" id="f_portal_id">
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="text" name="portal_password" id="f_portal_password">
                    </div>
                    <div class="form-group">
                        <label>EWAY BILL</label>
                        <input type="text" name="eway_bill" id="f_eway_bill">
                    </div>
                    <div class="form-group">
                        <label>PASSWORD2</label>
                        <input type="text" name="password_2" id="f_password_2">
                    </div>
                    <div class="form-group">
                        <label>YEAR (e.g. 24, 25, 26, 27 or 2026-27)</label>
                        <input type="text" name="return_ay" id="f_return_ay" list="yearSuggestions" value="<?php echo htmlspecialchars($modalDefaultYear); ?>">
                        <datalist id="yearSuggestions">
                            <?php foreach ($yearList as $yrOpt): ?>
                                <option value="<?php echo htmlspecialchars($yrOpt); ?>"></option>
                            <?php endforeach; ?>
                        </datalist>
                    </div>
                    <div class="form-group" style="grid-column: span 2;">
                        <label>Remarks / Notes</label>
                        <input type="text" name="notes_remarks" id="f_notes_remarks">
                    </div>
                </div>

                <button type="submit" class="btn-save"><i class="fas fa-check-circle"></i> Save GST Client Record</button>
            </form>
        </div>
    </div>

    <script>
        const GST_RECORDS = <?php echo $recordsJson; ?>;
        const MODAL_DEFAULT_YEAR = <?php echo $modalDefaultYearJson; ?>;
        let currentSummaryMode = 'all';

        function escapeHtml(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#039;');
        }

        function updateClock() {
            const now = new Date();
            const d = document.getElementById('liveDate');
            const t = document.getElementById('liveTime');
            if (d) d.textContent = now.toLocaleDateString('en-IN', { weekday: 'short', day: '2-digit', month: 'short', year: 'numeric' });
            if (t) t.textContent = now.toLocaleTimeString('en-IN', { hour12: true });
        }
        updateClock();
        setInterval(updateClock, 1000);

        function toggleMenu(menuId, chevronId) {
            document.getElementById(menuId)?.classList.toggle('show-menu');
            document.getElementById(chevronId)?.classList.toggle('rotate-chevron');
        }

        const dropZone = document.getElementById('importDropZone');
        const fileInput = document.getElementById('sheetFileInput');
        if (dropZone && fileInput) {
            ['dragenter', 'dragover'].forEach(evt => {
                dropZone.addEventListener(evt, e => { e.preventDefault(); dropZone.classList.add('dragover'); });
            });
            ['dragleave', 'drop'].forEach(evt => {
                dropZone.addEventListener(evt, e => { e.preventDefault(); dropZone.classList.remove('dragover'); });
            });
            dropZone.addEventListener('drop', e => {
                if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length > 0) {
                    fileInput.files = e.dataTransfer.files;
                }
            });
        }

        function filterRows() {
            const q = (document.getElementById('tableSearch')?.value || '').trim().toLowerCase();
            document.querySelectorAll('.gst-data-row').forEach(row => {
                const hay = row.getAttribute('data-search') || '';
                row.style.display = (!q || hay.includes(q)) ? '' : 'none';
            });
        }

        function rowActionsHtml(id) {
            return `
                <div class="action-group">
                    <button type="button" class="action-edit-btn" onclick="closeSummaryModal(); openEditModalById(${Number(id)});">
                        <i class="fas fa-edit"></i> Edit
                    </button>
                    <form method="post" style="margin:0;" onsubmit="return confirm('Delete this GST client record permanently?');">
                        <input type="hidden" name="delete_row" value="1">
                        <input type="hidden" name="delete_id" value="${Number(id)}">
                        <button type="submit" class="action-delete-btn">
                            <i class="fas fa-trash"></i> Delete
                        </button>
                    </form>
                </div>
            `;
        }

        function openBoxModal(mode) {
            currentSummaryMode = mode;
            const inp = document.getElementById('searchSummary');
            if (inp) inp.value = '';
            renderSummaryModal();
            document.getElementById('modalSummary')?.classList.add('open');
        }

        function closeSummaryModal() {
            document.getElementById('modalSummary')?.classList.remove('open');
        }

        function renderSummaryModal() {
            const q = (document.getElementById('searchSummary')?.value || '').trim().toLowerCase();
            const titleEl = document.getElementById('summaryModalTitle');
            const pillsEl = document.getElementById('summaryStatsPills');
            const tbody = document.getElementById('tbodySummary');
            if (!tbody) return;

            let filtered = GST_RECORDS;
            if (currentSummaryMode === 'gstin') {
                filtered = GST_RECORDS.filter(r => Number(r._has_gstin) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-check-circle" style="color:var(--success);"></i> GSTIN Allotted Clients';
            } else if (currentSummaryMode === 'trn_arn') {
                filtered = GST_RECORDS.filter(r => Number(r._has_trn_arn) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-hashtag" style="color:var(--orange);"></i> TRN / ARN Referenced Clients';
            } else if (currentSummaryMode === 'portal') {
                filtered = GST_RECORDS.filter(r => Number(r._has_portal) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-key" style="color:var(--danger);"></i> Portal Login Credentials';
            } else if (currentSummaryMode === 'eway') {
                filtered = GST_RECORDS.filter(r => Number(r._has_eway) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-truck" style="color:#7c3aed;"></i> E-Way Bill / Password2 Records';
            } else {
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-file-invoice-dollar" style="color:var(--navy);"></i> All GST Client Records';
            }

            const rows = filtered.filter(r => (
                !q || [r.sl_no, r.client_name, r.trade_name, r.trn_no, r.arn_no, r.gstin, r.gst_type, r.portal_id, r.eway_bill, r.return_ay]
                    .join(' ').toLowerCase().includes(q)
            ));

            if (pillsEl) {
                pillsEl.innerHTML = `
                    <span class="modal-count-pill">Matching: ${rows.length}</span>
                    <span class="modal-count-pill">Total Shown: ${GST_RECORDS.length}</span>
                `;
            }

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="10" style="text-align:center; padding:20px; color:#64748b;">No matching GST records.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => {
                const trnArn = [r.trn_no, r.arn_no].filter(Boolean).join(' / ');
                const cred = [r.portal_id, r.portal_password].filter(Boolean).join(' / ');
                const eway = [r.eway_bill, r.password_2].filter(Boolean).join(' / ');
                return `
                    <tr>
                        <td>${escapeHtml(r.sl_no)}</td>
                        <td><strong>${escapeHtml(r.client_name)}</strong></td>
                        <td>${escapeHtml(r.trade_name)}</td>
                        <td>${escapeHtml(trnArn)}</td>
                        <td>${r.gstin ? `<span class="gstin-chip">${escapeHtml(r.gstin)}</span>` : '<span class="pill-badge pill-missing">Missing</span>'}</td>
                        <td>${escapeHtml(r.gst_type)}</td>
                        <td>${escapeHtml(cred)}</td>
                        <td>${escapeHtml(eway)}</td>
                        <td><strong>${escapeHtml(r.return_ay)}</strong></td>
                        <td>${rowActionsHtml(r.id)}</td>
                    </tr>
                `;
            }).join('');
        }

        function openAddModal() {
            document.getElementById('gstModalTitle').innerHTML = '<i class="fas fa-plus-circle"></i> Add GST Client Record';
            document.getElementById('flagAddRow').value = '1';
            document.getElementById('flagUpdateRow').value = '0';
            document.getElementById('formRowId').value = '';
            [
                'f_sl_no','f_client_name','f_trade_name','f_appl_date','f_trn_no','f_arn_no',
                'f_email_id','f_mobile_no','f_gstin','f_gst_type','f_app_14a','f_portal_id',
                'f_portal_password','f_eway_bill','f_password_2','f_notes_remarks'
            ].forEach(id => {
                const el = document.getElementById(id);
                if (el) el.value = '';
            });
            document.getElementById('f_return_ay').value = MODAL_DEFAULT_YEAR;
            document.getElementById('gstModal')?.classList.add('open');
        }

        function openEditModalById(rowId) {
            const r = GST_RECORDS.find(item => Number(item.id) === Number(rowId));
            if (!r) return;
            document.getElementById('gstModalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit GST Client Record';
            document.getElementById('flagAddRow').value = '0';
            document.getElementById('flagUpdateRow').value = '1';
            document.getElementById('formRowId').value = r.id;

            document.getElementById('f_sl_no').value = r.sl_no || '';
            document.getElementById('f_client_name').value = r.client_name || '';
            document.getElementById('f_trade_name').value = r.trade_name || '';
            document.getElementById('f_appl_date').value = r.appl_date || '';
            document.getElementById('f_trn_no').value = r.trn_no || '';
            document.getElementById('f_arn_no').value = r.arn_no || '';
            document.getElementById('f_email_id').value = r.email_id || '';
            document.getElementById('f_mobile_no').value = r.mobile_no || '';
            document.getElementById('f_gstin').value = r.gstin || '';
            document.getElementById('f_gst_type').value = r.gst_type || '';
            document.getElementById('f_app_14a').value = r.app_14a || '';
            document.getElementById('f_portal_id').value = r.portal_id || '';
            document.getElementById('f_portal_password').value = r.portal_password || '';
            document.getElementById('f_eway_bill').value = r.eway_bill || '';
            document.getElementById('f_password_2').value = r.password_2 || '';
            document.getElementById('f_return_ay').value = r.return_ay || MODAL_DEFAULT_YEAR;
            document.getElementById('f_notes_remarks').value = r.notes_remarks || '';

            document.getElementById('gstModal')?.classList.add('open');
        }

        function closeGstModal() {
            document.getElementById('gstModal')?.classList.remove('open');
        }

        document.getElementById('modalSummary')?.addEventListener('click', function(e) {
            if (e.target === this) closeSummaryModal();
        });

        document.getElementById('gstModal')?.addEventListener('click', function(e) {
            if (e.target === this) closeGstModal();
        });
    </script>
</body>

</html>
