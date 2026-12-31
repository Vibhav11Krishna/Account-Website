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

$msmeCertUploadDir = __DIR__ . '/../uploads/certificates/msme/';
$msmeCertWebBase = '../uploads/certificates/msme/';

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

    $conn->query("CREATE TABLE IF NOT EXISTS `msme_client_records` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `record_code` VARCHAR(32) DEFAULT NULL,
        `return_ay` VARCHAR(20) NOT NULL DEFAULT '2026-27',
        `sl_no` VARCHAR(32) DEFAULT NULL,
        `client_name` VARCHAR(255) NOT NULL DEFAULT '',
        `trade_name` VARCHAR(255) NOT NULL DEFAULT '',
        `registration_no` VARCHAR(100) NOT NULL DEFAULT '',
        `email_id` VARCHAR(255) NOT NULL DEFAULT '',
        `mobile_no` VARCHAR(50) NOT NULL DEFAULT '',
        `notes_remarks` TEXT DEFAULT NULL,
        `certificate_file` VARCHAR(255) DEFAULT NULL,
        `created_by` VARCHAR(255) DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_return_ay` (`return_ay`),
        KEY `idx_registration_no` (`registration_no`),
        KEY `idx_sl_no` (`sl_no`),
        KEY `idx_mobile_no` (`mobile_no`),
        KEY `idx_certificate_file` (`certificate_file`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");

    $colCheck = $conn->query("SHOW COLUMNS FROM `msme_client_records` LIKE 'certificate_file'");
    if ($colCheck && $colCheck->num_rows === 0) {
        $conn->query("ALTER TABLE `msme_client_records` ADD COLUMN `certificate_file` VARCHAR(255) DEFAULT NULL AFTER `notes_remarks`");
    }
    if ($colCheck) {
        $colCheck->free();
    }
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
    return $fallback;
}

function normalizeHeader(string $h): string {
    $h = strtolower(cleanUtf8($h));
    return preg_replace('/[^a-z0-9]+/', '_', $h) ?? '';
}

function uploadMsmeCertificate(string $fieldName, string $targetDir, string &$errorMsg): string|false|null {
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
        $errorMsg = 'Unable to create MSME certificate upload directory.';
        return false;
    }

    $safeName = 'msme_' . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
    $destPath = rtrim($targetDir, '/\\') . DIRECTORY_SEPARATOR . $safeName;

    if (!move_uploaded_file($file['tmp_name'], $destPath)) {
        $errorMsg = 'Failed to save uploaded certificate.';
        return false;
    }

    return $safeName;
}

function deleteMsmeCertificateFile(string $targetDir, string $fileName): void {
    $clean = basename($fileName);
    if ($clean !== '') {
        $fullPath = rtrim($targetDir, '/\\') . DIRECTORY_SEPARATOR . $clean;
        if (is_file($fullPath)) {
            @unlink($fullPath);
        }
    }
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
        $_SESSION['msme_flash_success'] = $success;
    }
    if ($error !== '') {
        $_SESSION['msme_flash_error'] = $error;
    }
    header("Location: msme-tracker.php?yr=" . urlencode($yr));
    exit();
}

$defaultYearsDesc = ['2029-30', '2028-29', '2027-28', '2026-27', '2025-26', '2024-25'];
$selectedYear = normalizeYear((string)($_GET['yr'] ?? ($_GET['ay'] ?? ($_POST['return_ay'] ?? 'ALL'))), 'ALL');

$flashSuccess = (string)($_SESSION['msme_flash_success'] ?? '');
$flashError   = (string)($_SESSION['msme_flash_error'] ?? '');
unset($_SESSION['msme_flash_success'], $_SESSION['msme_flash_error']);

// Export CSV for Selected Year or All Years (sorted Year descending)
if (isset($_GET['download_msme']) && $_GET['download_msme'] === '1') {
    $exportRows = [];
    if (isset($conn) && $conn instanceof mysqli) {
        if ($selectedYear === 'ALL') {
            $resExp = $conn->query("SELECT * FROM `msme_client_records` ORDER BY `return_ay` DESC, `id` ASC");
            if ($resExp) {
                while ($r = $resExp->fetch_assoc()) {
                    $exportRows[] = $r;
                }
            }
        } else {
            $stmtExp = $conn->prepare("SELECT * FROM `msme_client_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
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
    header('Content-Disposition: attachment; filename="msme_clients_' . $fileLabel . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, ['Sl No.', 'NAME', 'TRADE NAME', 'REGISTRATION NO', 'EMAIL ID', 'MOBILE', 'YEAR', 'Remarks', 'Certificate']);
    foreach ($exportRows as $r) {
        fputcsv($out, [
            $r['sl_no'] ?? '',
            $r['client_name'] ?? '',
            $r['trade_name'] ?? '',
            $r['registration_no'] ?? '',
            $r['email_id'] ?? '',
            $r['mobile_no'] ?? '',
            $r['return_ay'] ?? '',
            $r['notes_remarks'] ?? '',
            $r['certificate_file'] ?? '',
        ]);
    }
    fclose($out);
    exit();
}

