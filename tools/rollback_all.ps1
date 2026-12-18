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
$log = "docs\evidence\rollback_application.txt"
Set-Content -Path $log -Encoding UTF8 -Value ("Rollback applied " + (Get-Date -Format 's') + " commit " + (git rev-parse --short HEAD))
$order = 'SEC-18_restore_lab_sys_audit','SEC-07_restore_lab_admin_option','SEC-01_unlock_lab_accounts','SEC-15_disable_lab_audit','SEC-10_restore_previous_profile','SEC-06_restore_lab_privileges','SEC-09_restore_lab_public_select','SEC-04_restore_lab_dba','SEC-03_restore_lab_default_account'
foreach ($n in $order) { Invoke-Step "sql\rollback\$n.sql" $log }
Write-Host 'Restarting the container...'
docker restart -t 120 oracle-bank | Out-Null
Wait-Db
Write-Host "Done. Evidence: $log"
