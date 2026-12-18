# Builds sql/tests/SEC-xx_verify.sql from the frozen audit queries (audit/sql).
$root = Split-Path $PSScriptRoot
Set-Location $root
$map = [ordered]@{
  'SEC-01' = @('SEC-01','SEC-02'); 'SEC-03' = @('SEC-03'); 'SEC-04' = @('SEC-04')
  'SEC-06' = @('SEC-06'); 'SEC-07' = @('SEC-07'); 'SEC-09' = @('SEC-09')
  'SEC-10' = @('SEC-10','SEC-11','SEC-12'); 'SEC-15' = @('SEC-14','SEC-15'); 'SEC-18' = @('SEC-18')
}
foreach ($k in $map.Keys) {
  $t = "-- Verification test for $k : every query must return no row`r`nALTER SESSION SET CONTAINER = FREEPDB1;`r`n"
  foreach ($id in $map[$k]) {
    $t += "PROMPT ==== $id ====`r`n" + (Get-Content "audit\sql\$id.sql" -Raw).Trim() + "`r`n"
  }
  Set-Content -Path "sql\tests\${k}_verify.sql" -Value $t -Encoding ascii
  "written sql\tests\${k}_verify.sql"
}
