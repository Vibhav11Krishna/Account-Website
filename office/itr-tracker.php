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

    $conn->query("CREATE TABLE IF NOT EXISTS `itr_compliance_records` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `record_code` VARCHAR(32) DEFAULT NULL,
        `return_ay` VARCHAR(20) NOT NULL DEFAULT '2026-27',
        `s_no` VARCHAR(32) DEFAULT NULL,
        `entity_name` VARCHAR(255) NOT NULL DEFAULT '',
        `entity_type` VARCHAR(100) NOT NULL DEFAULT '',
        `origin_date` VARCHAR(100) NOT NULL DEFAULT '',
        `pan` VARCHAR(32) NOT NULL DEFAULT '',
        `portal_password` VARCHAR(255) NOT NULL DEFAULT '',
        `remark` VARCHAR(255) NOT NULL DEFAULT '',
        `verification_status` VARCHAR(100) NOT NULL DEFAULT '',
        `verification_date` VARCHAR(100) NOT NULL DEFAULT '',
        `filed_by` VARCHAR(150) NOT NULL DEFAULT '',
        `mobile_no` VARCHAR(50) NOT NULL DEFAULT '',
        `amount` VARCHAR(64) NOT NULL DEFAULT '',
        `notes_remarks` TEXT DEFAULT NULL,
        `created_by` VARCHAR(255) DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_return_ay` (`return_ay`),
        KEY `idx_pan` (`pan`),
        KEY `idx_s_no` (`s_no`)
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

function normalizeAy(string $raw, string $fallback = '2026-27'): string {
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

function parseNumericAmount(string $raw): float {
    $clean = preg_replace('/[^0-9.-]/', '', $raw) ?? '';
    if ($clean === '' || $clean === '-' || $clean === '.') {
        return 0.0;
    }
    return (float)$clean;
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

function redirectWithFlash(string $ay, string $success = '', string $error = ''): void {
    if ($success !== '') {
        $_SESSION['itr_flash_success'] = $success;
    }
    if ($error !== '') {
        $_SESSION['itr_flash_error'] = $error;
    }
    header("Location: itr-tracker.php?ay=" . urlencode($ay));
    exit();
}

$defaultYearsDesc = ['2029-30', '2028-29', '2027-28', '2026-27', '2025-26', '2024-25'];
$selectedAy = normalizeAy((string)($_GET['ay'] ?? ($_POST['return_ay'] ?? 'ALL')), 'ALL');

$flashSuccess = (string)($_SESSION['itr_flash_success'] ?? '');
$flashError   = (string)($_SESSION['itr_flash_error'] ?? '');
unset($_SESSION['itr_flash_success'], $_SESSION['itr_flash_error']);

// Export CSV for Selected AY or All Years (sorted AY descending)
if (isset($_GET['download_itr']) && $_GET['download_itr'] === '1') {
    $exportRows = [];
    if (isset($conn) && $conn instanceof mysqli) {
        if ($selectedAy === 'ALL') {
            $resExp = $conn->query("SELECT * FROM `itr_compliance_records` ORDER BY `return_ay` DESC, `id` ASC");
            if ($resExp) {
                while ($r = $resExp->fetch_assoc()) {
                    $exportRows[] = $r;
                }
            }
        } else {
            $stmtExp = $conn->prepare("SELECT * FROM `itr_compliance_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
            if ($stmtExp) {
                $stmtExp->bind_param("s", $selectedAy);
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

    $fileLabel = $selectedAy === 'ALL' ? 'all_years_desc' : preg_replace('/[^a-zA-Z0-9_-]/', '', $selectedAy);
    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="itr_compliance_' . $fileLabel . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, [
        'S-No-', 'Name Of Entity', 'Entity Type', 'Origin Date', 'PAN', 'Password',
        'Remark', 'Return AY', 'Verification', 'Verif- Date', 'Filed By', 'Mobile',
        'Amount', 'Remarks'
    ]);
    foreach ($exportRows as $r) {
        fputcsv($out, [
            $r['s_no'] ?? '',
            $r['entity_name'] ?? '',
            $r['entity_type'] ?? '',
            $r['origin_date'] ?? '',
            $r['pan'] ?? '',
            $r['portal_password'] ?? '',
            $r['remark'] ?? '',
            $r['return_ay'] ?? '',
            $r['verification_status'] ?? '',
            $r['verification_date'] ?? '',
            $r['filed_by'] ?? '',
            $r['mobile_no'] ?? '',
            $r['amount'] ?? '',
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
        $stmtDel = $conn->prepare("DELETE FROM `itr_compliance_records` WHERE `id` = ? LIMIT 1");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            if ($stmtDel->execute() && $stmtDel->affected_rows > 0) {
                $stmtDel->close();
                redirectWithFlash($selectedAy, "Deleted ITR record #{$delId}.");
            }
            $stmtDel->close();
        }
        redirectWithFlash($selectedAy, '', "Could not delete record #{$delId}.");
    }
}

