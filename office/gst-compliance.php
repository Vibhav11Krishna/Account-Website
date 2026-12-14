<?php
session_start();
include('../db.php');
date_default_timezone_set('Asia/Kolkata');

// 1. Admin Security Check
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

    $conn->query("CREATE TABLE IF NOT EXISTS `gst_compliance_records` (
        `id` INT(11) NOT NULL AUTO_INCREMENT,
        `record_code` VARCHAR(32) DEFAULT NULL,
        `compliance_month` VARCHAR(7) NOT NULL,
        `s_no` INT(11) DEFAULT NULL,
        `client_code` VARCHAR(100) DEFAULT NULL,
        `portal_password` VARCHAR(255) DEFAULT NULL,
        `client_name` VARCHAR(255) NOT NULL DEFAULT '',
        `trade_name` VARCHAR(255) DEFAULT NULL,
        `email_id` VARCHAR(255) DEFAULT NULL,
        `mobile_no` VARCHAR(50) DEFAULT NULL,
        `gstin` VARCHAR(30) DEFAULT NULL,
        `d_type` VARCHAR(50) DEFAULT NULL,
        `r_type` VARCHAR(50) DEFAULT NULL,
        `app_14a` VARCHAR(50) DEFAULT NULL,
        `portal_id_2` VARCHAR(150) DEFAULT NULL,
        `password_2` VARCHAR(255) DEFAULT NULL,
        `otp_mail` VARCHAR(255) DEFAULT NULL,
        `gstr3b_status` VARCHAR(100) NOT NULL DEFAULT '',
        `gstr1_status` VARCHAR(100) NOT NULL DEFAULT '',
        `tds_status` VARCHAR(100) NOT NULL DEFAULT '',
        `cmp08_status` VARCHAR(100) NOT NULL DEFAULT '',
        `bill_status` VARCHAR(100) NOT NULL DEFAULT '',
        `created_by` VARCHAR(255) DEFAULT NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`),
        KEY `idx_record_code` (`record_code`),
        KEY `idx_month` (`compliance_month`),
        KEY `idx_gstin` (`gstin`),
        KEY `idx_client_code` (`client_code`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");
}

$initials = strtoupper(substr(trim((string)$adminName), 0, 1) ?: 'A');

function normalizeComplianceMonth(string $raw): string {
    $val = trim($raw);
    if (preg_match('/^(\d{4})-(0[1-9]|1[0-2])$/', $val, $m)) {
        return $m[1] . '-' . $m[2];
    }
    if (preg_match('/^(0?[1-9]|1[0-2])[\s\/-]+(\d{2})$/', $val, $m)) {
        return '20' . $m[2] . '-' . str_pad($m[1], 2, '0', STR_PAD_LEFT);
    }
    return date('Y-m');
}

// Selected month across any year (YYYY-MM)
$selectedMonth = normalizeComplianceMonth((string)($_GET['month'] ?? ($_POST['compliance_month'] ?? date('Y-m'))));

function formatMonthLabel(string $ym): string {
    $dt = DateTime::createFromFormat('Y-m', $ym);
    return $dt ? strtoupper($dt->format('M')) . " '" . $dt->format('Y') : $ym;
}

function normalizeHeader(string $h): string {
    $h = strtolower(trim($h));
    return preg_replace('/[^a-z0-9]+/', '_', $h) ?? '';
}

function isReturnFiledStatus(string $status): bool {
    $stVal = strtolower(trim($status));
    if ($stVal === '') {
        return false;
    }
    if (
        str_contains($stVal, 'not') ||
        str_contains($stVal, 'pending') ||
        str_contains($stVal, 'unfiled') ||
        $stVal === 'na' ||
        $stVal === 'n/a' ||
        $stVal === 'no'
    ) {
        return false;
    }
    return true;
}

$flashSuccess = '';
$flashError   = '';

// Download Compliance Data CSV for Selected Month
if (isset($_GET['download_compliance']) && $_GET['download_compliance'] === '1') {
    $exportRows = [];
    if (isset($conn) && $conn instanceof mysqli) {
        $stmtExp = $conn->prepare(
            "SELECT * FROM `gst_compliance_records`
             WHERE `compliance_month` = ?
             ORDER BY COALESCE(`s_no`, 999999) ASC, `id` ASC"
        );
        if ($stmtExp) {
            $stmtExp->bind_param("s", $selectedMonth);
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

    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="gstr_compliance_' . $selectedMonth . '.csv"');
    $out = fopen('php://output', 'w');
    fputcsv($out, [
        'S.No.', 'Client', 'Password', 'NAME', 'TRADE NAME', 'EMAIL ID',
        'MOBILE NO.', 'GSTIN', 'D. TYPE', 'R. TYPE', '14A App', 'ID',
        'PASSWORD2', 'OTP Mail', 'GSTR3B', 'GSTR1', 'TDS', 'CMP08', 'Bill Status'
    ]);

    foreach ($exportRows as $r) {
        fputcsv($out, [
            $r['s_no'] ?? '',
            $r['client_code'] ?? '',
            $r['portal_password'] ?? '',
            $r['client_name'] ?? '',
            $r['trade_name'] ?? '',
            $r['email_id'] ?? '',
            $r['mobile_no'] ?? '',
            $r['gstin'] ?? '',
            $r['d_type'] ?? '',
            $r['r_type'] ?? '',
            $r['app_14a'] ?? '',
            $r['portal_id_2'] ?? '',
            $r['password_2'] ?? '',
            $r['otp_mail'] ?? '',
            $r['gstr3b_status'] ?? '',
            $r['gstr1_status'] ?? '',
            $r['tds_status'] ?? '',
            $r['cmp08_status'] ?? '',
            $r['bill_status'] ?? '',
        ]);
    }

    fclose($out);
    exit();
}

// Add Row Manually (All columns optional)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_manual_row']) && isset($conn) && $conn instanceof mysqli) {
    $mMonth     = normalizeComplianceMonth((string)($_POST['compliance_month'] ?? $selectedMonth));
    $sNo        = ($_POST['s_no'] ?? '') !== '' ? (int)$_POST['s_no'] : null;
    $clientCode = trim((string)($_POST['client_code'] ?? ''));
    $pass1      = trim((string)($_POST['portal_password'] ?? ''));
    $cName      = trim((string)($_POST['client_name'] ?? ''));
    $tName      = trim((string)($_POST['trade_name'] ?? ''));
    $cEmail     = trim((string)($_POST['email_id'] ?? ''));
    $mobile     = trim((string)($_POST['mobile_no'] ?? ''));
    $gstin      = strtoupper(trim((string)($_POST['gstin'] ?? '')));
    $dType      = trim((string)($_POST['d_type'] ?? ''));
    $rType      = trim((string)($_POST['r_type'] ?? ''));
    $app14a     = trim((string)($_POST['app_14a'] ?? ''));
    $pid2       = trim((string)($_POST['portal_id_2'] ?? ''));
    $pass2      = trim((string)($_POST['password_2'] ?? ''));
    $otpMail    = trim((string)($_POST['otp_mail'] ?? ''));
    $g3b        = trim((string)($_POST['gstr3b_status'] ?? ''));
    $g1         = trim((string)($_POST['gstr1_status'] ?? ''));
    $tds        = trim((string)($_POST['tds_status'] ?? ''));
    $cmp08      = trim((string)($_POST['cmp08_status'] ?? ''));
    $billSt     = trim((string)($_POST['bill_status'] ?? ''));

    $hasAnyValue = (
        $sNo !== null || $clientCode !== '' || $pass1 !== '' || $cName !== '' ||
        $tName !== '' || $cEmail !== '' || $mobile !== '' || $gstin !== '' ||
        $dType !== '' || $rType !== '' || $app14a !== '' || $pid2 !== '' ||
        $pass2 !== '' || $otpMail !== '' || $g3b !== '' || $g1 !== '' ||
        $tds !== '' || $cmp08 !== '' || $billSt !== ''
    );

    if (!$hasAnyValue) {
        $flashError = "Enter at least one field before saving.";
    } else {
        $stmtIns = $conn->prepare(
            "INSERT INTO `gst_compliance_records`
             (`compliance_month`, `s_no`, `client_code`, `portal_password`, `client_name`, `trade_name`, `email_id`, `mobile_no`, `gstin`, `d_type`, `r_type`, `app_14a`, `portal_id_2`, `password_2`, `otp_mail`, `gstr3b_status`, `gstr1_status`, `tds_status`, `cmp08_status`, `bill_status`, `created_by`)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
        );
        if ($stmtIns) {
            $stmtIns->bind_param(
                "sisssssssssssssssssss",
                $mMonth, $sNo, $clientCode, $pass1, $cName, $tName, $cEmail, $mobile,
                $gstin, $dType, $rType, $app14a, $pid2, $pass2, $otpMail,
                $g3b, $g1, $tds, $cmp08, $billSt, $adminName
            );
            if ($stmtIns->execute()) {
                $selectedMonth = $mMonth;
                $flashSuccess = "Saved compliance row for " . htmlspecialchars(formatMonthLabel($mMonth)) . ".";
            } else {
                $flashError = "Could not save entry: " . htmlspecialchars($stmtIns->error);
            }
            $stmtIns->close();
        }
    }
}

// Import CSV File into Selected Month
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['import_sheet']) && isset($conn) && $conn instanceof mysqli) {
    $impMonth = normalizeComplianceMonth((string)($_POST['compliance_month'] ?? $selectedMonth));
    $selectedMonth = $impMonth;

    if (!isset($_FILES['sheet_file']) || ($_FILES['sheet_file']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        $flashError = "Please choose or drop a valid CSV file to import.";
    } else {
        $tmpPath = (string)$_FILES['sheet_file']['tmp_name'];
        $origName = (string)$_FILES['sheet_file']['name'];
        $ext = strtolower(pathinfo($origName, PATHINFO_EXTENSION));

        if (!in_array($ext, ['csv', 'txt'], true)) {
            $flashError = "Only .csv files are allowed for import.";
        } else {
            $handle = fopen($tmpPath, 'r');
            if (!$handle) {
                $flashError = "Unable to read the uploaded CSV file.";
            } else {
                $headerMap = [];
                $insertedCount = 0;
                $skippedSummaryCount = 0;

                $stmtImp = $conn->prepare(
                    "INSERT INTO `gst_compliance_records`
                     (`compliance_month`, `s_no`, `client_code`, `portal_password`, `client_name`, `trade_name`, `email_id`, `mobile_no`, `gstin`, `d_type`, `r_type`, `app_14a`, `portal_id_2`, `password_2`, `otp_mail`, `gstr3b_status`, `gstr1_status`, `tds_status`, `cmp08_status`, `bill_status`, `created_by`)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                );

                while (($cols = fgetcsv($handle)) !== false) {
                    $nonEmpty = array_filter($cols, static fn($v) => trim((string)$v) !== '');
                    if (empty($nonEmpty)) {
                        continue;
                    }

                    if (empty($headerMap)) {
                        $joined = strtolower(implode(' ', $cols));
                        if (str_contains($joined, 'gstin') || str_contains($joined, 'trade') || str_contains($joined, 'gstr3b') || str_contains($joined, 'client')) {
                            foreach ($cols as $idx => $colTitle) {
                                $key = normalizeHeader((string)$colTitle);
                                if ($key !== '') {
                                    $headerMap[$key] = $idx;
                                }
                            }
                            continue;
                        }
                    }

                    $lineLower = strtolower(implode(' ', $cols));
                    if (
                        str_contains($lineLower, 'no. of clinets') ||
                        str_contains($lineLower, 'no. of clients') ||
                        str_contains($lineLower, 'no. of filing') ||
                        str_contains($lineLower, 'not filed') ||
                        str_contains($lineLower, 'return type')
                    ) {
                        $skippedSummaryCount++;
                        continue;
                    }

                    $getByKeys = static function (array $keys, int $fallbackIdx) use ($cols, $headerMap): string {
                        foreach ($keys as $k) {
                            if (isset($headerMap[$k]) && isset($cols[$headerMap[$k]])) {
                                return trim((string)$cols[$headerMap[$k]]);
                            }
                        }
                        return isset($cols[$fallbackIdx]) ? trim((string)$cols[$fallbackIdx]) : '';
                    };

                    $sNoRaw     = $getByKeys(['s_no', 'sno', 'sr_no', 'sl_no'], 0);
                    $sNo        = is_numeric($sNoRaw) ? (int)$sNoRaw : null;
                    $clientCode = $getByKeys(['client', 'client_id', 'client_code', 'code'], 1);
                    $pass1      = $getByKeys(['password', 'pwd', 'portal_password'], 2);
                    $cName      = $getByKeys(['name', 'client_name', 'party_name'], 3);
                    $tName      = $getByKeys(['trade_name', 'tradename', 'firm_name', 'company'], 4);
                    $cEmail     = $getByKeys(['email_id', 'email', 'mail'], 5);
                    $mobile     = $getByKeys(['mobile_no', 'mobile', 'phone', 'contact'], 6);
                    $gstin      = strtoupper($getByKeys(['gstin', 'gst_no', 'gst_number'], 7));
                    $dType      = $getByKeys(['d_type', 'dtype', 'dealer_type'], 8);
                    $rType      = $getByKeys(['r_type', 'rtype', 'return_type', 'scheme'], 9);
                    $app14a     = $getByKeys(['14a_app', '14a', 'app_14a'], 10);
                    $pid2       = $getByKeys(['id', 'portal_id_2', 'gst_id'], 11);
                    $pass2      = $getByKeys(['password2', 'password_2', 'pwd2'], 12);
                    $otpMail    = $getByKeys(['otp_mail', 'otp_email'], 13);
                    $g3b        = $getByKeys(['gstr3b', 'gstr_3b', '3b'], 14);
                    $g1         = $getByKeys(['gstr1', 'gstr_1', 'r1'], 15);
                    $tds        = $getByKeys(['tds'], 16);
                    $cmp08      = $getByKeys(['cmp08', 'cmp_08'], 17);
                    $billSt     = $getByKeys(['bill_status', 'billing_status', 'bill'], 18);

                    if ($stmtImp) {
                        $stmtImp->bind_param(
                            "sisssssssssssssssssss",
                            $impMonth, $sNo, $clientCode, $pass1, $cName, $tName, $cEmail, $mobile,
                            $gstin, $dType, $rType, $app14a, $pid2, $pass2, $otpMail,
                            $g3b, $g1, $tds, $cmp08, $billSt, $adminName
                        );
                        if ($stmtImp->execute()) {
                            $insertedCount++;
                        }
                    }
                }
                if ($stmtImp) {
                    $stmtImp->close();
                }
                fclose($handle);
                $msg = "Imported {$insertedCount} CSV row(s) into " . htmlspecialchars(formatMonthLabel($impMonth)) . ".";
                if ($skippedSummaryCount > 0) {
                    $msg .= " Excluded {$skippedSummaryCount} summary row(s) from client rows.";
                }
                $flashSuccess = $msg;
            }
        }
    }
}

// Full Row Edit Save
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_full_row']) && isset($conn) && $conn instanceof mysqli) {
    $rowId      = (int)($_POST['row_id'] ?? 0);
    $sNo        = ($_POST['s_no'] ?? '') !== '' ? (int)$_POST['s_no'] : null;
    $clientCode = trim((string)($_POST['client_code'] ?? ''));
    $pass1      = trim((string)($_POST['portal_password'] ?? ''));
    $cName      = trim((string)($_POST['client_name'] ?? ''));
    $tName      = trim((string)($_POST['trade_name'] ?? ''));
    $cEmail     = trim((string)($_POST['email_id'] ?? ''));
    $mobile     = trim((string)($_POST['mobile_no'] ?? ''));
    $gstin      = strtoupper(trim((string)($_POST['gstin'] ?? '')));
    $dType      = trim((string)($_POST['d_type'] ?? ''));
    $rType      = trim((string)($_POST['r_type'] ?? ''));
    $app14a     = trim((string)($_POST['app_14a'] ?? ''));
    $pid2       = trim((string)($_POST['portal_id_2'] ?? ''));
    $pass2      = trim((string)($_POST['password_2'] ?? ''));
    $otpMail    = trim((string)($_POST['otp_mail'] ?? ''));
    $g3b        = trim((string)($_POST['gstr3b_status'] ?? ''));
    $g1         = trim((string)($_POST['gstr1_status'] ?? ''));
    $tds        = trim((string)($_POST['tds_status'] ?? ''));
    $cmp08      = trim((string)($_POST['cmp08_status'] ?? ''));
    $billSt     = trim((string)($_POST['bill_status'] ?? ''));

    if ($rowId > 0) {
        $stmtFull = $conn->prepare(
            "UPDATE `gst_compliance_records`
             SET `s_no` = ?,
                 `client_code` = ?,
                 `portal_password` = ?,
                 `client_name` = ?,
                 `trade_name` = ?,
                 `email_id` = ?,
                 `mobile_no` = ?,
                 `gstin` = ?,
                 `d_type` = ?,
                 `r_type` = ?,
                 `app_14a` = ?,
                 `portal_id_2` = ?,
                 `password_2` = ?,
                 `otp_mail` = ?,
                 `gstr3b_status` = ?,
                 `gstr1_status` = ?,
                 `tds_status` = ?,
                 `cmp08_status` = ?,
                 `bill_status` = ?
             WHERE `id` = ?"
        );
        if ($stmtFull) {
            $stmtFull->bind_param(
                "issssssssssssssssssi",
                $sNo, $clientCode, $pass1, $cName, $tName, $cEmail, $mobile,
                $gstin, $dType, $rType, $app14a, $pid2, $pass2, $otpMail,
                $g3b, $g1, $tds, $cmp08, $billSt, $rowId
            );
            if ($stmtFull->execute()) {
                $flashSuccess = "Saved all edited changes to the row.";
            } else {
                $flashError = "Could not update row: " . htmlspecialchars($stmtFull->error);
            }
            $stmtFull->close();
        }
    }
}

// Inline Status Update
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_status_row']) && isset($conn) && $conn instanceof mysqli) {
    $rowId  = (int)($_POST['row_id'] ?? 0);
    $g3b    = trim((string)($_POST['gstr3b_status'] ?? ''));
    $g1     = trim((string)($_POST['gstr1_status'] ?? ''));
    $tds    = trim((string)($_POST['tds_status'] ?? ''));
    $cmp08  = trim((string)($_POST['cmp08_status'] ?? ''));
    $billSt = trim((string)($_POST['bill_status'] ?? ''));

    if ($rowId > 0) {
        $stmtUpd = $conn->prepare(
            "UPDATE `gst_compliance_records`
             SET `gstr3b_status` = ?,
                 `gstr1_status` = ?,
                 `tds_status` = ?,
                 `cmp08_status` = ?,
                 `bill_status` = ?
             WHERE `id` = ?"
        );
        if ($stmtUpd) {
            $stmtUpd->bind_param("sssssi", $g3b, $g1, $tds, $cmp08, $billSt, $rowId);
            if ($stmtUpd->execute()) {
                $flashSuccess = "Updated return and bill status.";
            }
            $stmtUpd->close();
        }
    }
}

// Delete Single Row
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['delete_row']) && isset($conn) && $conn instanceof mysqli) {
    $delId = (int)($_POST['row_id'] ?? 0);
    if ($delId > 0) {
        $stmtDel = $conn->prepare("DELETE FROM `gst_compliance_records` WHERE `id` = ?");
        if ($stmtDel) {
            $stmtDel->bind_param("i", $delId);
            if ($stmtDel->execute()) {
                $flashSuccess = "Deleted compliance row.";
            } else {
                $flashError = "Could not delete row: " . htmlspecialchars($stmtDel->error);
            }
            $stmtDel->close();
        }
    }
}

// Clear All Rows for Selected Month
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['clear_month_rows']) && isset($conn) && $conn instanceof mysqli) {
    $clrMonth = normalizeComplianceMonth((string)($_POST['compliance_month'] ?? $selectedMonth));
    $stmtClr = $conn->prepare("DELETE FROM `gst_compliance_records` WHERE `compliance_month` = ?");
    if ($stmtClr) {
        $stmtClr->bind_param("s", $clrMonth);
        if ($stmtClr->execute()) {
            $selectedMonth = $clrMonth;
            $flashSuccess = "Cleared all rows for " . htmlspecialchars(formatMonthLabel($clrMonth)) . ".";
        } else {
            $flashError = "Could not clear month rows: " . htmlspecialchars($stmtClr->error);
        }
        $stmtClr->close();
    }
}

// Fetch Months & Records strictly from Database for Selected Month
$monthsList = [$selectedMonth];
$records = [];
$dbCounts = [
    'total'        => 0,
    'monthly'      => 0,
    'qrmp'         => 0,
    'composition'  => 0,
    'gstr3b_filed' => 0,
    'gstr1_filed'  => 0,
    'tds_filed'    => 0,
    'cmp08_filed'  => 0
];

if (isset($conn) && $conn instanceof mysqli) {
    $mRes = $conn->query("SELECT DISTINCT `compliance_month` FROM `gst_compliance_records` ORDER BY `compliance_month` DESC");
    if ($mRes) {
        while ($mRow = $mRes->fetch_assoc()) {
            $ym = (string)($mRow['compliance_month'] ?? '');
            if ($ym !== '' && !in_array($ym, $monthsList, true)) {
                $monthsList[] = $ym;
            }
        }
    }

    $stmtRows = $conn->prepare(
        "SELECT * FROM `gst_compliance_records`
         WHERE `compliance_month` = ?
         ORDER BY COALESCE(`s_no`, 999999) ASC, `id` ASC"
    );
    if ($stmtRows) {
        $stmtRows->bind_param("s", $selectedMonth);
        $stmtRows->execute();
        $rRes = $stmtRows->get_result();
        if ($rRes) {
            while ($row = $rRes->fetch_assoc()) {
                $records[] = $row;
                $dbCounts['total']++;

                $schemeBlob = strtolower((string)($row['d_type'] ?? '') . ' ' . (string)($row['r_type'] ?? ''));
                if (str_contains($schemeBlob, 'qrmp')) {
                    $dbCounts['qrmp']++;
                } elseif (str_contains($schemeBlob, 'comp')) {
                    $dbCounts['composition']++;
                } else {
                    $dbCounts['monthly']++;
                }

                if (isReturnFiledStatus((string)($row['gstr3b_status'] ?? ''))) {
                    $dbCounts['gstr3b_filed']++;
                }
                if (isReturnFiledStatus((string)($row['gstr1_status'] ?? ''))) {
                    $dbCounts['gstr1_filed']++;
                }
                if (isReturnFiledStatus((string)($row['tds_status'] ?? ''))) {
                    $dbCounts['tds_filed']++;
                }
                if (isReturnFiledStatus((string)($row['cmp08_status'] ?? ''))) {
                    $dbCounts['cmp08_filed']++;
                }
            }
        }
        $stmtRows->close();
    }
}

$reportSummary = [
    'total'   => $dbCounts['total'],
    'monthly' => $dbCounts['monthly'],
    'qrmp'    => $dbCounts['qrmp'],
    'other'   => $dbCounts['composition'],
    'returns' => [
        'GSTR3B' => ['filed' => $dbCounts['gstr3b_filed'], 'not_filed' => max(0, $dbCounts['total'] - $dbCounts['gstr3b_filed'])],
        'GSTR1'  => ['filed' => $dbCounts['gstr1_filed'],  'not_filed' => max(0, $dbCounts['total'] - $dbCounts['gstr1_filed'])],
        'TDS'    => ['filed' => $dbCounts['tds_filed'],    'not_filed' => max(0, $dbCounts['total'] - $dbCounts['tds_filed'])],
        'CMP08'  => ['filed' => $dbCounts['cmp08_filed'],  'not_filed' => max(0, $dbCounts['total'] - $dbCounts['cmp08_filed'])],
    ],
    'source_label' => 'Database (' . formatMonthLabel($selectedMonth) . ')'
];

// Prepare lightweight payload for client return status modal inspection
$clientModalPayload = [];
foreach ($records as $r) {
    $g3bVal = (string)($r['gstr3b_status'] ?? '');
    $g1Val  = (string)($r['gstr1_status'] ?? '');
    $tdsVal = (string)($r['tds_status'] ?? '');
    $cmpVal = (string)($r['cmp08_status'] ?? '');

    $clientModalPayload[] = [
        'id'              => (int)($r['id'] ?? 0),
        's_no'            => (string)($r['s_no'] ?? ''),
        'client_code'     => (string)($r['client_code'] ?? ''),
        'portal_password' => (string)($r['portal_password'] ?? ''),
        'client_name'     => (string)($r['client_name'] ?? ''),
        'trade_name'      => (string)($r['trade_name'] ?? ''),
        'email_id'        => (string)($r['email_id'] ?? ''),
        'mobile_no'       => (string)($r['mobile_no'] ?? ''),
        'gstin'           => (string)($r['gstin'] ?? ''),
        'd_type'          => (string)($r['d_type'] ?? ''),
        'r_type'          => (string)($r['r_type'] ?? ''),
        'app_14a'         => (string)($r['app_14a'] ?? ''),
        'portal_id_2'     => (string)($r['portal_id_2'] ?? ''),
        'password_2'      => (string)($r['password_2'] ?? ''),
        'otp_mail'        => (string)($r['otp_mail'] ?? ''),
        'gstr3b_status'   => $g3bVal,
        'gstr1_status'    => $g1Val,
        'tds_status'      => $tdsVal,
        'cmp08_status'    => $cmpVal,
        'bill_status'     => (string)($r['bill_status'] ?? ''),
        'filed_map'       => [
            'GSTR3B' => isReturnFiledStatus($g3bVal),
            'GSTR1'  => isReturnFiledStatus($g1Val),
            'TDS'    => isReturnFiledStatus($tdsVal),
            'CMP08'  => isReturnFiledStatus($cmpVal),
        ]
    ];
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KKA Admin | GST Compliance Tracker</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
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
            --shadow-lg: 0 20px 30px -10px rgba(11, 60, 116, 0.16);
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

        .show-menu { display: block !important; }
        .rotate-chevron { transform: rotate(180deg); }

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
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(12px);
            padding: 14px 40px;
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 90;
            box-shadow: var(--shadow-sm);
            gap: 16px;
            flex-wrap: wrap;
        }

        .brand-section h1 { margin: 0; font-size: 20px; color: var(--text-main); font-weight: 800; }
        .welcome-text { font-size: 12.5px; color: var(--text-muted); margin-top: 1px; font-weight: 500; }
        .welcome-text span { color: var(--navy); font-weight: 700; }

        .header-right-group { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }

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

        .clock-icon i { color: var(--orange); font-size: 15px; }
        .clock-display { display: flex; flex-direction: column; }
        .clock-display span { font-size: 9px; text-transform: uppercase; color: var(--text-muted); font-weight: 700; }
        .clock-display strong { font-size: 12px; color: var(--text-main); font-weight: 700; }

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

        .header-logout-icon:hover { background: var(--danger); color: white; transform: scale(1.05); }

        .content-body { padding: 32px 40px; flex: 1; display: flex; flex-direction: column; gap: 24px; }

        .container {
            width: 100%;
            background: var(--card-bg);
            padding: 28px 32px;
            border-radius: 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-sm);
        }

        .header-flex {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            border-bottom: 1px solid var(--border);
            padding-bottom: 16px;
            gap: 14px;
            flex-wrap: wrap;
        }

        .period-pill-badge {
            background: var(--orange-glow);
            color: #c2410c;
            padding: 8px 16px;
            border-radius: 10px;
            font-weight: 800;
            font-size: 13px;
            border: 1px solid #ffedd5;
        }

        .stat-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
        }

        .stat {
            background: var(--card-bg);
            padding: 18px 20px;
            border-radius: 16px;
            box-shadow: var(--shadow-sm);
            border: 1px solid var(--border);
            position: relative;
            overflow: hidden;
        }

        .stat::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: var(--navy);
        }

        .stat.warn::before { background: var(--orange); }
        .stat h3 { margin: 0 0 8px; font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.6px; font-weight: 700; }
        .stat h2 { margin: 0; font-size: 22px; color: var(--text-main); font-weight: 800; }

        /* Reports & Charts Block */
        .return-trigger-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
            margin-top: 14px;
        }

        .return-chip-btn {
            border: 1.5px solid var(--border);
            background: #ffffff;
            color: var(--navy);
            border-radius: 10px;
            padding: 8px 13px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .return-chip-btn:hover {
            border-color: var(--orange);
            background: #fffaf3;
        }

        .return-chip-btn .badge-not-filed {
            background: var(--danger-bg);
            color: #b91c1c;
            border: 1px solid #fecaca;
            padding: 2px 7px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
        }

        .return-chip-btn .badge-filed {
            background: var(--success-bg);
            color: #065f46;
            border: 1px solid #a7f3d0;
            padding: 2px 7px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
        }

        .report-grid {
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 20px;
            margin-top: 16px;
        }

        .chart-card {
            background: #f8fafc;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 18px;
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .chart-card h4 {
            margin: 0;
            font-size: 13px;
            font-weight: 800;
            color: var(--navy);
            text-transform: uppercase;
            letter-spacing: 0.4px;
        }

        .chart-box {
            position: relative;
            height: 240px;
            width: 100%;
            background: #ffffff;
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 10px;
        }

        .summary-table-wrap {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 10px;
            background: #ffffff;
            margin-top: 14px;
        }

        .summary-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12px;
        }

        .summary-table th {
            background: var(--navy);
            color: #ffffff;
            padding: 9px 12px;
            text-align: left;
            font-weight: 700;
            border-right: 1px solid rgba(255,255,255,0.15);
            white-space: nowrap;
        }

        .summary-table td {
            background: #ffffff !important;
            color: var(--text-main);
            padding: 9px 12px;
            border-bottom: 1px solid var(--border);
            border-right: 1px solid var(--border);
            font-weight: 700;
            white-space: nowrap;
        }

        .summary-table tbody tr:last-child td { border-bottom: none; }

        .cell-click-btn {
            border: none;
            background: transparent;
            padding: 3px 8px;
            border-radius: 8px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 800;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.15s;
        }

        .cell-click-btn.filed-btn {
            background: var(--success-bg);
            color: #065f46;
            border: 1px solid #a7f3d0;
        }

        .cell-click-btn.filed-btn:hover {
            background: #d1fae5;
        }

        .cell-click-btn.not-filed-btn {
            background: var(--danger-bg);
            color: #b91c1c;
            border: 1px solid #fecaca;
        }

        .cell-click-btn.not-filed-btn:hover {
            background: #fee2e2;
        }

        .cell-click-btn.neutral-btn {
            background: #f1f5f9;
            color: var(--navy);
            border: 1px solid var(--border);
        }

        .cell-click-btn.neutral-btn:hover {
            background: #e2e8f0;
        }

        .services-wrapper {
            background: #f8fafc;
            border: 1px solid var(--border);
            border-left: 4px solid var(--navy);
            padding: 20px;
            border-radius: 14px;
            margin-top: 20px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
        }

        label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: var(--text-muted);
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        input {
            width: 100%;
            padding: 10px 12px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-size: 13px;
            font-family: inherit;
            color: var(--text-main);
            background: #ffffff;
            transition: all 0.2s;
        }

        input:focus {
            border-color: var(--navy);
            outline: none;
            box-shadow: 0 0 0 3px rgba(11, 60, 116, 0.1);
        }

        .btn {
            padding: 10px 16px;
            border-radius: 10px;
            border: none;
            font-weight: 700;
            font-size: 13px;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            text-decoration: none;
            transition: all 0.2s;
        }

        .btn-navy { background: var(--navy); color: #fff; }
        .btn-navy:hover { background: var(--orange); }
        .btn-orange { background: var(--orange); color: #fff; }
        .btn-orange:hover { background: var(--navy); }
        .btn-danger { background: var(--danger); color: #fff; }
        .btn-danger:hover { background: #b91c1c; }
        .btn-outline { background: #fff; color: var(--navy); border: 1.5px solid var(--border); }
        .btn-outline:hover { border-color: var(--orange); color: var(--orange); }

        .drop-zone {
            border: 2px dashed var(--orange);
            background: #fffaf3;
            border-radius: 14px;
            padding: 20px;
            text-align: center;
            transition: 0.2s ease;
        }

        .drop-zone.dragover { background: #ffedd5; border-color: var(--navy); }

        .table-wrap {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 14px;
            margin-top: 14px;
        }

        table { width: 100%; border-collapse: collapse; font-size: 12px; }

        th {
            background: #ea580c;
            color: #fff;
            padding: 11px 9px;
            text-align: left;
            white-space: nowrap;
            border-right: 1px solid rgba(255,255,255,0.2);
            font-weight: 700;
        }

        td {
            padding: 8px 9px;
            border-bottom: 1px solid #bae6fd;
            border-right: 1px solid #bae6fd;
            white-space: nowrap;
            background: #7dd3fc;
        }

        tbody tr:nth-child(even) td { background: #93c5fd; }

        .alert-ok {
            background: var(--success-bg);
            color: #065f46;
            border: 1px solid #a7f3d0;
            padding: 13px 18px;
            border-radius: 12px;
            font-weight: 600;
        }

        .alert-err {
            background: var(--danger-bg);
            color: #991b1b;
            border: 1px solid #fecaca;
            padding: 13px 18px;
            border-radius: 12px;
            font-weight: 600;
        }

        /* Modals */
        .modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.55);
            backdrop-filter: blur(4px);
            z-index: 1000;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .modal-overlay.open { display: flex; }

        .modal-card {
            background: var(--card-bg);
            width: 100%;
            max-width: 820px;
            max-height: 90vh;
            overflow-y: auto;
            padding: 28px;
            border-radius: 20px;
            border: 1px solid var(--border);
            box-shadow: var(--shadow-lg);
        }

        .modal-card.modal-wide {
            max-width: 1080px;
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border);
            gap: 12px;
        }

        .modal-header h3 { margin: 0; color: var(--navy); font-size: 17px; font-weight: 800; }

        .close-modal-btn {
            background: #f1f5f9;
            border: none;
            width: 32px;
            height: 32px;
            border-radius: 50%;
            cursor: pointer;
            color: var(--text-muted);
            font-size: 14px;
            flex-shrink: 0;
        }

        .close-modal-btn:hover { background: var(--danger-bg); color: var(--danger); }

        .modal-filter-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 14px;
            align-items: center;
            justify-content: space-between;
        }

        .modal-table-wrap {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 12px;
        }

        .modal-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12px;
        }

        .modal-table th {
            background: var(--navy);
            color: #ffffff;
            padding: 10px;
            text-align: left;
            white-space: nowrap;
        }

        .modal-table td {
            background: #ffffff !important;
            color: var(--text-main);
            padding: 9px 10px;
            border-bottom: 1px solid var(--border);
            border-right: 1px solid var(--border);
            white-space: nowrap;
        }

        .pill-unfiled {
            background: var(--danger-bg);
            color: #b91c1c;
            border: 1px solid #fecaca;
            padding: 3px 8px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            display: inline-block;
        }

        .pill-filed {
            background: var(--success-bg);
            color: #065f46;
            border: 1px solid #a7f3d0;
            padding: 3px 8px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            display: inline-block;
        }

        @media (max-width: 1200px) {
            .stat-grid { grid-template-columns: repeat(2, 1fr); }
            .form-grid { grid-template-columns: repeat(2, 1fr); }
            .report-grid { grid-template-columns: 1fr; }
        }

        @media (max-width: 1024px) {
            .admin-top-bar, .content-body { padding: 18px 20px; }
            .container { padding: 20px; }
            .form-grid { grid-template-columns: 1fr; }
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
        <a href="gst-compliance.php" class="active"><i class="fas fa-file-invoice-dollar"></i> GST Compliance</a>
        <a href="gst-tracker.php"><i class="fas fa-file-invoice-dollar"></i> GST Clients</a>
         <a href="itr-tracker.php"><i class="fas fa-receipt"></i> ITR Compliance</a>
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
                <h1>GSTR Compliances Tracker</h1>
                <div class="welcome-text">Month-wise filing &amp; compliance sheet for <span><?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?></span></div>
            </div>

            <div class="header-right-group">
                <form method="GET" style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
                    <input type="month" name="month" value="<?php echo htmlspecialchars($selectedMonth); ?>" style="width:auto; padding:7px 11px;">
                    <button type="submit" class="btn btn-navy" style="padding:8px 13px;"><i class="fas fa-calendar-alt"></i> Load</button>
                    <a href="gst-compliance.php?month=<?php echo urlencode($selectedMonth); ?>&download_compliance=1" class="btn btn-outline" style="padding:8px 12px;">
                        <i class="fas fa-file-csv"></i> Export CSV
                    </a>
                </form>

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
                <div class="alert-ok"><i class="fas fa-check-circle"></i> <?php echo $flashSuccess; ?></div>
            <?php endif; ?>
            <?php if ($flashError !== ''): ?>
                <div class="alert-err"><i class="fas fa-exclamation-triangle"></i> <?php echo $flashError; ?></div>
            <?php endif; ?>

            <!-- Summary Metric Cards -->
            <div class="stat-grid">
                <div class="stat">
                    <h3>Total</h3>
                    <h2><?php echo (int)$reportSummary['total']; ?></h2>
                </div>
                <div class="stat warn">
                    <h3>Monthly</h3>
                    <h2><?php echo (int)$reportSummary['monthly']; ?></h2>
                </div>
                <div class="stat">
                    <h3>QRMP</h3>
                    <h2><?php echo (int)$reportSummary['qrmp']; ?></h2>
                </div>
                <div class="stat warn">
                    <h3>Other / Comp</h3>
                    <h2><?php echo (int)$reportSummary['other']; ?></h2>
                </div>
            </div>

            <!-- Compliance Reports & Charts Section -->
            <div class="container">
                <div class="header-flex">
                    <div>
                        <h2 style="margin:0; color:var(--navy); font-weight:800;">Compliance Reports &amp; Filing Charts</h2>
                        <p style="margin:4px 0 0; color:var(--text-muted); font-size:13px;">Click any return button, count, or chart bar to view Not Filed or Filed clients in a modal.</p>
                    </div>
                    <span class="period-pill-badge"><?php echo htmlspecialchars($reportSummary['source_label']); ?></span>
                </div>

                <!-- Quick Clickable Return Buttons -->
                <div class="return-trigger-bar">
                    <?php foreach (['GSTR3B', 'GSTR1', 'TDS', 'CMP08'] as $retCode):
                        $filedCnt = (int)$reportSummary['returns'][$retCode]['filed'];
                        $notFiledCnt = (int)$reportSummary['returns'][$retCode]['not_filed'];
                    ?>
                        <button type="button" class="return-chip-btn" onclick="openReturnStatusModal('<?php echo $retCode; ?>', 'not_filed')">
                            <i class="fas fa-file-signature" style="color:var(--orange);"></i>
                            <span><?php echo $retCode; ?></span>
                            <span class="badge-not-filed">Not Filed: <?php echo $notFiledCnt; ?></span>
                            <span class="badge-filed">Filed: <?php echo $filedCnt; ?></span>
                        </button>
                    <?php endforeach; ?>
                </div>

                <div class="summary-table-wrap">
                    <table class="summary-table">
                        <thead>
                            <tr>
                                <th>Scheme / Metric</th>
                                <th>Count</th>
                                <th>Return Type</th>
                                <th>GSTR3B</th>
                                <th>GSTR1</th>
                                <th>TDS</th>
                                <th>CMP08</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>Total</td>
                                <td><?php echo (int)$reportSummary['total']; ?></td>
                                <td>No. of Filing</td>
                                <?php foreach (['GSTR3B', 'GSTR1', 'TDS', 'CMP08'] as $retCode): ?>
                                    <td>
                                        <button type="button" class="cell-click-btn filed-btn" onclick="openReturnStatusModal('<?php echo $retCode; ?>', 'filed')" title="View <?php echo $retCode; ?> Filed Clients">
                                            <?php echo (int)$reportSummary['returns'][$retCode]['filed']; ?>
                                        </button>
                                    </td>
                                <?php endforeach; ?>
                            </tr>
                            <tr>
                                <td>Monthly</td>
                                <td><?php echo (int)$reportSummary['monthly']; ?></td>
                                <td>Not Filed</td>
                                <?php foreach (['GSTR3B', 'GSTR1', 'TDS', 'CMP08'] as $retCode): ?>
                                    <td>
                                        <button type="button" class="cell-click-btn not-filed-btn" onclick="openReturnStatusModal('<?php echo $retCode; ?>', 'not_filed')" title="View <?php echo $retCode; ?> Not Filed Clients">
                                            <?php echo (int)$reportSummary['returns'][$retCode]['not_filed']; ?>
                                        </button>
                                    </td>
                                <?php endforeach; ?>
                            </tr>
                            <tr>
                                <td>QRMP</td>
                                <td><?php echo (int)$reportSummary['qrmp']; ?></td>
                                <td>All Clients</td>
                                <?php foreach (['GSTR3B', 'GSTR1', 'TDS', 'CMP08'] as $retCode):
                                    $covCnt = (int)$reportSummary['returns'][$retCode]['filed'] + (int)$reportSummary['returns'][$retCode]['not_filed'];
                                ?>
                                    <td>
                                        <button type="button" class="cell-click-btn neutral-btn" onclick="openReturnStatusModal('<?php echo $retCode; ?>', 'all')" title="View All Clients for <?php echo $retCode; ?>">
                                            <?php echo $covCnt; ?>
                                        </button>
                                    </td>
                                <?php endforeach; ?>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div class="report-grid">
                    <div class="chart-card">
                        <h4><i class="fas fa-chart-bar" style="color:var(--orange);"></i> Return Filing vs. Not Filed (Click Bar to Inspect)</h4>
                        <div class="chart-box">
                            <canvas id="filingBarChart"></canvas>
                        </div>
                    </div>
                    <div class="chart-card">
                        <h4><i class="fas fa-chart-pie" style="color:var(--navy);"></i> Client Distribution (Monthly / QRMP)</h4>
                        <div class="chart-box">
                            <canvas id="schemeDoughnutChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Import CSV & Manual Entry -->
            <div class="container">
                <div class="header-flex">
                    <div>
                        <h2 style="margin:0; color:var(--navy); font-weight:800;">Import Compliance CSV &amp; Add Row</h2>
                        <p style="margin:4px 0 0; color:var(--text-muted); font-size:13px;">Drop a CSV file or add rows manually for <?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?> (all columns optional).</p>
                    </div>
                    <span class="period-pill-badge">Period: <?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?></span>
                </div>

                <form method="POST" enctype="multipart/form-data">
                    <div style="margin-bottom:12px; max-width:220px;">
                        <label>Compliance Month</label>
                        <input type="month" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                    </div>
                    <div class="drop-zone" id="sheetDropZone">
                        <p style="margin:0 0 8px; font-weight:700; color:var(--navy);">
                            <i class="fas fa-cloud-upload-alt" style="color:var(--orange);"></i> Drag &amp; drop compliance CSV file here or select a .csv file
                        </p>
                        <input type="file" name="sheet_file" id="sheetFileInput" accept=".csv,.txt" style="max-width:340px; margin:0 auto 12px; display:block;">
                        <button type="submit" name="import_sheet" class="btn btn-orange">
                            <i class="fas fa-file-import"></i> Import CSV into Database
                        </button>
                    </div>
                </form>

                <div class="services-wrapper">
                    <label style="color:var(--navy); font-size:12px; margin-bottom:12px;">
                        <i class="fas fa-plus-circle"></i> Add Row Manually (<?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?> — Optional Columns)
                    </label>
                    <form method="POST">
                        <div style="margin-bottom:14px; max-width:220px;">
                            <label>Compliance Month</label>
                            <input type="month" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                        </div>
                        <div class="form-grid">
                            <div><label>S.No.</label><input type="number" name="s_no" placeholder="Optional"></div>
                            <div><label>Client</label><input type="text" name="client_code" placeholder="Optional"></div>
                            <div><label>Password</label><input type="text" name="portal_password" placeholder="Optional"></div>
                            <div><label>Name</label><input type="text" name="client_name" placeholder="Optional"></div>
                            <div><label>Trade Name</label><input type="text" name="trade_name" placeholder="Optional"></div>
                            <div><label>Email ID</label><input type="text" name="email_id" placeholder="Optional"></div>
                            <div><label>Mobile No.</label><input type="text" name="mobile_no" placeholder="Optional"></div>
                            <div><label>GSTIN</label><input type="text" name="gstin" placeholder="Optional"></div>
                            <div><label>D. Type</label><input type="text" name="d_type" placeholder="Optional"></div>
                            <div><label>R. Type</label><input type="text" name="r_type" placeholder="Optional"></div>
                            <div><label>14A App</label><input type="text" name="app_14a" placeholder="Optional"></div>
                            <div><label>ID</label><input type="text" name="portal_id_2" placeholder="Optional"></div>
                            <div><label>Password2</label><input type="text" name="password_2" placeholder="Optional"></div>
                            <div><label>OTP Mail</label><input type="text" name="otp_mail" placeholder="Optional"></div>
                            <div><label>GSTR3B</label><input type="text" name="gstr3b_status" placeholder="Date or text"></div>
                            <div><label>GSTR1</label><input type="text" name="gstr1_status" placeholder="Date or text"></div>
                            <div><label>TDS</label><input type="text" name="tds_status" placeholder="Date or text"></div>
                            <div><label>CMP08</label><input type="text" name="cmp08_status" placeholder="Date or text"></div>
                            <div><label>Bill Status</label><input type="text" name="bill_status" placeholder="Date or text"></div>
                        </div>
                        <div style="margin-top:16px;">
                            <button type="submit" name="add_manual_row" class="btn btn-navy">
                                <i class="fas fa-save"></i> Save Compliance Row
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Records Table -->
            <div class="container">
                <div class="header-flex">
                    <input type="text" id="complianceSearch" placeholder="Search Client, Trade Name, GSTIN, Email, Mobile..." oninput="filterComplianceRows()" style="max-width:420px;">
                    <div style="display:flex; gap:6px; flex-wrap:wrap; align-items:center;">
                        <?php foreach (array_slice($monthsList, 0, 8) as $mItem): ?>
                            <a href="gst-compliance.php?month=<?php echo urlencode($mItem); ?>" class="btn btn-outline" style="padding:7px 11px; font-size:12px; <?php echo $mItem === $selectedMonth ? 'border-color:var(--orange); background:#fffaf3; color:var(--orange);' : ''; ?>">
                                <?php echo htmlspecialchars(formatMonthLabel($mItem)); ?>
                            </a>
                        <?php endforeach; ?>
                        <?php if (!empty($records)): ?>
                            <form method="POST" style="display:inline;" onsubmit="return confirm('Delete all rows for <?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?>?');">
                                <input type="hidden" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                                <button type="submit" name="clear_month_rows" class="btn btn-danger" style="padding:7px 11px; font-size:12px;">
                                    <i class="fas fa-trash-alt"></i> Clear Month
                                </button>
                            </form>
                        <?php endif; ?>
                    </div>
                </div>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>S.No.</th>
                                <th>Client</th>
                                <th>Password</th>
                                <th>NAME</th>
                                <th>TRADE NAME</th>
                                <th>EMAIL ID</th>
                                <th>MOBILE NO.</th>
                                <th>GSTIN</th>
                                <th>D. TYPE</th>
                                <th>R. TYPE</th>
                                <th>14A App</th>
                                <th>ID</th>
                                <th>PASSWORD2</th>
                                <th>OTP Mail</th>
                                <th>GSTR3B</th>
                                <th>GSTR1</th>
                                <th>TDS</th>
                                <th>CMP08</th>
                                <th>Bill Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                        <?php if (empty($records)): ?>
                            <tr>
                                <td colspan="20" style="text-align:center; padding:24px; background:#fff; color:var(--text-muted);">
                                    No compliance records for <?php echo htmlspecialchars(formatMonthLabel($selectedMonth)); ?> yet.
                                </td>
                            </tr>
                        <?php else: ?>
                            <?php foreach ($records as $r):
                                $rowId = (int)($r['id'] ?? 0);
                                $searchStr = strtolower(implode(' ', [
                                    (string)($r['client_code'] ?? ''),
                                    (string)($r['client_name'] ?? ''),
                                    (string)($r['trade_name'] ?? ''),
                                    (string)($r['gstin'] ?? ''),
                                    (string)($r['email_id'] ?? ''),
                                    (string)($r['mobile_no'] ?? ''),
                                ]));
                                $rowJson = htmlspecialchars(json_encode([
                                    'id'              => $rowId,
                                    's_no'            => (string)($r['s_no'] ?? ''),
                                    'client_code'     => (string)($r['client_code'] ?? ''),
                                    'portal_password' => (string)($r['portal_password'] ?? ''),
                                    'client_name'     => (string)($r['client_name'] ?? ''),
                                    'trade_name'      => (string)($r['trade_name'] ?? ''),
                                    'email_id'        => (string)($r['email_id'] ?? ''),
                                    'mobile_no'       => (string)($r['mobile_no'] ?? ''),
                                    'gstin'           => (string)($r['gstin'] ?? ''),
                                    'd_type'          => (string)($r['d_type'] ?? ''),
                                    'r_type'          => (string)($r['r_type'] ?? ''),
                                    'app_14a'         => (string)($r['app_14a'] ?? ''),
                                    'portal_id_2'     => (string)($r['portal_id_2'] ?? ''),
                                    'password_2'      => (string)($r['password_2'] ?? ''),
                                    'otp_mail'        => (string)($r['otp_mail'] ?? ''),
                                    'gstr3b_status'   => (string)($r['gstr3b_status'] ?? ''),
                                    'gstr1_status'    => (string)($r['gstr1_status'] ?? ''),
                                    'tds_status'      => (string)($r['tds_status'] ?? ''),
                                    'cmp08_status'    => (string)($r['cmp08_status'] ?? ''),
                                    'bill_status'     => (string)($r['bill_status'] ?? ''),
                                ]), ENT_QUOTES, 'UTF-8');
                            ?>
                                <tr class="comp-row" data-search="<?php echo htmlspecialchars($searchStr, ENT_QUOTES); ?>">
                                    <td><?php echo htmlspecialchars((string)($r['s_no'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['client_code'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['portal_password'] ?? '')); ?></td>
                                    <td><strong><?php echo htmlspecialchars((string)($r['client_name'] ?? '')); ?></strong></td>
                                    <td><?php echo htmlspecialchars((string)($r['trade_name'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['email_id'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['mobile_no'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['gstin'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['d_type'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['r_type'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['app_14a'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['portal_id_2'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['password_2'] ?? '')); ?></td>
                                    <td><?php echo htmlspecialchars((string)($r['otp_mail'] ?? '')); ?></td>
                                    <td>
                                        <input type="text" name="gstr3b_status" form="statusForm<?php echo $rowId; ?>" value="<?php echo htmlspecialchars((string)($r['gstr3b_status'] ?? '')); ?>" style="width:105px; padding:5px;">
                                    </td>
                                    <td>
                                        <input type="text" name="gstr1_status" form="statusForm<?php echo $rowId; ?>" value="<?php echo htmlspecialchars((string)($r['gstr1_status'] ?? '')); ?>" style="width:105px; padding:5px;">
                                    </td>
                                    <td>
                                        <input type="text" name="tds_status" form="statusForm<?php echo $rowId; ?>" value="<?php echo htmlspecialchars((string)($r['tds_status'] ?? '')); ?>" style="width:105px; padding:5px;">
                                    </td>
                                    <td>
                                        <input type="text" name="cmp08_status" form="statusForm<?php echo $rowId; ?>" value="<?php echo htmlspecialchars((string)($r['cmp08_status'] ?? '')); ?>" style="width:105px; padding:5px;">
                                    </td>
                                    <td>
                                        <input type="text" name="bill_status" form="statusForm<?php echo $rowId; ?>" value="<?php echo htmlspecialchars((string)($r['bill_status'] ?? '')); ?>" style="width:105px; padding:5px;">
                                    </td>
                                    <td>
                                        <form id="statusForm<?php echo $rowId; ?>" method="POST" style="display:inline;">
                                            <input type="hidden" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                                            <input type="hidden" name="row_id" value="<?php echo $rowId; ?>">
                                        </form>
                                        <form id="deleteForm<?php echo $rowId; ?>" method="POST" style="display:inline;" onsubmit="return confirm('Delete this compliance row?');">
                                            <input type="hidden" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                                            <input type="hidden" name="row_id" value="<?php echo $rowId; ?>">
                                        </form>
                                        <div style="display:flex; gap:5px; align-items:center;">
                                            <button type="submit" name="update_status_row" form="statusForm<?php echo $rowId; ?>" class="btn btn-navy" style="padding:6px 9px;" title="Save Status">
                                                <i class="fas fa-check"></i> Save
                                            </button>
                                            <button type="button" class="btn btn-orange" style="padding:6px 9px;" onclick='openEditModal(<?php echo $rowJson; ?>)' title="Edit Row">
                                                <i class="fas fa-edit"></i> Edit
                                            </button>
                                            <button type="submit" name="delete_row" form="deleteForm<?php echo $rowId; ?>" class="btn btn-danger" style="padding:6px 9px;" title="Delete Row">
                                                <i class="fas fa-trash"></i> Delete
                                            </button>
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

    <!-- Return Filing Status Clients Modal -->
    <div class="modal-overlay" id="returnStatusModal">
        <div class="modal-card modal-wide">
            <div class="modal-header">
                <div>
                    <h3 id="returnModalTitle"><i class="fas fa-list-check" style="color:var(--orange);"></i> Return Clients</h3>
                    <div id="returnModalSubtitle" style="font-size:12.5px; color:var(--text-muted); margin-top:3px;"></div>
                </div>
                <button type="button" class="close-modal-btn" onclick="closeReturnStatusModal()"><i class="fas fa-times"></i></button>
            </div>

            <div class="modal-filter-tabs">
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <button type="button" class="btn btn-danger" id="tabBtnNotFiled" style="padding:7px 12px; font-size:12px;" onclick="setModalFilterMode('not_filed')">
                        <i class="fas fa-times-circle"></i> Not Filed (<span id="countNotFiled">0</span>)
                    </button>
                    <button type="button" class="btn btn-outline" id="tabBtnFiled" style="padding:7px 12px; font-size:12px;" onclick="setModalFilterMode('filed')">
                        <i class="fas fa-check-circle"></i> Filed (<span id="countFiled">0</span>)
                    </button>
                    <button type="button" class="btn btn-outline" id="tabBtnAll" style="padding:7px 12px; font-size:12px;" onclick="setModalFilterMode('all')">
                        <i class="fas fa-users"></i> All (<span id="countAll">0</span>)
                    </button>
                </div>
                <input type="text" id="returnModalSearch" placeholder="Filter inside modal by name, trade name, GSTIN..." oninput="renderReturnModalRows()" style="max-width:300px; padding:7px 11px; font-size:12px;">
            </div>

            <div class="modal-table-wrap">
                <table class="modal-table">
                    <thead>
                        <tr>
                            <th>S.No.</th>
                            <th>Client Code</th>
                            <th>Client Name</th>
                            <th>Trade Name</th>
                            <th>GSTIN</th>
                            <th>Mobile</th>
                            <th>Selected Return</th>
                            <th>Bill Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody id="returnModalTableBody"></tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Edit Row Modal -->
    <div class="modal-overlay" id="editRowModal">
        <div class="modal-card">
            <div class="modal-header">
                <h3><i class="fas fa-edit" style="color:var(--orange);"></i> Edit Compliance Row</h3>
                <button type="button" class="close-modal-btn" onclick="closeEditModal()"><i class="fas fa-times"></i></button>
            </div>
            <form method="POST">
                <input type="hidden" name="compliance_month" value="<?php echo htmlspecialchars($selectedMonth); ?>">
                <input type="hidden" name="row_id" id="edit_row_id">
                <div class="form-grid">
                    <div><label>S.No.</label><input type="number" name="s_no" id="edit_s_no"></div>
                    <div><label>Client</label><input type="text" name="client_code" id="edit_client_code"></div>
                    <div><label>Password</label><input type="text" name="portal_password" id="edit_portal_password"></div>
                    <div><label>Name</label><input type="text" name="client_name" id="edit_client_name"></div>
                    <div><label>Trade Name</label><input type="text" name="trade_name" id="edit_trade_name"></div>
                    <div><label>Email ID</label><input type="text" name="email_id" id="edit_email_id"></div>
                    <div><label>Mobile No.</label><input type="text" name="mobile_no" id="edit_mobile_no"></div>
                    <div><label>GSTIN</label><input type="text" name="gstin" id="edit_gstin"></div>
                    <div><label>D. Type</label><input type="text" name="d_type" id="edit_d_type"></div>
                    <div><label>R. Type</label><input type="text" name="r_type" id="edit_r_type"></div>
                    <div><label>14A App</label><input type="text" name="app_14a" id="edit_app_14a"></div>
                    <div><label>ID</label><input type="text" name="portal_id_2" id="edit_portal_id_2"></div>
                    <div><label>Password2</label><input type="text" name="password_2" id="edit_password_2"></div>
                    <div><label>OTP Mail</label><input type="text" name="otp_mail" id="edit_otp_mail"></div>
                    <div><label>GSTR3B</label><input type="text" name="gstr3b_status" id="edit_gstr3b_status"></div>
                    <div><label>GSTR1</label><input type="text" name="gstr1_status" id="edit_gstr1_status"></div>
                    <div><label>TDS</label><input type="text" name="tds_status" id="edit_tds_status"></div>
                    <div><label>CMP08</label><input type="text" name="cmp08_status" id="edit_cmp08_status"></div>
                    <div><label>Bill Status</label><input type="text" name="bill_status" id="edit_bill_status"></div>
                </div>
                <div style="margin-top:18px; display:flex; gap:10px; justify-content:flex-end;">
                    <button type="button" class="btn btn-outline" onclick="closeEditModal()">Cancel</button>
                    <button type="submit" name="update_full_row" class="btn btn-navy">
                        <i class="fas fa-save"></i> Save Changes
                    </button>
                </div>
            </form>
        </div>
    </div>

   <script>
        <?php
        $cleanModalPayload = array_map(static function (array $row): array {
            array_walk_recursive($row, static function (&$val): void {
                if (is_string($val)) {
                    if (function_exists('mb_convert_encoding')) {
                        $val = mb_convert_encoding($val, 'UTF-8', 'UTF-8');
                    }
                    if (function_exists('iconv')) {
                        $converted = @iconv('UTF-8', 'UTF-8//IGNORE', $val);
                        if ($converted !== false) {
                            $val = $converted;
                        }
                    }
                }
            });
            return $row;
        }, is_array($clientModalPayload) ? $clientModalPayload : []);

        $recordsJson = json_encode(
            $cleanModalPayload,
            JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
        );
        if (!is_string($recordsJson) || $recordsJson === '') {
            $recordsJson = '[]';
        }

        $monthLabelStr = formatMonthLabel($selectedMonth);
        if (function_exists('iconv')) {
            $tmpLabel = @iconv('UTF-8', 'UTF-8//IGNORE', $monthLabelStr);
            if ($tmpLabel !== false) {
                $monthLabelStr = $tmpLabel;
            }
        }
        $monthLabelJson = json_encode(
            $monthLabelStr,
            JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT | (defined('JSON_INVALID_UTF8_SUBSTITUTE') ? JSON_INVALID_UTF8_SUBSTITUTE : 0)
        );
        if (!is_string($monthLabelJson) || $monthLabelJson === '') {
            $monthLabelJson = '""';
        }
        ?>
        const COMPLIANCE_RECORDS = <?php echo $recordsJson; ?>;
        const SELECTED_MONTH_LABEL = <?php echo $monthLabelJson; ?>;
        const RETURN_KEYS = ['GSTR3B', 'GSTR1', 'TDS', 'CMP08'];

        let activeModalReturn = 'GSTR3B';
        let activeModalFilter = 'not_filed';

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

        function toggleMenu(menuId, chevronId) {
            const menu = document.getElementById(menuId);
            const chevron = document.getElementById(chevronId);
            if (menu) menu.classList.toggle('show-menu');
            if (chevron) chevron.classList.toggle('rotate-chevron');
        }

        const dropZone = document.getElementById('sheetDropZone');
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

        function filterComplianceRows() {
            const q = (document.getElementById('complianceSearch')?.value || '').trim().toLowerCase();
            document.querySelectorAll('.comp-row').forEach(row => {
                const hay = row.getAttribute('data-search') || '';
                row.style.display = (!q || hay.includes(q)) ? '' : 'none';
            });
        }

        function getReturnStatusField(retCode) {
            const map = {
                GSTR3B: 'gstr3b_status',
                GSTR1:  'gstr1_status',
                TDS:    'tds_status',
                CMP08:  'cmp08_status'
            };
            return map[retCode] || 'gstr3b_status';
        }

        function openReturnStatusModal(retCode, filterMode) {
            if (!RETURN_KEYS.includes(retCode)) retCode = 'GSTR3B';
            if (!['not_filed', 'filed', 'all'].includes(filterMode)) filterMode = 'not_filed';

            activeModalReturn = retCode;
            activeModalFilter = filterMode;

            const searchInput = document.getElementById('returnModalSearch');
            if (searchInput) searchInput.value = '';

            let filedCount = 0;
            let notFiledCount = 0;
            COMPLIANCE_RECORDS.forEach(item => {
                if (item.filed_map && item.filed_map[retCode]) {
                    filedCount++;
                } else {
                    notFiledCount++;
                }
            });

            document.getElementById('countFiled').textContent = String(filedCount);
            document.getElementById('countNotFiled').textContent = String(notFiledCount);
            document.getElementById('countAll').textContent = String(COMPLIANCE_RECORDS.length);

            syncModalFilterButtons();
            renderReturnModalRows();
            document.getElementById('returnStatusModal')?.classList.add('open');
        }

        function setModalFilterMode(mode) {
            if (!['not_filed', 'filed', 'all'].includes(mode)) return;
            activeModalFilter = mode;
            syncModalFilterButtons();
            renderReturnModalRows();
        }

        function syncModalFilterButtons() {
            const btnNot = document.getElementById('tabBtnNotFiled');
            const btnFiled = document.getElementById('tabBtnFiled');
            const btnAll = document.getElementById('tabBtnAll');

            [btnNot, btnFiled, btnAll].forEach(b => {
                if (!b) return;
                b.className = 'btn btn-outline';
            });

            if (activeModalFilter === 'not_filed' && btnNot) btnNot.className = 'btn btn-danger';
            if (activeModalFilter === 'filed' && btnFiled) btnFiled.className = 'btn btn-navy';
            if (activeModalFilter === 'all' && btnAll) btnAll.className = 'btn btn-orange';

            const modeLabelMap = {
                not_filed: 'Not Filed Clients',
                filed:     'Filed Clients',
                all:       'All Clients'
            };
            const titleEl = document.getElementById('returnModalTitle');
            const subEl = document.getElementById('returnModalSubtitle');
            if (titleEl) {
                titleEl.innerHTML = `<i class="fas fa-list-check" style="color:var(--orange);"></i> ${escapeHtml(activeModalReturn)} — ${escapeHtml(modeLabelMap[activeModalFilter])}`;
            }
            if (subEl) {
                subEl.textContent = `Period: ${SELECTED_MONTH_LABEL} • Click "Edit" on any client to update filing status.`;
            }
        }

        function renderReturnModalRows() {
            const tbody = document.getElementById('returnModalTableBody');
            if (!tbody) return;

            const q = (document.getElementById('returnModalSearch')?.value || '').trim().toLowerCase();
            const statusField = getReturnStatusField(activeModalReturn);

            const filtered = COMPLIANCE_RECORDS.filter(item => {
                const isFiled = Boolean(item.filed_map && item.filed_map[activeModalReturn]);
                if (activeModalFilter === 'not_filed' && isFiled) return false;
                if (activeModalFilter === 'filed' && !isFiled) return false;

                if (q !== '') {
                    const blob = [
                        item.client_code,
                        item.client_name,
                        item.trade_name,
                        item.gstin,
                        item.mobile_no,
                        item[statusField],
                        item.bill_status
                    ].join(' ').toLowerCase();
                    if (!blob.includes(q)) return false;
                }
                return true;
            });

            if (filtered.length === 0) {
                tbody.innerHTML = `<tr><td colspan="9" style="text-align:center; padding:22px; color:#64748b;">No matching clients found for ${escapeHtml(activeModalReturn)} in ${escapeHtml(SELECTED_MONTH_LABEL)}.</td></tr>`;
                return;
            }

            tbody.innerHTML = filtered.map(item => {
                const isFiled = Boolean(item.filed_map && item.filed_map[activeModalReturn]);
                const rawVal = (item[statusField] || '').trim();
                const statusBadge = isFiled
                    ? `<span class="pill-filed">${escapeHtml(rawVal || 'Filed')}</span>`
                    : `<span class="pill-unfiled">${escapeHtml(rawVal || 'Not Filed')}</span>`;

                return `
                    <tr>
                        <td>${escapeHtml(item.s_no)}</td>
                        <td>${escapeHtml(item.client_code)}</td>
                        <td><strong>${escapeHtml(item.client_name)}</strong></td>
                        <td>${escapeHtml(item.trade_name)}</td>
                        <td>${escapeHtml(item.gstin)}</td>
                        <td>${escapeHtml(item.mobile_no)}</td>
                        <td>${statusBadge}</td>
                        <td>${escapeHtml(item.bill_status)}</td>
                        <td>
                            <button type="button" class="btn btn-orange" style="padding:5px 9px; font-size:11px;" onclick="inspectRowFromStatusModal(${Number(item.id)})">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                        </td>
                    </tr>
                `;
            }).join('');
        }

        function inspectRowFromStatusModal(rowId) {
            const target = COMPLIANCE_RECORDS.find(r => Number(r.id) === Number(rowId));
            closeReturnStatusModal();
            if (target) {
                openEditModal(target);
            }
        }

        function closeReturnStatusModal() {
            document.getElementById('returnStatusModal')?.classList.remove('open');
        }

        document.getElementById('returnStatusModal')?.addEventListener('click', function(e) {
            if (e.target === this) closeReturnStatusModal();
        });

        function escapeHtml(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        function openEditModal(row) {
            document.getElementById('edit_row_id').value = row.id || '';
            document.getElementById('edit_s_no').value = row.s_no || '';
            document.getElementById('edit_client_code').value = row.client_code || '';
            document.getElementById('edit_portal_password').value = row.portal_password || '';
            document.getElementById('edit_client_name').value = row.client_name || '';
            document.getElementById('edit_trade_name').value = row.trade_name || '';
            document.getElementById('edit_email_id').value = row.email_id || '';
            document.getElementById('edit_mobile_no').value = row.mobile_no || '';
            document.getElementById('edit_gstin').value = row.gstin || '';
            document.getElementById('edit_d_type').value = row.d_type || '';
            document.getElementById('edit_r_type').value = row.r_type || '';
            document.getElementById('edit_app_14a').value = row.app_14a || '';
            document.getElementById('edit_portal_id_2').value = row.portal_id_2 || '';
            document.getElementById('edit_password_2').value = row.password_2 || '';
            document.getElementById('edit_otp_mail').value = row.otp_mail || '';
            document.getElementById('edit_gstr3b_status').value = row.gstr3b_status || '';
            document.getElementById('edit_gstr1_status').value = row.gstr1_status || '';
            document.getElementById('edit_tds_status').value = row.tds_status || '';
            document.getElementById('edit_cmp08_status').value = row.cmp08_status || '';
            document.getElementById('edit_bill_status').value = row.bill_status || '';
            document.getElementById('editRowModal')?.classList.add('open');
        }

        function closeEditModal() {
            document.getElementById('editRowModal')?.classList.remove('open');
        }

        document.getElementById('editRowModal')?.addEventListener('click', function(e) {
            if (e.target === this) closeEditModal();
        });

        try {
            const barCtx = document.getElementById('filingBarChart');
            if (barCtx && typeof Chart !== 'undefined') {
                new Chart(barCtx, {
                    type: 'bar',
                    data: {
                        labels: ['GSTR3B', 'GSTR1', 'TDS', 'CMP08'],
                        datasets: [
                            {
                                label: 'No. of Filing',
                                data: [
                                    <?php echo (int)$reportSummary['returns']['GSTR3B']['filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['GSTR1']['filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['TDS']['filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['CMP08']['filed']; ?>
                                ],
                                backgroundColor: '#0b3c74',
                                borderRadius: 6
                            },
                            {
                                label: 'Not Filed',
                                data: [
                                    <?php echo (int)$reportSummary['returns']['GSTR3B']['not_filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['GSTR1']['not_filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['TDS']['not_filed']; ?>,
                                    <?php echo (int)$reportSummary['returns']['CMP08']['not_filed']; ?>
                                ],
                                backgroundColor: '#ff8c00',
                                borderRadius: 6
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        onClick: function(_event, elements) {
                            if (!elements || elements.length === 0) return;
                            const el = elements[0];
                            const retCode = RETURN_KEYS[el.index] || 'GSTR3B';
                            const mode = el.datasetIndex === 0 ? 'filed' : 'not_filed';
                            openReturnStatusModal(retCode, mode);
                        },
                        plugins: { legend: { position: 'top' } },
                        scales: { y: { beginAtZero: true } }
                    }
                });
            }
        } catch (err) {
            console.error('Bar chart error:', err);
        }

        try {
            const doughnutCtx = document.getElementById('schemeDoughnutChart');
            if (doughnutCtx && typeof Chart !== 'undefined') {
                new Chart(doughnutCtx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Monthly', 'QRMP', 'Other / Comp'],
                        datasets: [{
                            data: [
                                <?php echo (int)$reportSummary['monthly']; ?>,
                                <?php echo (int)$reportSummary['qrmp']; ?>,
                                <?php echo (int)$reportSummary['other']; ?>
                            ],
                            backgroundColor: ['#0b3c74', '#ff8c00', '#10b981'],
                            borderWidth: 1
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { position: 'bottom' } }
                    }
                });
            }
        } catch (err) {
            console.error('Doughnut chart error:', err);
        }
    </script>
</body>
</html>
