for ($i=1; $i -le 10; $i++) {
  $body = @{
    team_name = "Team ${i}"
    ip = "team${i}-proxy"
    team_id = $i
    proxy_port = (9100 + ($i - 1))
    ide_port = (8100 + ($i - 1))
  } | ConvertTo-Json
  try {
    $r = Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/register' -ContentType 'application/json' -Body $body -TimeoutSec 5
    Write-Host "Registered Team ${i}"
  } catch {
    Write-Host "Error registering Team ${i}"
  }
}
