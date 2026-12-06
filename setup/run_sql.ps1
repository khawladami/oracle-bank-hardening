# setup/run_sql.ps1 - execute UN fichier SQL en SYSDBA dans le conteneur
# Usage : powershell -ExecutionPolicy Bypass -File setup\run_sql.ps1 setup\02_create_bank_schema.sql
param([Parameter(Mandatory=$true)][string]$Fichier)
. "$PSScriptRoot\lib.ps1"
Invoke-SqlFile (Resolve-Path $Fichier).Path
