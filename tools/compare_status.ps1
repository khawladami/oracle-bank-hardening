param([string]$Left, [string]$Right)
$l = (Get-Content "$Left\controls.json" -Raw | ConvertFrom-Json).controls
$r = (Get-Content "$Right\controls.json" -Raw | ConvertFrom-Json).controls
$diff = 0
foreach ($x in $l) {
  $y = $r | Where-Object { $_.id -eq $x.id }
  if ($y.status -ne $x.status) { "{0}: {1} -> {2}" -f $x.id, $x.status, $y.status; $diff++ }
}
"Differences: $diff"
