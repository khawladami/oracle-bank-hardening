$root = Split-Path $PSScriptRoot
Set-Location $root
$fuite = Get-Content .env | ForEach-Object {
  if ($_ -match '^[A-Za-z_]*(PWD|PASSWORD)[A-Za-z_]*=(.+)$') { git grep --cached -l -F -e $Matches[2].Trim() }
}
if ($fuite) { "STOP : un secret apparait dans : " + ($fuite -join ", ") } else { "OK : aucun secret dans les fichiers a commiter" }
$env = git ls-files .env
if ($env) { "STOP : .env est suivi par git" } else { "OK : .env n'est pas suivi par git" }
