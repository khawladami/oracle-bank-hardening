# audit/run_baseline.ps1 - execute les requetes de la baseline avec SEC_AUDITOR (SQLcl)
$Racine = Split-Path -Parent $PSScriptRoot
Set-Location $Racine
$e = @{}
Get-Content .env | Where-Object { $_ -match "^\w+=" } | ForEach-Object {
    $k, $v = $_ -split "=", 2
    $e[$k.Trim()] = $v.Trim()
}
$saisie = "CONNECT $($e['DB_USER'])/`"$($e['DB_PASSWORD'])`"@$($e['DB_DSN'])`n"
$saisie += "@audit/baseline_queries.sql`nEXIT`n"
$sortie = @($saisie | sql -S /nolog 2>&1 | ForEach-Object { "$_" })
$sortie += "##### SEC-16 (systeme) : etat de l ecouteur (lsnrctl status)"
$sortie += @(docker exec oracle-bank lsnrctl status 2>&1 | ForEach-Object { "$_" })
$sortie += "##### SEC-17 (systeme) : ports publies par Docker"
$sortie += @(docker port oracle-bank 2>&1 | ForEach-Object { "$_" })
$sortie = $sortie -replace [regex]::Escape($e['DB_PASSWORD']), "***"
$sortie | Out-File "docs\evidence\baseline_requetes.txt" -Encoding utf8
$sortie