// Delete Single Record by ID
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['delete_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $delId = (int)($_POST['delete_id'] ?? 0);
    if ($delId > 0) {
        $certToDelete = '';
        $stmtGet = $conn->prepare("SELECT `certificate_file` FROM `msme_client_records` WHERE `id` = ? LIMIT 1");
        if ($stmtGet) {
            $stmtGet->bind_param("i", $delId);
            $stmtGet->execute();
            $resGet = $stmtGet->get_result();
            if ($rowGet = $resGet->fetch_assoc()) {
                $certToDelete = (string)($rowGet['certificate_file'] ?? '');
            }
            $stmtGet->close();
        }

        $stmtDel = $conn->prepare("DELETE FROM `msme_client_records` WHERE `id` = ? LIMIT 1");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            if ($stmtDel->execute() && $stmtDel->affected_rows > 0) {
                $stmtDel->close();
                if ($certToDelete !== '') {
                    deleteMsmeCertificateFile($msmeCertUploadDir, $certToDelete);
                }
                redirectWithFlash($selectedYear, "Deleted MSME client record #{$delId}.");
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
    $regNo      = strtoupper(cleanUtf8($_POST['registration_no'] ?? ''));
    $emailId    = strtolower(cleanUtf8($_POST['email_id'] ?? ''));
    $mobileNo   = cleanUtf8($_POST['mobile_no'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');
    $targetYr   = $selectedYear === 'ALL' ? 'ALL' : $rowYr;

    $uploadError = '';
    $uploadedCert = uploadMsmeCertificate('certificate_file', $msmeCertUploadDir, $uploadError);
    if ($uploadError !== '') {
        redirectWithFlash($targetYr, '', htmlspecialchars($uploadError));
    }
    $certificateFile = is_string($uploadedCert) ? $uploadedCert : null;

    $hasVal = ($slNo !== '' || $name !== '' || $tradeName !== '' || $regNo !== '' || $emailId !== '' || $mobileNo !== '' || $notes !== '' || $certificateFile !== null);

    if (!$hasVal) {
        redirectWithFlash($targetYr, '', "Enter at least one field before saving.");
    } else {
        $stmtIns = $conn->prepare("
            INSERT INTO `msme_client_records`
            (`return_ay`, `sl_no`, `client_name`, `trade_name`, `registration_no`, `email_id`, `mobile_no`, `notes_remarks`, `certificate_file`, `created_by`)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        if ($stmtIns) {
            $stmtIns->bind_param("ssssssssss", $rowYr, $slNo, $name, $tradeName, $regNo, $emailId, $mobileNo, $notes, $certificateFile, $adminName);
            if ($stmtIns->execute()) {
                $stmtIns->close();
                redirectWithFlash($targetYr, "Saved MSME client record for {$rowYr}.");
            }
            $errMsg = $stmtIns->error;
            $stmtIns->close();
            if ($certificateFile !== null) {
                deleteMsmeCertificateFile($msmeCertUploadDir, $certificateFile);
            }
            redirectWithFlash($targetYr, '', "Could not save entry: " . htmlspecialchars($errMsg));
        }
    }
}

// Import CSV / XLSX File
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['import_msme_csv'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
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
                    'registration_no' => 3,
                    'email_id'        => 4,
                    'mobile_no'       => 5,
                    'return_ay'       => -1,
                    'notes_remarks'   => 6,
                ];

                $headerFound = false;
                $insertedCount = 0;

                $stmtImp = $conn->prepare("
                    INSERT INTO `msme_client_records`
                    (`return_ay`, `sl_no`, `client_name`, `trade_name`, `registration_no`, `email_id`, `mobile_no`, `notes_remarks`, `created_by`)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                ");

                foreach ($allRows as $cols) {
                    if (trim(implode('', $cols)) === '') {
                        continue;
                    }

                    if (!$headerFound) {
                        $normCells = array_map('normalizeHeader', $cols);
                        $hasReg = in_array('registration_no', $normCells, true)
                            || in_array('reg_no', $normCells, true)
                            || in_array('udyam_no', $normCells, true)
                            || in_array('udyam', $normCells, true);
                        $hasNameOrTrade = in_array('name', $normCells, true)
                            || in_array('client_name', $normCells, true)
                            || in_array('trade_name', $normCells, true);

                        if ($hasReg || $hasNameOrTrade) {
                            $headerFound = true;
                            foreach ($normCells as $idx => $key) {
                                if (in_array($key, ['sl_no', 's_no', 'sno', 'sr_no', 'sl'], true)) {
                                    $colMap['sl_no'] = $idx;
                                } elseif (in_array($key, ['name', 'client_name', 'applicant_name', 'proprietor_name'], true)) {
                                    $colMap['client_name'] = $idx;
                                } elseif (in_array($key, ['trade_name', 'enterprise_name', 'firm_name', 'business_name'], true)) {
                                    $colMap['trade_name'] = $idx;
                                } elseif (in_array($key, ['registration_no', 'reg_no', 'udyam_no', 'udyam_registration_no', 'udyam'], true)) {
                                    $colMap['registration_no'] = $idx;
                                } elseif (in_array($key, ['email_id', 'email', 'e_mail', 'mail'], true)) {
                                    $colMap['email_id'] = $idx;
                                } elseif (in_array($key, ['mobile', 'mobile_no', 'phone', 'contact', 'contact_no'], true)) {
                                    $colMap['mobile_no'] = $idx;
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
                    $regNo      = strtoupper($getC('registration_no'));
                    $emailId    = strtolower($getC('email_id'));
                    $mobileNo   = $getC('mobile_no');
                    $rawYearCol = $getC('return_ay');

                    $derivedYr = $impYr;
                    if ($rawYearCol !== '') {
                        $derivedYr = normalizeYear($rawYearCol, $impYr);
                    } elseif (preg_match('/^UDYAM-[A-Z]{2}-(\d{2})-/i', $regNo, $um)) {
                        $yTwo = (int)$um[1];
                        $startYr = 2000 + $yTwo;
                        $derivedYr = sprintf('%d-%02d', $startYr, ($startYr + 1) % 100);
                    }

                    $notes = $getC('notes_remarks');

                    if ($slNo === '' && $name === '' && $tradeName === '' && $regNo === '' && $emailId === '' && $mobileNo === '' && $notes === '') {
                        continue;
                    }

                    if ($stmtImp) {
                        $stmtImp->bind_param("sssssssss", $derivedYr, $slNo, $name, $tradeName, $regNo, $emailId, $mobileNo, $notes, $adminName);
                        if ($stmtImp->execute()) {
                            $insertedCount++;
                        }
                    }
                }

                if ($stmtImp) {
                    $stmtImp->close();
                }
                redirectWithFlash($targetYr, "Imported {$insertedCount} MSME client record(s) from {$origName}.");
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
    $regNo      = strtoupper(cleanUtf8($_POST['registration_no'] ?? ''));
    $emailId    = strtolower(cleanUtf8($_POST['email_id'] ?? ''));
    $mobileNo   = cleanUtf8($_POST['mobile_no'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');
    $existingCert = basename(cleanUtf8($_POST['existing_certificate'] ?? ''));
    $removeCert = !empty($_POST['remove_certificate']);

    $uploadError = '';
    $uploadedCert = uploadMsmeCertificate('certificate_file', $msmeCertUploadDir, $uploadError);
    if ($uploadError !== '') {
        redirectWithFlash($selectedYear, '', htmlspecialchars($uploadError));
    }

    if (is_string($uploadedCert)) {
        $certificateFile = $uploadedCert;
        if ($existingCert !== '') {
            deleteMsmeCertificateFile($msmeCertUploadDir, $existingCert);
        }
    } elseif ($removeCert) {
        $certificateFile = null;
        if ($existingCert !== '') {
            deleteMsmeCertificateFile($msmeCertUploadDir, $existingCert);
        }
    } else {
        $certificateFile = ($existingCert !== '') ? $existingCert : null;
    }

    if ($rowId > 0) {
        $stmtUpd = $conn->prepare("
            UPDATE `msme_client_records`
            SET `return_ay` = ?, `sl_no` = ?, `client_name` = ?, `trade_name` = ?,
                `registration_no` = ?, `email_id` = ?, `mobile_no` = ?, `notes_remarks` = ?,
                `certificate_file` = ?
            WHERE `id` = ?
            LIMIT 1
        ");
        if ($stmtUpd) {
            $stmtUpd->bind_param("sssssssssi", $rowYr, $slNo, $name, $tradeName, $regNo, $emailId, $mobileNo, $notes, $certificateFile, $rowId);
            if ($stmtUpd->execute()) {
                $stmtUpd->close();
                redirectWithFlash($selectedYear, "Saved updated MSME record #{$rowId}.");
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
    $yrRes = $conn->query("SELECT DISTINCT `return_ay` FROM `msme_client_records` WHERE `return_ay` != ''");
    if ($yrRes) {
        while ($rYr = $yrRes->fetch_assoc()) {
            $norm = normalizeYear((string)($rYr['return_ay'] ?? ''), '');
            if ($norm !== '' && $norm !== 'ALL') {
                $yearOptionsSet[$norm] = true;
            }
        }
    }

    if ($selectedYear === 'ALL') {
        $resRec = $conn->query("SELECT * FROM `msme_client_records` ORDER BY `return_ay` DESC, `id` ASC");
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
        $stmtRec = $conn->prepare("SELECT * FROM `msme_client_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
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
$udyamCount = 0;
$missingRegCount = 0;
$emailCount = 0;
$missingEmailCount = 0;
$mobileCount = 0;
$missingMobileCount = 0;
$certCount = 0;
$completeProfileCount = 0;

foreach ($records as &$rec) {
    $regUpper = strtoupper($rec['registration_no']);
    $hasUdyam = ($regUpper !== '' && (strpos($regUpper, 'UDYAM') !== false || strlen($regUpper) >= 8));
    $hasEmail = ($rec['email_id'] !== '' && strpos($rec['email_id'], '@') !== false);
    $digitsOnly = preg_replace('/\D+/', '', $rec['mobile_no']) ?? '';
    $hasMobile = (strlen($digitsOnly) >= 10);
    $hasCert = (($rec['certificate_file'] ?? '') !== '');

    $rec['_has_udyam'] = $hasUdyam ? 1 : 0;
    $rec['_has_email'] = $hasEmail ? 1 : 0;
    $rec['_has_mobile'] = $hasMobile ? 1 : 0;
    $rec['_has_certificate'] = $hasCert ? 1 : 0;

    if ($hasUdyam) $udyamCount++; else $missingRegCount++;
    if ($hasEmail) $emailCount++; else $missingEmailCount++;
    if ($hasMobile) $mobileCount++; else $missingMobileCount++;
    if ($hasCert) $certCount++;
    if ($hasUdyam && $hasEmail && $hasMobile) $completeProfileCount++;
}
unset($rec);

$udyamPct = $totalRecords > 0 ? number_format(($udyamCount / $totalRecords) * 100, 1) : '0.0';
$emailPct = $totalRecords > 0 ? number_format(($emailCount / $totalRecords) * 100, 1) : '0.0';
$mobilePct = $totalRecords > 0 ? number_format(($mobileCount / $totalRecords) * 100, 1) : '0.0';
$certPct = $totalRecords > 0 ? number_format(($certCount / $totalRecords) * 100, 1) : '0.0';
$completePct = $totalRecords > 0 ? number_format(($completeProfileCount / $totalRecords) * 100, 1) : '0.0';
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
    <title>MSME Clients Tracker | KKA Admin</title>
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
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 22px;
        }

        .metric-card {
            background: var(--card-bg);
            padding: 20px 22px;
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

        .metric-card:hover { transform: translateY(-3px); box-shadow: var(--shadow-md); border-color: var(--navy); }

        .metric-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; }

        .metric-card span.metric-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.7px;
            font-weight: 700;
        }

        .metric-icon-box {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
        }

        .card-navy .metric-icon-box { background: rgba(11, 60, 116, 0.1); color: var(--navy); }
        .card-active .metric-icon-box { background: var(--success-bg); color: var(--success); }
        .card-expiring .metric-icon-box { background: var(--orange-glow); color: var(--orange); }
        .card-expired .metric-icon-box { background: var(--danger-bg); color: var(--danger); }

        .metric-card h2 { margin: 0; font-size: 24px; color: var(--text-main); font-weight: 800; letter-spacing: -0.4px; }

        .metric-sub {
            font-size: 12px;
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

        table.msme-table { width: 100%; border-collapse: separate; border-spacing: 0; white-space: nowrap; }

        table.msme-table thead tr.db-summary-row th {
            background: linear-gradient(90deg, var(--navy-dark), var(--navy));
            color: #ffffff;
            padding: 12px 14px;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 2px solid var(--orange);
            letter-spacing: 0.2px;
        }

        table.msme-table thead tr.col-header-row th {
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

        table.msme-table tbody td {
            padding: 13px 14px;
            border-bottom: 1px solid #eef2f6;
            font-size: 13px;
            vertical-align: middle;
            color: var(--text-main);
        }

        table.msme-table tbody tr:nth-child(even) td { background: #fcfdff; }
        table.msme-table tbody tr:hover td { background: #f1f6fc; }

        .udyam-chip {
            background: #f1f5f9;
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
            max-width: 720px;
            max-height: 90vh;
            overflow-y: auto;
            padding: 28px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
            animation: modalPop 0.22s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .modal-content.modal-wide { max-width: 1080px; }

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

        .form-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 14px; }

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

        @media (max-width: 1200px) { .metrics-grid { grid-template-columns: repeat(2, 1fr); } }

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
        <div class="sidebar-nav-title" style="margin-top:15px;">Compliance &amp; Trackers</div>
        <a href="gst-compliance.php"><i class="fas fa-file-invoice-dollar"></i> GST Compliance</a>
        <a href="gst-tracker.php"><i class="fas fa-file-invoice-dollar"></i> GST Clients</a>
        <a href="itr-tracker.php"><i class="fas fa-receipt"></i> ITR Compliance</a>
        <a href="msme-tracker.php?yr=<?php echo urlencode($selectedYear); ?>" class="active"><i class="fas fa-industry"></i> MSME Clients</a>
         <a href="darpan-tracker.php"><i class="fas fa-handshake"></i> Darpan Clients</a>
         <a href="gem-portal.php"><i class="fas fa-shopping-bag"></i> GeM Portal</a>
        <a href="all-messages.php"><i class="fas fa-inbox"></i> Web Inbox</a>
        <a href="../logout.php" style="margin-top:auto; color:#fca5a5;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

      <!-- Main Workspace -->
    <div class="main">
        <header class="admin-top-bar">
            <div class="brand-section">
                <h1>MSME Clients Tracker</h1>
                <div class="welcome-text">All MSME Clients &bull; <?php echo (int)$totalRecords; ?> Record(s)</div>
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
                        <span class="metric-label">Total MSME Rows</span>
                        <div class="metric-icon-box"><i class="fas fa-industry"></i></div>
                    </div>
                    <h2><?php echo (int)$totalRecords; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($completePct); ?>% full)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> <?php echo (int)$completeProfileCount; ?> with Udyam, Email &amp; Mobile</div>
                </button>

                <button type="button" class="metric-card card-active" onclick="openBoxModal('udyam')">
                    <div class="metric-header">
                        <span class="metric-label">Udyam Registered</span>
                        <div class="metric-icon-box"><i class="fas fa-id-card"></i></div>
                    </div>
                    <h2><?php echo (int)$udyamCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($udyamPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Missing Reg No: <?php echo (int)$missingRegCount; ?></div>
                </button>

                <button type="button" class="metric-card card-expiring" onclick="openBoxModal('email')">
                    <div class="metric-header">
                        <span class="metric-label">Email Coverage</span>
                        <div class="metric-icon-box"><i class="fas fa-envelope"></i></div>
                    </div>
                    <h2><?php echo (int)$emailCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($emailPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Missing Email: <?php echo (int)$missingEmailCount; ?></div>
                </button>

                <button type="button" class="metric-card card-expired" onclick="openBoxModal('mobile')">
                    <div class="metric-header">
                        <span class="metric-label">Mobile Coverage</span>
                        <div class="metric-icon-box"><i class="fas fa-phone-alt"></i></div>
                    </div>
                    <h2><?php echo (int)$mobileCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($mobilePct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Missing Mobile: <?php echo (int)$missingMobileCount; ?></div>
                </button>

                <button type="button" class="metric-card card-active" onclick="openBoxModal('certificate')">
                    <div class="metric-header">
                        <span class="metric-label">Certificates Uploaded</span>
                        <div class="metric-icon-box"><i class="fas fa-file-pdf"></i></div>
                    </div>
                    <h2><?php echo (int)$certCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($certPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Missing Cert: <?php echo (int)max(0, $totalRecords - $certCount); ?></div>
                </button>
            </div>

            <!-- Search & Actions Toolbar -->
            <div class="toolbar-card">
                <div class="search-wrapper">
                    <i class="fas fa-search"></i>
                    <input type="text" id="tableSearch" class="search-input" placeholder="Search Sl No., Name, Trade Name, Registration No, Email, Mobile, Certificate, or Remarks..." oninput="filterRows()">
                </div>

                <a href="msme-tracker.php?download_msme=1&amp;yr=<?php echo urlencode($selectedYear); ?>" class="btn-export">
                    <i class="fas fa-file-excel"></i> Export CSV
                </a>

                <button type="button" onclick="openAddModal()" class="btn-add-primary">
                    <i class="fas fa-plus"></i> Add MSME Row
                </button>
            </div>

            <!-- CSV / Excel (.xlsx) Import Bar -->
            <form method="post" enctype="multipart/form-data" id="importForm">
                <input type="hidden" name="import_msme_csv" value="1">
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

            <!-- MSME Table Card with Top Summary Row -->
            <div class="card-table">
                <div class="table-scroll">
                    <table class="msme-table">
                        <thead>
                            <tr class="db-summary-row">
                                <th>Summary</th>
                                <th>Rows: <?php echo (int)$totalRecords; ?></th>
                                <th>Trades: <?php echo (int)$totalRecords; ?></th>
                                <th>Reg: <?php echo (int)$udyamCount; ?> (<?php echo htmlspecialchars($udyamPct); ?>%)</th>
                                <th>Emails: <?php echo (int)$emailCount; ?> (<?php echo htmlspecialchars($emailPct); ?>%)</th>
                                <th>Mobiles: <?php echo (int)$mobileCount; ?> (<?php echo htmlspecialchars($mobilePct); ?>%)</th>
                                <th>Certs: <?php echo (int)$certCount; ?> (<?php echo htmlspecialchars($certPct); ?>%)</th>
                                <th>Remarks</th>
                                <th>Actions</th>
                            </tr>
                            <tr class="col-header-row">
                                <th>Sl No.</th>
                                <th>NAME</th>
                                <th>TRADE NAME</th>
                                <th>REGISTRATION NO</th>
                                <th>EMAIL ID</th>
                                <th>MOBILE</th>
                                <th>Certificate</th>
                                <th>Remarks</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php if (empty($records)): ?>
                                <tr>
                                    <td colspan="9" style="text-align:center; padding:28px; color:var(--text-muted); font-weight:600;">
                                        No MSME records in the database yet. Upload a CSV/XLSX file above to populate.
                                    </td>
                                </tr>
                            <?php else: ?>
                                <?php foreach ($records as $rec): ?>
                                    <?php
                                    $certVal = trim((string)($rec['certificate_file'] ?? ''));
                                    $searchHaystack = strtolower(implode(' ', [
                                        $rec['sl_no'], $rec['client_name'], $rec['trade_name'],
                                        $rec['registration_no'], $rec['email_id'], $rec['mobile_no'],
                                        $rec['notes_remarks'], $certVal
                                    ]));
                                    ?>
                                    <tr class="msme-data-row" data-search="<?php echo htmlspecialchars($searchHaystack); ?>">
                                        <td><?php echo htmlspecialchars($rec['sl_no']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['client_name']); ?></strong></td>
                                        <td><?php echo htmlspecialchars($rec['trade_name']); ?></td>
                                        <td>
                                            <?php if ($rec['registration_no'] !== ''): ?>
                                                <span class="udyam-chip"><?php echo htmlspecialchars($rec['registration_no']); ?></span>
                                            <?php else: ?>
                                                <span class="pill-badge pill-missing">Missing</span>
                                            <?php endif; ?>
                                        </td>
                                        <td>
                                            <?php if ($rec['email_id'] !== ''): ?>
                                                <a href="mailto:<?php echo htmlspecialchars($rec['email_id']); ?>" style="color:var(--navy-light); font-weight:600; text-decoration:none;">
                                                    <?php echo htmlspecialchars($rec['email_id']); ?>
                                                </a>
                                            <?php else: ?>
                                                <span class="pill-badge pill-missing">Missing</span>
                                            <?php endif; ?>
                                        </td>
                                        <td>
                                            <?php if ($rec['mobile_no'] !== ''): ?>
                                                <strong><?php echo htmlspecialchars($rec['mobile_no']); ?></strong>
                                            <?php else: ?>
                                                <span class="pill-badge pill-missing">Missing</span>
                                            <?php endif; ?>
                                        </td>
                                        <td>
                                            <?php if ($certVal !== ''): ?>
                                                <a href="<?php echo htmlspecialchars($msmeCertWebBase . rawurlencode(basename($certVal))); ?>" target="_blank" class="btn-sm" style="background:#dcfce7; color:#15803d; text-decoration:none; display:inline-flex; align-items:center; gap:5px; padding:4px 9px; border-radius:6px; font-weight:700; font-size:12px;">
                                                    <i class="fas fa-file-pdf"></i> View
                                                </a>
                                            <?php else: ?>
                                                <span class="pill-badge pill-missing">Missing</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?php echo htmlspecialchars($rec['notes_remarks']); ?></td>
                                        <td>
                                            <div class="action-group">
                                                <button type="button" class="action-edit-btn" onclick="openEditModalById(<?php echo (int)$rec['id']; ?>)">
                                                    <i class="fas fa-edit"></i> Edit
                                                </button>
                                                <form method="post" style="margin:0;" onsubmit="return confirm('Delete this MSME client record permanently?');">
                                                    <input type="hidden" name="delete_row" value="1">
                                                    <input type="hidden" name="delete_id" value="<?php echo (int)$rec['id']; ?>">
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
                <h3 id="summaryModalTitle"><i class="fas fa-chart-bar"></i> MSME Summary</h3>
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
                            <th>REGISTRATION NO</th>
                            <th>EMAIL ID</th>
                            <th>MOBILE</th>
                            <th>Certificate</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodySummary"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add / Edit Modal -->
    <div id="msmeModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="msmeModalTitle"><i class="fas fa-industry"></i> MSME Client Record</h3>
                <button type="button" class="close-modal-btn" onclick="closeMsmeModal()"><i class="fas fa-times"></i></button>
            </div>

            <form method="post" enctype="multipart/form-data">
                <input type="hidden" id="flagAddRow" name="add_manual_row" value="1">
                <input type="hidden" id="flagUpdateRow" name="update_full_row" value="0">
                <input type="hidden" id="formRowId" name="row_id" value="">
                <input type="hidden" id="edit_existing_certificate" name="existing_certificate" value="">
                <input type="hidden" name="return_ay" id="f_return_ay" value="<?php echo htmlspecialchars($modalDefaultYear); ?>">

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
                        <label>REGISTRATION NO</label>
                        <input type="text" name="registration_no" id="f_registration_no">
                    </div>
                    <div class="form-group">
                        <label>EMAIL ID</label>
                        <input type="text" name="email_id" id="f_email_id">
                    </div>
                    <div class="form-group">
                        <label>MOBILE</label>
                        <input type="text" name="mobile_no" id="f_mobile_no">
                    </div>
                    <div class="form-group" style="grid-column: span 3;">
                        <label>Certificate (PDF / JPG / PNG / WEBP — max 5 MB)</label>
                        <input type="file" name="certificate_file" id="edit_certificate_file" accept=".pdf,.jpg,.jpeg,.png,.webp">
                        <div id="edit_cert_preview" style="display:none; margin-top:6px; font-size:12px;">
                            <a id="edit_cert_link" href="#" target="_blank" style="color:var(--navy); font-weight:700; text-decoration:none;">
                                <i class="fas fa-external-link-alt"></i> View current certificate
                            </a>
                            <label style="display:inline-flex; align-items:center; gap:5px; margin-left:12px; font-weight:600; cursor:pointer; color:#b91c1c;">
                                <input type="checkbox" name="remove_certificate" id="edit_remove_certificate" value="1"> Remove
                            </label>
                        </div>
                    </div>
                    <div class="form-group" style="grid-column: span 3;">
                        <label>Remarks</label>
                        <input type="text" name="notes_remarks" id="f_notes_remarks">
                    </div>
                </div>

                <button type="submit" class="btn-save"><i class="fas fa-check-circle"></i> Save MSME Record</button>
            </form>
        </div>
    </div>

  <script>
        const MSME_RECORDS = <?php echo $recordsJson; ?>;
        const MSME_CERT_WEB_BASE = <?php echo json_encode($msmeCertWebBase); ?>;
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
            document.querySelectorAll('.msme-data-row').forEach(row => {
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
                    <form method="post" style="margin:0;" onsubmit="return confirm('Delete this MSME client record permanently?');">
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

            let filtered = MSME_RECORDS;
            if (currentSummaryMode === 'udyam') {
                filtered = MSME_RECORDS.filter(r => Number(r._has_udyam) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-id-card" style="color:var(--success);"></i> Udyam Registered MSME Rows';
            } else if (currentSummaryMode === 'email') {
                filtered = MSME_RECORDS.filter(r => Number(r._has_email) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-envelope" style="color:var(--orange);"></i> MSME Rows With Email ID';
            } else if (currentSummaryMode === 'mobile') {
                filtered = MSME_RECORDS.filter(r => Number(r._has_mobile) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-phone-alt" style="color:var(--danger);"></i> MSME Rows With Mobile No.';
            } else if (currentSummaryMode === 'certificate') {
                filtered = MSME_RECORDS.filter(r => Number(r._has_certificate) === 1);
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-file-pdf" style="color:var(--success);"></i> MSME Rows With Certificate Uploaded';
            } else {
                if (titleEl) titleEl.innerHTML = '<i class="fas fa-industry" style="color:var(--navy);"></i> All MSME Rows';
            }

            const rows = filtered.filter(r => (
                !q || [r.sl_no, r.client_name, r.trade_name, r.registration_no, r.email_id, r.mobile_no, r.certificate_file, r.notes_remarks].join(' ').toLowerCase().includes(q)
            ));

            if (pillsEl) {
                pillsEl.innerHTML = `
                    <span class="modal-count-pill">Matching: ${rows.length}</span>
                    <span class="modal-count-pill">Total Shown: ${MSME_RECORDS.length}</span>
                `;
            }

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="8" style="text-align:center; padding:20px; color:#64748b;">No matching MSME records.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => {
                const certFile = (r.certificate_file || '').trim();
                const certHtml = certFile
                    ? `<a href="${MSME_CERT_WEB_BASE}${encodeURIComponent(certFile)}" target="_blank" style="background:#dcfce7; color:#15803d; text-decoration:none; display:inline-flex; align-items:center; gap:5px; padding:4px 9px; border-radius:6px; font-weight:700; font-size:12px;"><i class="fas fa-file-pdf"></i> View</a>`
                    : '<span class="pill-badge pill-missing">Missing</span>';
                return `
                    <tr>
                        <td>${escapeHtml(r.sl_no)}</td>
                        <td><strong>${escapeHtml(r.client_name)}</strong></td>
                        <td>${escapeHtml(r.trade_name)}</td>
                        <td>${r.registration_no ? `<span class="udyam-chip">${escapeHtml(r.registration_no)}</span>` : '<span class="pill-badge pill-missing">Missing</span>'}</td>
                        <td>${r.email_id ? escapeHtml(r.email_id) : '<span class="pill-badge pill-missing">Missing</span>'}</td>
                        <td>${r.mobile_no ? `<strong>${escapeHtml(r.mobile_no)}</strong>` : '<span class="pill-badge pill-missing">Missing</span>'}</td>
                        <td>${certHtml}</td>
                        <td>${rowActionsHtml(r.id)}</td>
                    </tr>
                `;
            }).join('');
        }

        function openAddModal() {
            document.getElementById('msmeModalTitle').innerHTML = '<i class="fas fa-plus-circle"></i> Add MSME Record';
            document.getElementById('flagAddRow').value = '1';
            document.getElementById('flagUpdateRow').value = '0';
            document.getElementById('formRowId').value = '';
            const yrEl = document.getElementById('f_return_ay');
            if (yrEl) yrEl.value = <?php echo $modalDefaultYearJson; ?>;
            ['f_sl_no','f_client_name','f_trade_name','f_registration_no','f_email_id','f_mobile_no','f_notes_remarks'].forEach(id => {
                const el = document.getElementById(id);
                if (el) el.value = '';
            });
            document.getElementById('edit_existing_certificate').value = '';
            document.getElementById('edit_certificate_file').value = '';
            document.getElementById('edit_remove_certificate').checked = false;
            document.getElementById('edit_cert_preview').style.display = 'none';
            document.getElementById('msmeModal')?.classList.add('open');
        }

        function openEditModalById(rowId) {
            const r = MSME_RECORDS.find(item => Number(item.id) === Number(rowId));
            if (!r) return;
            document.getElementById('msmeModalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit MSME Record';
            document.getElementById('flagAddRow').value = '0';
            document.getElementById('flagUpdateRow').value = '1';
            document.getElementById('formRowId').value = r.id;
            const yrEl = document.getElementById('f_return_ay');
            if (yrEl) yrEl.value = r.return_ay || <?php echo $modalDefaultYearJson; ?>;

            document.getElementById('f_sl_no').value = r.sl_no || '';
            document.getElementById('f_client_name').value = r.client_name || '';
            document.getElementById('f_trade_name').value = r.trade_name || '';
            document.getElementById('f_registration_no').value = r.registration_no || '';
            document.getElementById('f_email_id').value = r.email_id || '';
            document.getElementById('f_mobile_no').value = r.mobile_no || '';
            document.getElementById('f_notes_remarks').value = r.notes_remarks || '';

            const certFile = (r.certificate_file || '').trim();
            document.getElementById('edit_existing_certificate').value = certFile;
            document.getElementById('edit_certificate_file').value = '';
            document.getElementById('edit_remove_certificate').checked = false;
            const certPreview = document.getElementById('edit_cert_preview');
            if (certFile) {
                document.getElementById('edit_cert_link').href = MSME_CERT_WEB_BASE + encodeURIComponent(certFile);
                certPreview.style.display = 'block';
            } else {
                certPreview.style.display = 'none';
            }

            document.getElementById('msmeModal')?.classList.add('open');
        }

        function closeMsmeModal() {
            document.getElementById('msmeModal')?.classList.remove('open');
        }

        document.getElementById('modalSummary')?.addEventListener('click', function(e) {
            if (e.target === this) closeSummaryModal();
        });

        document.getElementById('msmeModal')?.addEventListener('click', function(e) {
            if (e.target === this) closeMsmeModal();
        });
    </script>

</body>

</html>