// Add Row Manually
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['add_manual_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackAy = $selectedAy === 'ALL' ? '2026-27' : $selectedAy;
    $mAy        = normalizeAy((string)($_POST['return_ay'] ?? $fallbackAy), $fallbackAy);
    $sNo        = cleanUtf8($_POST['s_no'] ?? '');
    $entityName = cleanUtf8($_POST['entity_name'] ?? '');
    $entityType = cleanUtf8($_POST['entity_type'] ?? '');
    $originDate = cleanUtf8($_POST['origin_date'] ?? '');
    $pan        = strtoupper(cleanUtf8($_POST['pan'] ?? ''));
    $pass       = cleanUtf8($_POST['portal_password'] ?? '');
    $remark     = cleanUtf8($_POST['remark'] ?? '');
    $verif      = cleanUtf8($_POST['verification_status'] ?? '');
    $verifDate  = cleanUtf8($_POST['verification_date'] ?? '');
    $filedBy    = cleanUtf8($_POST['filed_by'] ?? '');
    $mobile     = cleanUtf8($_POST['mobile_no'] ?? '');
    $amount     = cleanUtf8($_POST['amount'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');

    $hasVal = (
        $sNo !== '' || $entityName !== '' || $entityType !== '' || $originDate !== '' ||
        $pan !== '' || $pass !== '' || $remark !== '' || $verif !== '' ||
        $verifDate !== '' || $filedBy !== '' || $mobile !== '' || $amount !== '' || $notes !== ''
    );

    $targetAy = $selectedAy === 'ALL' ? 'ALL' : $mAy;

    if (!$hasVal) {
        redirectWithFlash($targetAy, '', "Enter at least one field before saving.");
    } else {
        $stmtIns = $conn->prepare("
            INSERT INTO `itr_compliance_records`
            (`return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        if ($stmtIns) {
            $stmtIns->bind_param(
                "sssssssssssssss",
                $mAy, $sNo, $entityName, $entityType, $originDate, $pan, $pass,
                $remark, $verif, $verifDate, $filedBy, $mobile, $amount, $notes, $adminName
            );
            if ($stmtIns->execute()) {
                $stmtIns->close();
                redirectWithFlash($targetAy, "Saved ITR row for AY {$mAy}.");
            }
            $errMsg = $stmtIns->error;
            $stmtIns->close();
            redirectWithFlash($targetAy, '', "Could not save entry: " . htmlspecialchars($errMsg));
        }
    }
}

// Import CSV / XLSX File
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['import_itr_csv'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackAy = $selectedAy === 'ALL' ? '2026-27' : $selectedAy;
    $impAy = normalizeAy((string)($_POST['return_ay'] ?? $fallbackAy), $fallbackAy);
    $targetAy = $selectedAy === 'ALL' ? 'ALL' : $impAy;

    if (!isset($_FILES['sheet_file']) || ($_FILES['sheet_file']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        redirectWithFlash($targetAy, '', "Please choose or drop a valid CSV or Excel (.xlsx) file to import.");
    } else {
        $tmpPath = (string)$_FILES['sheet_file']['tmp_name'];
        $origName = (string)$_FILES['sheet_file']['name'];
        $ext = strtolower(pathinfo($origName, PATHINFO_EXTENSION));

        if (!in_array($ext, ['csv', 'txt', 'xlsx'], true)) {
            redirectWithFlash($targetAy, '', "Only .csv and .xlsx files are allowed for import.");
        } else {
            try {
                $allRows = readSpreadsheetRows($tmpPath, $ext);
                $colMap = [
                    's_no'                => 0,
                    'entity_name'         => 1,
                    'entity_type'         => 2,
                    'origin_date'         => 3,
                    'pan'                 => 4,
                    'portal_password'     => 5,
                    'remark'              => 6,
                    'return_ay'           => 7,
                    'verification_status' => 8,
                    'verification_date'   => 9,
                    'filed_by'            => 10,
                    'mobile_no'           => 11,
                    'amount'              => 12,
                    'notes_remarks'       => 13,
                ];

                $headerFound = false;
                $insertedCount = 0;

                $stmtImp = $conn->prepare("
                    INSERT INTO `itr_compliance_records`
                    (`return_ay`, `s_no`, `entity_name`, `entity_type`, `origin_date`, `pan`, `portal_password`, `remark`, `verification_status`, `verification_date`, `filed_by`, `mobile_no`, `amount`, `notes_remarks`, `created_by`)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                ");

                foreach ($allRows as $cols) {
                    if (trim(implode('', $cols)) === '') {
                        continue;
                    }

                    if (!$headerFound) {
                        $normCells = array_map('normalizeHeader', $cols);
                        $hasEntity = in_array('name_of_entity', $normCells, true)
                            || in_array('entity_name', $normCells, true)
                            || in_array('name', $normCells, true);
                        $hasPan = in_array('pan', $normCells, true);

                        if ($hasEntity || $hasPan) {
                            $headerFound = true;
                            foreach ($normCells as $idx => $key) {
                                if (in_array($key, ['s_no', 'sno', 'sr_no', 'sl_no'], true)) {
                                    $colMap['s_no'] = $idx;
                                } elseif (in_array($key, ['name_of_entity', 'entity_name', 'name', 'client_name'], true)) {
                                    $colMap['entity_name'] = $idx;
                                } elseif (in_array($key, ['entity_type', 'type'], true)) {
                                    $colMap['entity_type'] = $idx;
                                } elseif (in_array($key, ['origin_date', 'dob', 'date_of_birth'], true)) {
                                    $colMap['origin_date'] = $idx;
                                } elseif ($key === 'pan') {
                                    $colMap['pan'] = $idx;
                                } elseif (in_array($key, ['password', 'portal_password'], true)) {
                                    $colMap['portal_password'] = $idx;
                                } elseif ($key === 'remark') {
                                    $colMap['remark'] = $idx;
                                } elseif (in_array($key, ['return_ay', 'ay', 'assessment_year'], true)) {
                                    $colMap['return_ay'] = $idx;
                                } elseif (in_array($key, ['verification', 'verification_status', 'status'], true)) {
                                    $colMap['verification_status'] = $idx;
                                } elseif (in_array($key, ['verif_date', 'verification_date', 'verified_date'], true)) {
                                    $colMap['verification_date'] = $idx;
                                } elseif (in_array($key, ['filed_by', 'filer'], true)) {
                                    $colMap['filed_by'] = $idx;
                                } elseif (in_array($key, ['mobile', 'mobile_no', 'phone'], true)) {
                                    $colMap['mobile_no'] = $idx;
                                } elseif (in_array($key, ['amount', 'fee', 'fees'], true)) {
                                    $colMap['amount'] = $idx;
                                } elseif (in_array($key, ['remarks', 'notes', 'note'], true)) {
                                    $colMap['notes_remarks'] = $idx;
                                }
                            }
                        }
                        continue;
                    }

                    $getC = static fn(string $f): string => $cols[$colMap[$f]] ?? '';
                    $sNo        = $getC('s_no');
                    $entityName = $getC('entity_name');
                    $entityType = $getC('entity_type');
                    $originDate = $getC('origin_date');
                    $pan        = strtoupper($getC('pan'));
                    $pass       = $getC('portal_password');
                    $remark     = $getC('remark');
                    $rowAy      = $getC('return_ay') !== '' ? normalizeAy($getC('return_ay'), $impAy) : $impAy;
                    $verif      = $getC('verification_status');
                    $verifDate  = $getC('verification_date');
                    $filedBy    = $getC('filed_by');
                    $mobile     = $getC('mobile_no');
                    $amount     = $getC('amount');
                    $notes      = $getC('notes_remarks');

                    if (
                        $sNo === '' && $entityName === '' && $entityType === '' &&
                        $originDate === '' && $pan === '' && $pass === '' &&
                        $remark === '' && $verif === '' && $verifDate === '' &&
                        $filedBy === '' && $mobile === '' && $amount === '' && $notes === ''
                    ) {
                        continue;
                    }

                    if ($stmtImp) {
                        $stmtImp->bind_param(
                            "sssssssssssssss",
                            $rowAy, $sNo, $entityName, $entityType, $originDate, $pan, $pass,
                            $remark, $verif, $verifDate, $filedBy, $mobile, $amount, $notes, $adminName
                        );
                        if ($stmtImp->execute()) {
                            $insertedCount++;
                        }
                    }
                }

                if ($stmtImp) {
                    $stmtImp->close();
                }
                redirectWithFlash($targetAy, "Imported {$insertedCount} ITR record(s) into the database.");
            } catch (Throwable $ex) {
                redirectWithFlash($targetAy, '', htmlspecialchars(cleanUtf8($ex->getMessage())));
            }
        }
    }
}

// Full Row Edit Save (Only when add_manual_row is NOT '1')
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['add_manual_row'] ?? '') !== '1' && ($_POST['update_full_row'] ?? '') === '1' && isset($conn) && $conn instanceof mysqli) {
    $fallbackAy = $selectedAy === 'ALL' ? '2026-27' : $selectedAy;
    $rowId      = (int)($_POST['row_id'] ?? 0);
    $sNo        = cleanUtf8($_POST['s_no'] ?? '');
    $entityName = cleanUtf8($_POST['entity_name'] ?? '');
    $entityType = cleanUtf8($_POST['entity_type'] ?? '');
    $originDate = cleanUtf8($_POST['origin_date'] ?? '');
    $pan        = strtoupper(cleanUtf8($_POST['pan'] ?? ''));
    $pass       = cleanUtf8($_POST['portal_password'] ?? '');
    $remark     = cleanUtf8($_POST['remark'] ?? '');
    $rowAy      = normalizeAy((string)($_POST['return_ay'] ?? $fallbackAy), $fallbackAy);
    $verif      = cleanUtf8($_POST['verification_status'] ?? '');
    $verifDate  = cleanUtf8($_POST['verification_date'] ?? '');
    $filedBy    = cleanUtf8($_POST['filed_by'] ?? '');
    $mobile     = cleanUtf8($_POST['mobile_no'] ?? '');
    $amount     = cleanUtf8($_POST['amount'] ?? '');
    $notes      = cleanUtf8($_POST['notes_remarks'] ?? '');

    if ($rowId > 0) {
        $stmtUpd = $conn->prepare("
            UPDATE `itr_compliance_records`
            SET `s_no` = ?, `entity_name` = ?, `entity_type` = ?, `origin_date` = ?,
                `pan` = ?, `portal_password` = ?, `remark` = ?, `return_ay` = ?,
                `verification_status` = ?, `verification_date` = ?, `filed_by` = ?,
                `mobile_no` = ?, `amount` = ?, `notes_remarks` = ?
            WHERE `id` = ?
            LIMIT 1
        ");
        if ($stmtUpd) {
            $stmtUpd->bind_param(
                "ssssssssssssssi",
                $sNo, $entityName, $entityType, $originDate, $pan, $pass, $remark,
                $rowAy, $verif, $verifDate, $filedBy, $mobile, $amount, $notes, $rowId
            );
            if ($stmtUpd->execute()) {
                $stmtUpd->close();
                redirectWithFlash($selectedAy, "Saved updated ITR row #{$rowId}.");
            }
            $errMsg = $stmtUpd->error;
            $stmtUpd->close();
            redirectWithFlash($selectedAy, '', "Could not update row: " . htmlspecialchars($errMsg));
        }
    }
}

$ayOptionsSet = [];
foreach ($defaultYearsDesc as $dy) {
    $ayOptionsSet[$dy] = true;
}
if ($selectedAy !== 'ALL') {
    $ayOptionsSet[$selectedAy] = true;
}

$records = [];
if (isset($conn) && $conn instanceof mysqli) {
    $ayRes = $conn->query("SELECT DISTINCT `return_ay` FROM `itr_compliance_records` WHERE `return_ay` != ''");
    if ($ayRes) {
        while ($rAy = $ayRes->fetch_assoc()) {
            $norm = normalizeAy((string)($rAy['return_ay'] ?? ''), '');
            if ($norm !== '' && $norm !== 'ALL') {
                $ayOptionsSet[$norm] = true;
            }
        }
    }

    if ($selectedAy === 'ALL') {
        $resRec = $conn->query("SELECT * FROM `itr_compliance_records` ORDER BY `return_ay` DESC, `id` ASC");
        if ($resRec) {
            while ($row = $resRec->fetch_assoc()) {
                $cleanRow = [];
                foreach ($row as $k => $v) {
                    $cleanRow[$k] = cleanUtf8($v);
                }
                $cleanRow['return_ay'] = normalizeAy($cleanRow['return_ay'], '2026-27');
                $cleanRow['id'] = (int)($row['id'] ?? 0);
                $records[] = $cleanRow;
            }
        }
    } else {
        $stmtRec = $conn->prepare("SELECT * FROM `itr_compliance_records` WHERE `return_ay` = ? ORDER BY `id` ASC");
        if ($stmtRec) {
            $stmtRec->bind_param("s", $selectedAy);
            $stmtRec->execute();
            $resRec = $stmtRec->get_result();
            if ($resRec) {
                while ($row = $resRec->fetch_assoc()) {
                    $cleanRow = [];
                    foreach ($row as $k => $v) {
                        $cleanRow[$k] = cleanUtf8($v);
                    }
                    $cleanRow['return_ay'] = normalizeAy($cleanRow['return_ay'], $selectedAy);
                    $cleanRow['id'] = (int)($row['id'] ?? 0);
                    $records[] = $cleanRow;
                }
            }
            $stmtRec->close();
        }
    }
}

$ayList = array_keys($ayOptionsSet);
usort($ayList, static function (string $a, string $b): int {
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
$addedCount = 0;
$notAddedCount = 0;
$verifiedCount = 0;
$pendingVerifCount = 0;
$totalAmountSum = 0.0;
$amountRowsCount = 0;

foreach ($records as &$rec) {
    $hasEntityOrPan = ($rec['entity_name'] !== '' || $rec['pan'] !== '');
    $remarkLower = strtolower($rec['remark']);
    $isMarkedNotAdded = (strpos($remarkLower, 'not added') !== false || strpos($remarkLower, 'pending') !== false || strpos($remarkLower, 'unfiled') !== false);
    $isAdded = ($hasEntityOrPan && !$isMarkedNotAdded);
    $isVerified = (stripos($rec['verification_status'], 'verif') !== false);
    $amtVal = parseNumericAmount($rec['amount']);
    $hasAmount = ($amtVal !== 0.0);

    $rec['_is_added'] = $isAdded ? 1 : 0;
    $rec['_is_verified'] = $isVerified ? 1 : 0;
    $rec['_has_amount'] = $hasAmount ? 1 : 0;

    if ($isAdded) {
        $addedCount++;
    } else {
        $notAddedCount++;
    }

    if ($isVerified) {
        $verifiedCount++;
    } else {
        $pendingVerifCount++;
    }

    if ($hasAmount) {
        $amountRowsCount++;
    }
    $totalAmountSum += $amtVal;
}
unset($rec);

$avgAmountVal = $amountRowsCount > 0 ? ($totalAmountSum / $amountRowsCount) : 0.0;
$addedPct = $totalRecords > 0 ? number_format(($addedCount / $totalRecords) * 100, 1) : '0.0';
$formattedAmountSum = number_format($totalAmountSum, 2, '.', ',');
$formattedAvgAmount = number_format($avgAmountVal, 2, '.', ',');
$verifiedPct = $totalRecords > 0 ? number_format(($verifiedCount / $totalRecords) * 100, 1) : '0.0';
$pendingPct = $totalRecords > 0 ? number_format(($pendingVerifCount / $totalRecords) * 100, 1) : '0.0';
$modalDefaultAy = $selectedAy === 'ALL' ? '2026-27' : $selectedAy;

$recordsJson = json_encode(
    $records,
    JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
    | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
);
if (!is_string($recordsJson) || $recordsJson === '') {
    $recordsJson = '[]';
}

$modalDefaultAyJson = json_encode(
    cleanUtf8($modalDefaultAy),
    JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
    | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
);
if (!is_string($modalDefaultAyJson) || $modalDefaultAyJson === '') {
    $modalDefaultAyJson = '"2026-27"';
}

$selectedAyJson = json_encode(
    cleanUtf8($selectedAy),
    JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
    | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
);
if (!is_string($selectedAyJson) || $selectedAyJson === '') {
    $selectedAyJson = '"ALL"';
}
?>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ITR Compliance Tracker | KKA Admin</title>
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

        .sidebar::-webkit-scrollbar {
            width: 5px;
        }

        .sidebar::-webkit-scrollbar-thumb {
            background-color: var(--orange);
            border-radius: 10px;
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
            box-shadow: 0 4px 12px rgba(255, 140, 0, 0.3);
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

        .profile-info strong {
            display: block;
            font-size: 13px;
            color: #ffffff;
            font-weight: 600;
        }

        .profile-info span {
            font-size: 11px;
            color: var(--orange);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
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
            background: rgba(0, 0, 0, 0.15);
            margin: 2px 0 6px 10px;
            border-radius: 10px;
            padding: 4px 0;
            border-left: 2px solid rgba(255, 140, 0, 0.3);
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
            background: rgba(255, 255, 255, 0.05);
            color: var(--orange);
            padding-left: 14px;
        }

        .show-menu {
            display: block !important;
        }

        .rotate-chevron {
            transform: rotate(180deg);
        }

        /* ================= MAIN WORKSPACE ================= */
        .main {
            margin-left: 280px;
            width: calc(100% - 280px);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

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
            gap: 16px;
        }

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

        .clock-icon i {
            color: var(--orange);
            font-size: 16px;
        }

        .clock-display {
            display: flex;
            flex-direction: column;
        }

        .clock-display span {
            font-size: 9.5px;
            text-transform: uppercase;
            color: var(--text-muted);
            font-weight: 700;
        }

        .clock-display strong {
            font-size: 12.5px;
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

        .header-logout-icon:hover {
            background: var(--danger);
            color: white;
            transform: scale(1.05);
        }

        .content-body {
            padding: 28px 36px;
            flex: 1;
        }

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

        .metric-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
        }

        .metric-card.card-navy::before { background: var(--navy); }
        .metric-card.card-active::before { background: var(--success); }
        .metric-card.card-expiring::before { background: var(--orange); }
        .metric-card.card-expired::before { background: var(--danger); }

        .metric-card:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-md);
            border-color: var(--navy);
        }

        .metric-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 10px;
        }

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

        .metric-card h2 {
            margin: 0;
            font-size: 24px;
            color: var(--text-main);
            font-weight: 800;
            letter-spacing: -0.4px;
        }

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

        .year-select:focus {
            border-color: var(--navy);
            background: #ffffff;
        }

        .search-wrapper {
            position: relative;
            flex-grow: 1;
            min-width: 220px;
        }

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

        .btn-export:hover {
            background: var(--success);
            color: white;
            border-color: var(--success);
        }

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

        .btn-add-primary:hover {
            background: var(--orange);
            transform: translateY(-1px);
        }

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

        .import-bar.dragover {
            border-color: var(--orange);
            background: var(--orange-glow);
        }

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

        .table-scroll {
            overflow-x: auto;
        }

        table.itr-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            white-space: nowrap;
        }

        table.itr-table thead tr.db-summary-row th {
            background: linear-gradient(90deg, var(--navy-dark), var(--navy));
            color: #ffffff;
            padding: 12px 14px;
            font-size: 12px;
            font-weight: 700;
            border-bottom: 2px solid var(--orange);
            letter-spacing: 0.2px;
        }

        table.itr-table thead tr.col-header-row th {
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

        table.itr-table tbody td {
            padding: 13px 14px;
            border-bottom: 1px solid #eef2f6;
            font-size: 13px;
            vertical-align: middle;
            color: var(--text-main);
        }

        table.itr-table tbody tr:nth-child(even) td {
            background: #fcfdff;
        }

        table.itr-table tbody tr:hover td {
            background: #f1f6fc;
        }

        .pill-badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 700;
        }

        .pill-added {
            background: var(--success-bg);
            color: #047857;
            border: 1px solid #a7f3d0;
        }

        .pill-not-added {
            background: var(--orange-glow);
            color: #b45309;
            border: 1px solid #fed7aa;
        }

        .pill-verified {
            background: #e0f2fe;
            color: #0369a1;
            border: 1px solid #bae6fd;
        }

        .pill-pending {
            background: #f1f5f9;
            color: #475569;
            border: 1px solid #e2e8f0;
        }

        .pan-chip {
            background: #f1f5f9;
            color: var(--navy);
            padding: 4px 8px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.4px;
        }

        .action-group {
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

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

        .action-edit-btn:hover {
            background: var(--navy);
            color: #ffffff;
        }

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

        .action-delete-btn:hover {
            background: var(--danger);
            color: #ffffff;
        }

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

        .modal-overlay.open {
            display: flex;
        }

        .modal-content {
            background: var(--card-bg);
            width: 100%;
            max-width: 740px;
            max-height: 90vh;
            overflow-y: auto;
            padding: 28px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            border: 1px solid var(--border);
            animation: modalPop 0.22s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .modal-content.modal-wide {
            max-width: 1120px;
        }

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

        .modal-header h3 {
            margin: 0;
            font-size: 17px;
            color: var(--navy);
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 10px;
        }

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

        .close-modal-btn:hover {
            background: var(--danger-bg);
            color: var(--danger);
        }

        .modal-toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 14px;
        }

        .modal-count-pill {
            background: rgba(11, 60, 116, 0.08);
            color: var(--navy);
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
        }

        table.modal-data-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12.5px;
            white-space: nowrap;
        }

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

        table.modal-data-table td {
            padding: 10px 12px;
            border-bottom: 1px solid #eef2f6;
            vertical-align: middle;
        }

        table.modal-data-table tbody tr:hover td {
            background: #f8fafc;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 14px;
        }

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

        .btn-save:hover {
            background: var(--navy-light);
            transform: translateY(-1px);
        }

        @media (max-width: 1200px) {
            .metrics-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 900px) {
            .sidebar {
                position: static;
                width: 100%;
                height: auto;
            }
            .main {
                margin-left: 0;
                width: 100%;
            }
            body {
                flex-direction: column;
            }
            .content-body {
                padding: 20px 16px;
            }
            .admin-top-bar {
                padding: 14px 16px;
                flex-wrap: wrap;
                gap: 12px;
            }
            .metrics-grid,
            .form-grid {
                grid-template-columns: 1fr;
            }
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
        <a href="itr-tracker.php?ay=<?php echo urlencode($selectedAy); ?>" class="active"><i class="fas fa-receipt"></i> ITR Compliance</a>
        <a href="msme-tracker.php"><i class="fas fa-industry"></i> MSME Clients</a>
         <a href="darpan-tracker.php"><i class="fas fa-handshake"></i> Darpan Clients</a>
         <a href="gem-portal.php"><i class="fas fa-shopping-bag"></i> GeM Portal</a>
        <a href="all-messages.php"><i class="fas fa-inbox"></i> Web Inbox</a>
        <a href="../logout.php" style="margin-top:auto; color:#fca5a5;"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </aside>

    <!-- Main Workspace -->
    <div class="main">
        <header class="admin-top-bar">
            <div class="brand-section">
                <h1>ITR Compliance Tracker</h1>
                <div class="welcome-text">Showing <?php echo htmlspecialchars($selectedAy === 'ALL' ? 'All Years (Descending Order)' : 'AY ' . $selectedAy); ?> &bull; <?php echo (int)$totalRecords; ?> Records</div>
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

            <!-- 4 Clickable Top Summary Boxes -> Each Opens Its Own Dedicated Modal -->
            <div class="metrics-grid">
                <button type="button" class="metric-card card-active" onclick="openBoxModal('added')">
                    <div class="metric-header">
                        <span class="metric-label">Added in DB</span>
                        <div class="metric-icon-box"><i class="fas fa-check-circle"></i></div>
                    </div>
                    <h2><?php echo (int)$addedCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">/ <?php echo (int)$totalRecords; ?></span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> <?php echo htmlspecialchars($addedPct); ?>% added &bull; Not Added: <?php echo (int)$notAddedCount; ?></div>
                </button>

                <button type="button" class="metric-card card-navy" onclick="openBoxModal('verified')">
                    <div class="metric-header">
                        <span class="metric-label">Verified</span>
                        <div class="metric-icon-box"><i class="fas fa-user-check"></i></div>
                    </div>
                    <h2><?php echo (int)$verifiedCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($verifiedPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Verified returns of <?php echo (int)$totalRecords; ?> total rows</div>
                </button>

                <button type="button" class="metric-card card-expiring" onclick="openBoxModal('not_verified')">
                    <div class="metric-header">
                        <span class="metric-label">Not Verified</span>
                        <div class="metric-icon-box"><i class="fas fa-hourglass-half"></i></div>
                    </div>
                    <h2><?php echo (int)$pendingVerifCount; ?> <span style="font-size:14px; font-weight:700; color:var(--text-muted);">(<?php echo htmlspecialchars($pendingPct); ?>%)</span></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Pending verification across <?php echo htmlspecialchars($selectedAy === 'ALL' ? 'all years' : 'AY ' . $selectedAy); ?></div>
                </button>

                <button type="button" class="metric-card card-expired" onclick="openBoxModal('amount')">
                    <div class="metric-header">
                        <span class="metric-label">Amount</span>
                        <div class="metric-icon-box"><i class="fas fa-rupee-sign"></i></div>
                    </div>
                    <h2>&#8377;<?php echo htmlspecialchars($formattedAmountSum); ?></h2>
                    <div class="metric-sub"><i class="fas fa-external-link-alt"></i> Avg &#8377;<?php echo htmlspecialchars($formattedAvgAmount); ?> across <?php echo (int)$amountRowsCount; ?> row(s)</div>
                </button>
            </div>

            <!-- Year Selector, Search & Actions Toolbar -->
            <div class="toolbar-card">
                <form method="get" style="display:flex; align-items:center; gap:8px; margin:0;">
                    <label for="aySelect" style="font-size:12px; font-weight:700; color:var(--navy);">Assessment Year:</label>
                    <select id="aySelect" name="ay" class="year-select" onchange="this.form.submit()">
                        <option value="ALL" <?php echo $selectedAy === 'ALL' ? 'selected' : ''; ?>>All Years</option>
                        <?php foreach ($ayList as $ayOpt): ?>
                            <option value="<?php echo htmlspecialchars($ayOpt); ?>" <?php echo $ayOpt === $selectedAy ? 'selected' : ''; ?>>
                                AY <?php echo htmlspecialchars($ayOpt); ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </form>

                <div class="search-wrapper">
                    <i class="fas fa-search"></i>
                    <input type="text" id="tableSearch" class="search-input" placeholder="Search Entity Name, PAN, AY, Filed By, Mobile, or Remarks..." oninput="filterRows()">
                </div>

                <a href="itr-tracker.php?ay=<?php echo urlencode($selectedAy); ?>&download_itr=1" class="btn-export">
                    <i class="fas fa-file-excel"></i> Export CSV
                </a>

                <button type="button" onclick="openAddModal()" class="btn-add-primary">
                    <i class="fas fa-plus"></i> Add ITR Entry
                </button>
            </div>

            <!-- CSV / Excel (.xlsx) Import Bar -->
            <form method="post" enctype="multipart/form-data" id="importForm">
                <input type="hidden" name="import_itr_csv" value="1">
                <input type="hidden" name="return_ay" value="<?php echo htmlspecialchars($modalDefaultAy); ?>">
                <div id="importDropZone" class="import-bar">
                    <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
                        <i class="fas fa-file-import" style="font-size:18px; color:var(--navy);"></i>
                        <span style="font-size:13px; font-weight:700; color:var(--navy);">Import Excel (.xlsx) or CSV:</span>
                        <input type="file" id="sheetFileInput" name="sheet_file" accept=".csv,.txt,.xlsx" class="file-input-styled" required>
                    </div>
                    <button type="submit" class="btn-add-primary">
                        <i class="fas fa-upload"></i> Upload &amp; Import
                    </button>
                </div>
            </form>

            <!-- ITR Table Card -->
            <div class="card-table">
                <div class="table-scroll">
                    <table class="itr-table">
                        <thead>
                            <tr class="db-summary-row">
                                <th>DB Summary</th>
                                <th>Rows: <?php echo (int)$totalRecords; ?></th>
                                <th>Added: <?php echo (int)$addedCount; ?> (<?php echo htmlspecialchars($addedPct); ?>%)</th>
                                <th>Not Added: <?php echo (int)$notAddedCount; ?></th>
                                <th>PANs: <?php echo (int)$totalRecords; ?></th>
                                <th>&mdash;</th>
                                <th>Added: <?php echo (int)$addedCount; ?></th>
                                <th><?php echo htmlspecialchars($selectedAy === 'ALL' ? 'All Years' : $selectedAy); ?></th>
                                <th>Verif: <?php echo (int)$verifiedCount; ?> (<?php echo htmlspecialchars($verifiedPct); ?>%)</th>
                                <th>Pending: <?php echo (int)$pendingVerifCount; ?></th>
                                <th>&mdash;</th>
                                <th>&mdash;</th>
                                <th>&#8377;<?php echo htmlspecialchars($formattedAmountSum); ?></th>
                                <th>Avg: &#8377;<?php echo htmlspecialchars($formattedAvgAmount); ?></th>
                                <th>&mdash;</th>
                            </tr>
                            <tr class="col-header-row">
                                <th>S-No-</th>
                                <th>Name Of Entity</th>
                                <th>Entity Type</th>
                                <th>Origin Date</th>
                                <th>PAN</th>
                                <th>Password</th>
                                <th>DB / Remark</th>
                                <th>Return AY</th>
                                <th>Verification</th>
                                <th>Verif- Date</th>
                                <th>Filed By</th>
                                <th>Mobile</th>
                                <th>Amount</th>
                                <th>Remarks</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php if (empty($records)): ?>
                                <tr>
                                    <td colspan="15" style="text-align:center; padding:28px; color:var(--text-muted); font-weight:600;">
                                        No ITR records in the database for <?php echo htmlspecialchars($selectedAy === 'ALL' ? 'any year' : 'AY ' . $selectedAy); ?>.
                                    </td>
                                </tr>
                            <?php else: ?>
                                <?php foreach ($records as $rec): ?>
                                    <?php
                                    $isAdded = ($rec['_is_added'] === 1);
                                    $isVerified = ($rec['_is_verified'] === 1);

                                    $searchHaystack = strtolower(implode(' ', [
                                        $rec['s_no'], $rec['entity_name'], $rec['entity_type'],
                                        $rec['origin_date'], $rec['pan'], $rec['remark'],
                                        $rec['return_ay'], $rec['verification_status'],
                                        $rec['verification_date'], $rec['filed_by'],
                                        $rec['mobile_no'], $rec['amount'], $rec['notes_remarks']
                                    ]));
                                    ?>
                                    <tr class="itr-data-row" data-search="<?php echo htmlspecialchars($searchHaystack); ?>">
                                        <td><?php echo htmlspecialchars($rec['s_no']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['entity_name']); ?></strong></td>
                                        <td><?php echo htmlspecialchars($rec['entity_type']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['origin_date']); ?></td>
                                        <td>
                                            <?php if ($rec['pan'] !== ''): ?>
                                                <span class="pan-chip"><?php echo htmlspecialchars($rec['pan']); ?></span>
                                            <?php else: ?>
                                                <span style="color:var(--text-muted);">&mdash;</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?php echo htmlspecialchars($rec['portal_password']); ?></td>
                                        <td>
                                            <span class="pill-badge <?php echo $isAdded ? 'pill-added' : 'pill-not-added'; ?>">
                                                <?php echo htmlspecialchars($rec['remark'] !== '' ? $rec['remark'] : ($isAdded ? 'Added' : 'Not Added')); ?>
                                            </span>
                                        </td>
                                        <td><strong>AY <?php echo htmlspecialchars($rec['return_ay']); ?></strong></td>
                                        <td>
                                            <span class="pill-badge <?php echo $isVerified ? 'pill-verified' : 'pill-pending'; ?>">
                                                <?php echo htmlspecialchars($rec['verification_status'] !== '' ? $rec['verification_status'] : 'Pending'); ?>
                                            </span>
                                        </td>
                                        <td><?php echo htmlspecialchars($rec['verification_date']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['filed_by']); ?></td>
                                        <td><?php echo htmlspecialchars($rec['mobile_no']); ?></td>
                                        <td><strong><?php echo htmlspecialchars($rec['amount']); ?></strong></td>
                                        <td><?php echo htmlspecialchars($rec['notes_remarks']); ?></td>
                                        <td>
                                            <div class="action-group">
                                                <button type="button" class="action-edit-btn" onclick="openEditModalById(<?php echo (int)$rec['id']; ?>)">
                                                    <i class="fas fa-edit"></i> Edit
                                                </button>
                                                <form method="post" style="margin:0;" onsubmit="return confirm('Delete this ITR record permanently?');">
                                                    <input type="hidden" name="delete_row" value="1">
                                                    <input type="hidden" name="delete_id" value="<?php echo (int)$rec['id']; ?>">
                                                    <input type="hidden" name="return_ay" value="<?php echo htmlspecialchars($selectedAy); ?>">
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

    <!-- Modal 1: Added in DB -->
    <div id="modalAdded" class="modal-overlay">
        <div class="modal-content modal-wide">
            <div class="modal-header">
                <h3><i class="fas fa-check-circle" style="color:var(--success);"></i> Added in DB &mdash; Statistics &amp; Records</h3>
                <button type="button" class="close-modal-btn" onclick="closeAllBoxModals()"><i class="fas fa-times"></i></button>
            </div>
            <div class="modal-toolbar">
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <span class="modal-count-pill">Added: <?php echo (int)$addedCount; ?></span>
                    <span class="modal-count-pill">Not Added: <?php echo (int)$notAddedCount; ?></span>
                    <span class="modal-count-pill">Added Rate: <?php echo htmlspecialchars($addedPct); ?>%</span>
                    <span class="modal-count-pill">Total Rows: <?php echo (int)$totalRecords; ?></span>
                </div>
                <input type="text" id="searchAdded" class="search-input" style="max-width:260px;" placeholder="Search added records..." oninput="renderAddedModal()">
            </div>
            <div class="table-scroll">
                <table class="modal-data-table">
                    <thead>
                        <tr>
                            <th>S-No-</th>
                            <th>Name Of Entity</th>
                            <th>Entity Type</th>
                            <th>PAN</th>
                            <th>Return AY</th>
                            <th>DB / Remark</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodyAdded"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Modal 2: Verified Returns -->
    <div id="modalVerified" class="modal-overlay">
        <div class="modal-content modal-wide">
            <div class="modal-header">
                <h3><i class="fas fa-user-check" style="color:var(--navy);"></i> Verified &mdash; Statistics &amp; Records</h3>
                <button type="button" class="close-modal-btn" onclick="closeAllBoxModals()"><i class="fas fa-times"></i></button>
            </div>
            <div class="modal-toolbar">
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <span class="modal-count-pill">Verified: <?php echo (int)$verifiedCount; ?></span>
                    <span class="modal-count-pill">Verified %: <?php echo htmlspecialchars($verifiedPct); ?>%</span>
                    <span class="modal-count-pill">Pending: <?php echo (int)$pendingVerifCount; ?></span>
                </div>
                <input type="text" id="searchVerified" class="search-input" style="max-width:260px;" placeholder="Search verified returns..." oninput="renderVerifiedModal()">
            </div>
            <div class="table-scroll">
                <table class="modal-data-table">
                    <thead>
                        <tr>
                            <th>S-No-</th>
                            <th>Name Of Entity</th>
                            <th>PAN</th>
                            <th>Return AY</th>
                            <th>Verification</th>
                            <th>Verif- Date</th>
                            <th>Filed By</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodyVerified"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Modal 3: Not Verified -->
    <div id="modalNotVerified" class="modal-overlay">
        <div class="modal-content modal-wide">
            <div class="modal-header">
                <h3><i class="fas fa-hourglass-half" style="color:var(--orange);"></i> Not Verified &mdash; Pending Statistics &amp; Records</h3>
                <button type="button" class="close-modal-btn" onclick="closeAllBoxModals()"><i class="fas fa-times"></i></button>
            </div>
            <div class="modal-toolbar">
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <span class="modal-count-pill">Not Verified: <?php echo (int)$pendingVerifCount; ?></span>
                    <span class="modal-count-pill">Pending %: <?php echo htmlspecialchars($pendingPct); ?>%</span>
                    <span class="modal-count-pill">Verified: <?php echo (int)$verifiedCount; ?></span>
                </div>
                <input type="text" id="searchNotVerified" class="search-input" style="max-width:260px;" placeholder="Search unverified rows..." oninput="renderNotVerifiedModal()">
            </div>
            <div class="table-scroll">
                <table class="modal-data-table">
                    <thead>
                        <tr>
                            <th>S-No-</th>
                            <th>Name Of Entity</th>
                            <th>PAN</th>
                            <th>Return AY</th>
                            <th>Verification</th>
                            <th>Mobile</th>
                            <th>Remarks</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodyNotVerified"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Modal 4: Amount -->
    <div id="modalAmount" class="modal-overlay">
        <div class="modal-content modal-wide">
            <div class="modal-header">
                <h3><i class="fas fa-rupee-sign" style="color:var(--danger);"></i> Amount &mdash; Financial Summary &amp; Records</h3>
                <button type="button" class="close-modal-btn" onclick="closeAllBoxModals()"><i class="fas fa-times"></i></button>
            </div>
            <div class="modal-toolbar">
                <div id="amountStatsPills" style="display:flex; gap:8px; flex-wrap:wrap;">
                    <span class="modal-count-pill">Total: &#8377;<?php echo htmlspecialchars($formattedAmountSum); ?></span>
                    <span class="modal-count-pill">Avg: &#8377;<?php echo htmlspecialchars($formattedAvgAmount); ?></span>
                    <span class="modal-count-pill">Rows with Amount: <?php echo (int)$amountRowsCount; ?></span>
                </div>
                <input type="text" id="searchAmount" class="search-input" style="max-width:260px;" placeholder="Search amount records..." oninput="renderAmountModal()">
            </div>
            <div class="table-scroll">
                <table class="modal-data-table">
                    <thead>
                        <tr>
                            <th>S-No-</th>
                            <th>Name Of Entity</th>
                            <th>PAN</th>
                            <th>Return AY</th>
                            <th>Filed By</th>
                            <th>Amount</th>
                            <th>Remarks</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="tbodyAmount"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add / Edit Modal -->
    <div id="itrModal" class="modal-overlay">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="itrModalTitle"><i class="fas fa-receipt"></i> ITR Compliance Record</h3>
                <button type="button" class="close-modal-btn" onclick="closeItrModal()"><i class="fas fa-times"></i></button>
            </div>

            <form method="post">
                <input type="hidden" id="flagAddRow" name="add_manual_row" value="1">
                <input type="hidden" id="flagUpdateRow" name="update_full_row" value="0">
                <input type="hidden" id="formRowId" name="row_id" value="">

                <div class="form-grid">
                    <div class="form-group">
                        <label>S-No-</label>
                        <input type="text" name="s_no" id="f_s_no">
                    </div>
                    <div class="form-group">
                        <label>Name Of Entity</label>
                        <input type="text" name="entity_name" id="f_entity_name">
                    </div>
                    <div class="form-group">
                        <label>Entity Type</label>
                        <input type="text" name="entity_type" id="f_entity_type" placeholder="Individual / Firm / Company">
                    </div>
                    <div class="form-group">
                        <label>Origin Date</label>
                        <input type="text" name="origin_date" id="f_origin_date" placeholder="DD-MM-YYYY">
                    </div>
                    <div class="form-group">
                        <label>PAN</label>
                        <input type="text" name="pan" id="f_pan" placeholder="ABCDE1234F">
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="text" name="portal_password" id="f_portal_password">
                    </div>
                    <div class="form-group">
                        <label>Remark (Added / Not Added / Filed)</label>
                        <input type="text" name="remark" id="f_remark" placeholder="Added / Not Added">
                    </div>
                    <div class="form-group">
                        <label>Return AY</label>
                        <input type="text" name="return_ay" id="f_return_ay" list="aySuggestions" value="<?php echo htmlspecialchars($modalDefaultAy); ?>">
                        <datalist id="aySuggestions">
                            <?php foreach ($ayList as $ayOpt): ?>
                                <option value="<?php echo htmlspecialchars($ayOpt); ?>"></option>
                            <?php endforeach; ?>
                        </datalist>
                    </div>
                    <div class="form-group">
                        <label>Verification</label>
                        <input type="text" name="verification_status" id="f_verification_status" placeholder="Verified / Pending">
                    </div>
                    <div class="form-group">
                        <label>Verif- Date</label>
                        <input type="text" name="verification_date" id="f_verification_date" placeholder="DD-MM-YYYY">
                    </div>
                    <div class="form-group">
                        <label>Filed By</label>
                        <input type="text" name="filed_by" id="f_filed_by">
                    </div>
                    <div class="form-group">
                        <label>Mobile</label>
                        <input type="text" name="mobile_no" id="f_mobile_no">
                    </div>
                    <div class="form-group">
                        <label>Amount</label>
                        <input type="text" name="amount" id="f_amount">
                    </div>
                    <div class="form-group">
                        <label>Remarks</label>
                        <input type="text" name="notes_remarks" id="f_notes_remarks">
                    </div>
                </div>

                <button type="submit" class="btn-save"><i class="fas fa-check-circle"></i> Save Record</button>
            </form>
        </div>
    </div>

    <script>
        const ITR_RECORDS = <?php echo $recordsJson; ?>;
        const MODAL_DEFAULT_AY = <?php echo $modalDefaultAyJson; ?>;
        const SELECTED_AY = <?php echo $selectedAyJson; ?>;

        function escapeHtml(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#039;');
        }

        function parseNum(val) {
            const cleaned = String(val ?? '').replace(/[^0-9.-]/g, '');
            const num = parseFloat(cleaned);
            return Number.isFinite(num) ? num : 0;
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
            document.querySelectorAll('.itr-data-row').forEach(row => {
                const hay = row.getAttribute('data-search') || '';
                row.style.display = (!q || hay.includes(q)) ? '' : 'none';
            });
        }

        function rowActionsHtml(id) {
            return `
                <div class="action-group">
                    <button type="button" class="action-edit-btn" onclick="closeAllBoxModals(); openEditModalById(${Number(id)});">
                        <i class="fas fa-edit"></i> Edit
                    </button>
                    <form method="post" style="margin:0;" onsubmit="return confirm('Delete this ITR record permanently?');">
                        <input type="hidden" name="delete_row" value="1">
                        <input type="hidden" name="delete_id" value="${Number(id)}">
                        <input type="hidden" name="return_ay" value="${escapeHtml(SELECTED_AY)}">
                        <button type="submit" class="action-delete-btn">
                            <i class="fas fa-trash"></i> Delete
                        </button>
                    </form>
                </div>
            `;
        }

        function closeAllBoxModals() {
            ['modalAdded', 'modalVerified', 'modalNotVerified', 'modalAmount'].forEach(id => {
                document.getElementById(id)?.classList.remove('open');
            });
        }

        function openBoxModal(type) {
            closeAllBoxModals();
            if (type === 'added') {
                const inp = document.getElementById('searchAdded');
                if (inp) inp.value = '';
                renderAddedModal();
                document.getElementById('modalAdded')?.classList.add('open');
            } else if (type === 'verified') {
                const inp = document.getElementById('searchVerified');
                if (inp) inp.value = '';
                renderVerifiedModal();
                document.getElementById('modalVerified')?.classList.add('open');
            } else if (type === 'not_verified') {
                const inp = document.getElementById('searchNotVerified');
                if (inp) inp.value = '';
                renderNotVerifiedModal();
                document.getElementById('modalNotVerified')?.classList.add('open');
            } else if (type === 'amount') {
                const inp = document.getElementById('searchAmount');
                if (inp) inp.value = '';
                renderAmountModal();
                document.getElementById('modalAmount')?.classList.add('open');
            }
        }

        function renderAddedModal() {
            const q = (document.getElementById('searchAdded')?.value || '').trim().toLowerCase();
            const tbody = document.getElementById('tbodyAdded');
            if (!tbody) return;

            const rows = ITR_RECORDS.filter(r => Number(r._is_added) === 1 && (
                !q || [r.s_no, r.entity_name, r.entity_type, r.pan, r.return_ay, r.remark].join(' ').toLowerCase().includes(q)
            ));

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="7" style="text-align:center; padding:20px; color:#64748b;">No added records match.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => `
                <tr>
                    <td>${escapeHtml(r.s_no)}</td>
                    <td><strong>${escapeHtml(r.entity_name)}</strong></td>
                    <td>${escapeHtml(r.entity_type)}</td>
                    <td>${r.pan ? `<span class="pan-chip">${escapeHtml(r.pan)}</span>` : '&mdash;'}</td>
                    <td><strong>AY ${escapeHtml(r.return_ay)}</strong></td>
                    <td><span class="pill-badge pill-added">${escapeHtml(r.remark || 'Added')}</span></td>
                    <td>${rowActionsHtml(r.id)}</td>
                </tr>
            `).join('');
        }

        function renderVerifiedModal() {
            const q = (document.getElementById('searchVerified')?.value || '').trim().toLowerCase();
            const tbody = document.getElementById('tbodyVerified');
            if (!tbody) return;

            const rows = ITR_RECORDS.filter(r => Number(r._is_verified) === 1 && (
                !q || [r.s_no, r.entity_name, r.pan, r.return_ay, r.verification_status, r.verification_date, r.filed_by].join(' ').toLowerCase().includes(q)
            ));

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="8" style="text-align:center; padding:20px; color:#64748b;">No verified records match.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => `
                <tr>
                    <td>${escapeHtml(r.s_no)}</td>
                    <td><strong>${escapeHtml(r.entity_name)}</strong></td>
                    <td>${r.pan ? `<span class="pan-chip">${escapeHtml(r.pan)}</span>` : '&mdash;'}</td>
                    <td><strong>AY ${escapeHtml(r.return_ay)}</strong></td>
                    <td><span class="pill-badge pill-verified">${escapeHtml(r.verification_status || 'Verified')}</span></td>
                    <td>${escapeHtml(r.verification_date)}</td>
                    <td>${escapeHtml(r.filed_by)}</td>
                    <td>${rowActionsHtml(r.id)}</td>
                </tr>
            `).join('');
        }

        function renderNotVerifiedModal() {
            const q = (document.getElementById('searchNotVerified')?.value || '').trim().toLowerCase();
            const tbody = document.getElementById('tbodyNotVerified');
            if (!tbody) return;

            const rows = ITR_RECORDS.filter(r => Number(r._is_verified) !== 1 && (
                !q || [r.s_no, r.entity_name, r.pan, r.return_ay, r.verification_status, r.mobile_no, r.notes_remarks].join(' ').toLowerCase().includes(q)
            ));

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="8" style="text-align:center; padding:20px; color:#64748b;">No unverified records match.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => `
                <tr>
                    <td>${escapeHtml(r.s_no)}</td>
                    <td><strong>${escapeHtml(r.entity_name)}</strong></td>
                    <td>${r.pan ? `<span class="pan-chip">${escapeHtml(r.pan)}</span>` : '&mdash;'}</td>
                    <td><strong>AY ${escapeHtml(r.return_ay)}</strong></td>
                    <td><span class="pill-badge pill-pending">${escapeHtml(r.verification_status || 'Pending')}</span></td>
                    <td>${escapeHtml(r.mobile_no)}</td>
                    <td>${escapeHtml(r.notes_remarks)}</td>
                    <td>${rowActionsHtml(r.id)}</td>
                </tr>
            `).join('');
        }

        function renderAmountModal() {
            const q = (document.getElementById('searchAmount')?.value || '').trim().toLowerCase();
            const tbody = document.getElementById('tbodyAmount');
            const statsEl = document.getElementById('amountStatsPills');
            if (!tbody) return;

            const rows = ITR_RECORDS.filter(r => Number(r._has_amount) === 1 && (
                !q || [r.s_no, r.entity_name, r.pan, r.return_ay, r.filed_by, r.amount, r.notes_remarks].join(' ').toLowerCase().includes(q)
            ));

            const sumVal = rows.reduce((acc, r) => acc + parseNum(r.amount), 0);
            const maxVal = rows.reduce((acc, r) => Math.max(acc, parseNum(r.amount)), 0);
            const avgVal = rows.length ? (sumVal / rows.length) : 0;

            if (statsEl) {
                statsEl.innerHTML = `
                    <span class="modal-count-pill">Sum: &#8377;${sumVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                    <span class="modal-count-pill">Avg: &#8377;${avgVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                    <span class="modal-count-pill">Max: &#8377;${maxVal.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                    <span class="modal-count-pill">Rows: ${rows.length}</span>
                `;
            }

            if (!rows.length) {
                tbody.innerHTML = `<tr><td colspan="8" style="text-align:center; padding:20px; color:#64748b;">No amount records match.</td></tr>`;
                return;
            }

            tbody.innerHTML = rows.map(r => `
                <tr>
                    <td>${escapeHtml(r.s_no)}</td>
                    <td><strong>${escapeHtml(r.entity_name)}</strong></td>
                    <td>${r.pan ? `<span class="pan-chip">${escapeHtml(r.pan)}</span>` : '&mdash;'}</td>
                    <td><strong>AY ${escapeHtml(r.return_ay)}</strong></td>
                    <td>${escapeHtml(r.filed_by)}</td>
                    <td><strong>${escapeHtml(r.amount)}</strong></td>
                    <td>${escapeHtml(r.notes_remarks)}</td>
                    <td>${rowActionsHtml(r.id)}</td>
                </tr>
            `).join('');
        }

        function openAddModal() {
            document.getElementById('itrModalTitle').innerHTML = '<i class="fas fa-plus-circle"></i> Add ITR Compliance Record';
            document.getElementById('flagAddRow').value = '1';
            document.getElementById('flagUpdateRow').value = '0';
            document.getElementById('formRowId').value = '';
            ['f_s_no','f_entity_name','f_entity_type','f_origin_date','f_pan','f_portal_password',
             'f_remark','f_verification_status','f_verification_date','f_filed_by',
             'f_mobile_no','f_amount','f_notes_remarks'].forEach(id => {
                const el = document.getElementById(id);
                if (el) el.value = '';
            });
            document.getElementById('f_return_ay').value = MODAL_DEFAULT_AY;
            document.getElementById('itrModal')?.classList.add('open');
        }

        function openEditModalById(rowId) {
            const r = ITR_RECORDS.find(item => Number(item.id) === Number(rowId));
            if (!r) return;
            document.getElementById('itrModalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit ITR Compliance Record';
            document.getElementById('flagAddRow').value = '0';
            document.getElementById('flagUpdateRow').value = '1';
            document.getElementById('formRowId').value = r.id;

            document.getElementById('f_s_no').value = r.s_no || '';
            document.getElementById('f_entity_name').value = r.entity_name || '';
            document.getElementById('f_entity_type').value = r.entity_type || '';
            document.getElementById('f_origin_date').value = r.origin_date || '';
            document.getElementById('f_pan').value = r.pan || '';
            document.getElementById('f_portal_password').value = r.portal_password || '';
            document.getElementById('f_remark').value = r.remark || '';
            document.getElementById('f_return_ay').value = r.return_ay || MODAL_DEFAULT_AY;
            document.getElementById('f_verification_status').value = r.verification_status || '';
            document.getElementById('f_verification_date').value = r.verification_date || '';
            document.getElementById('f_filed_by').value = r.filed_by || '';
            document.getElementById('f_mobile_no').value = r.mobile_no || '';
            document.getElementById('f_amount').value = r.amount || '';
            document.getElementById('f_notes_remarks').value = r.notes_remarks || '';

            document.getElementById('itrModal')?.classList.add('open');
        }

        function closeItrModal() {
            document.getElementById('itrModal')?.classList.remove('open');
        }

        ['modalAdded', 'modalVerified', 'modalNotVerified', 'modalAmount'].forEach(id => {
            document.getElementById(id)?.addEventListener('click', function(e) {
                if (e.target === this) closeAllBoxModals();
            });
        });

        document.getElementById('itrModal')?.addEventListener('click', function(e) {
            if (e.target === this) closeItrModal();
        });
    </script>
</body>

</html>
