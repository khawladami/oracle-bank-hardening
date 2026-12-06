# setup/lib.ps1 - fonctions communes (aucun mot de passe dans ce fichier)
$OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$Racine = Split-Path -Parent $PSScriptRoot
Set-Location $Racine
$Cfg = @{}
Get-Content ".env" | Where-Object { $_ -match "^\w+=" } | ForEach-Object {
    $k, $v = $_ -split "=", 2
    $Cfg[$k.Trim()] = $v.Trim()
}
$Secrets = @($Cfg.GetEnumerator() | Where-Object { $_.Key -match "PWD|PASSWORD" } |
    ForEach-Object { $_.Value } | Where-Object { $_ })

function Masquer($lignes) {
    $lignes = @($lignes | ForEach-Object { "$_" })
    foreach ($s in $Secrets) { $lignes = $lignes -replace [regex]::Escape($s), "***" }
    return $lignes
}

function Invoke-SqlFile($chemin) {
    $entete = "SET VERIFY OFF`nSET ECHO OFF`nSET FEEDBACK OFF`n"
    $entete += "WHENEVER SQLERROR EXIT SQL.SQLCODE`n"
    foreach ($k in $Cfg.Keys) { $entete += "DEFINE $($k.ToLower()) = '$($Cfg[$k])'`n" }
    $corps = (Get-Content $chemin -Raw) -replace "`r`n", "`n"
    $sortie = ($entete + $corps + "`nEXIT`n") | docker exec -i oracle-bank sqlplus -s "/ as sysdba" 2>&1
    $code = $LASTEXITCODE
    Masquer $sortie | ForEach-Object { "    $_" }
    if ($code -ne 0) { throw "ECHEC de $chemin (code $code)" }
}
