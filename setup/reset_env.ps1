# setup/reset_env.ps1 - remise a zero complete de l'environnement
# Usage : powershell -ExecutionPolicy Bypass -File setup\reset_env.ps1
. "$PSScriptRoot\lib.ps1"
$chrono = [System.Diagnostics.Stopwatch]::StartNew()

Write-Host "0/6 Controle du fichier .env (avant toute suppression)"
foreach ($k in @("ORACLE_PWD","DB_USER","DB_PASSWORD","DB_DSN","BANK_APP_PWD","BANK_MANAGER_PWD","TEST_DBA_PWD","OLD_EMPLOYEE_PWD")) {
    if (-not $Cfg[$k]) { throw "Variable manquante ou vide dans .env : $k" }
}
foreach ($k in $Cfg.Keys) {
    if ($Cfg[$k] -match "[&'`"\s]") { throw "Caractere non pris en charge dans la variable $k" }
}

Write-Host "1/6 Suppression de l'environnement (volume compris)"
docker compose down -v
Write-Host "2/6 Demarrage du conteneur"
docker compose up -d
Write-Host "3/6 Attente de la base (quelques minutes)"
$debut = Get-Date
do {
    Start-Sleep -Seconds 10
    $pret = docker logs oracle-bank 2>&1 | Select-String "DATABASE IS READY TO USE"
    if (((Get-Date) - $debut).TotalMinutes -gt 15) { throw "Base non prete apres 15 minutes" }
} until ($pret)

Write-Host "4/6 Execution des scripts SQL"
Get-ChildItem setup -Filter "0*.sql" | Sort-Object Name | ForEach-Object {
    Write-Host "  -> $($_.Name)"
    Invoke-SqlFile $_.FullName
}

Write-Host "5/6 Premiere connexion des comptes legitimes"
function Test-Connexion($utilisateur, $mdp) {
    $saisie = "CONNECT $utilisateur/`"$mdp`"@localhost:1521/FREEPDB1`nSELECT USER FROM dual;`nEXIT`n"
    $r = $saisie | docker exec -i oracle-bank sqlplus -s /nolog 2>&1
    if (-not ("$r" -match $utilisateur)) { throw "Connexion impossible pour $utilisateur" }
    Write-Host "  $utilisateur : connexion OK"
}
Test-Connexion $Cfg["DB_USER"] $Cfg["DB_PASSWORD"]
Test-Connexion "BANK_APP" $Cfg["BANK_APP_PWD"]
Test-Connexion "BANK_MANAGER" $Cfg["BANK_MANAGER_PWD"]

Write-Host "6/6 Verification de la base cible"
Invoke-SqlFile (Join-Path $Racine "setup\99_verify_env.sql")
$chrono.Stop()
Write-Host ("Environnement reconstruit en {0:N0} secondes" -f $chrono.Elapsed.TotalSeconds)
