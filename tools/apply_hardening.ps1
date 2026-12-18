$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
Set-Location $root
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
function Invoke-Step($file, $log) {
  Write-Host ">>> $file"
  $out = & .\setup\run_sql.ps1 $file 2>&1 | Out-String
  Add-Content -Path $log -Encoding UTF8 -Value ("=== " + $file + " ===`r`n" + $out)
  Write-Host $out
  if ($out -match 'ORA-|SP2-') { throw "STOP: error in $file (see above)" }
}
function Wait-Db {
  Write-Host 'Waiting for the database...'
  for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Seconds 10
    try { $o = & .\setup\run_sql.ps1 setup\ping.sql 2>&1 | Out-String; if ($o -match 'READY') { Write-Host 'Database ready.'; return } } catch { }
  }
  throw 'Database did not come back in 400 s'
}
$log = "docs\evidence\hardening_application.txt"
Set-Content -Path $log -Encoding UTF8 -Value ("Hardening applied " + (Get-Date -Format 's') + " commit " + (git rev-parse --short HEAD))
$order = 'SEC-03_secure_default_account','SEC-04_revoke_dba','SEC-09_revoke_public_select','SEC-06_revoke_any_privileges','SEC-10_create_secure_profile','SEC-15_enable_admin_audit','SEC-01_lock_unused_accounts','SEC-07_remove_admin_option','SEC-18_enable_sys_audit'
foreach ($n in $order) { Invoke-Step "sql\hardening\$n.sql" $log }
Invoke-Step 'sql\hardening\SEC-18_encrypt_users_tablespace.sql' $log
Write-Host 'Restarting the container (audit_sys_operations needs a restart)...'
docker restart -t 120 oracle-bank | Out-Null
Wait-Db
Write-Host "Done. Evidence: $log"
