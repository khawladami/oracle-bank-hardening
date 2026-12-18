$root = Split-Path $PSScriptRoot
Set-Location $root
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$o = foreach ($f in Get-ChildItem sql\tests\*.sql) {
  "## " + $f.Name
  & .\setup\run_sql.ps1 ("sql\tests\" + $f.Name)
}
$o | Set-Content docs\evidence\verification_tests.txt -Encoding UTF8
$o
