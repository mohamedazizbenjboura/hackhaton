Write-Host "--- Team 1 Training Simulation ---"

$TEAM_IP = "team1-proxy"
$ORCH_URL = "http://localhost:9000"

# 1. Check Initial HP
Write-Host "Checking initial HP for Team 1..."
$hp1 = Invoke-RestMethod -Method Get -Uri "$ORCH_URL/hp"
$web_hp_start = $hp1.$TEAM_IP.web.current
Write-Host "Team 1 Web HP: $web_hp_start"

# 2. Enable Defense Training Mode
Write-Host "Enabling Defense Training Mode for Team 1..."
$toggle = Invoke-RestMethod -Method Post -Uri "$ORCH_URL/api/training/toggle" -ContentType "application/json" -Body (@{team_ip=$TEAM_IP; mode="defense"} | ConvertTo-Json)
Write-Host "Response: $($toggle.session.mode)"

# 3. Wait for practice attacks (Team 0 attacks every 5 seconds)
Write-Host "Waiting 12 seconds for Team 0 to attack..."
Start-Sleep -Seconds 12

# 4. Check HP again (Should be lower if vulnerabilities are active)
$hp2 = Invoke-RestMethod -Method Get -Uri "$ORCH_URL/hp"
$web_hp_mid = $hp2.$TEAM_IP.web.current
Write-Host "Team 1 Web HP after attacks: $web_hp_mid"

if ($web_hp_mid -lt $web_hp_start) {
    Write-Host "SUCCESS: Team 0 is successfully attacking Team 1 for practice!"
} else {
    Write-Host "HP did not decrease. (This is good if you have solid defense, but for simulation we expect it to drop!)"
}

# 5. Switch to Attack Training Mode
Write-Host "Switching to Attack Training Mode..."
Invoke-RestMethod -Method Post -Uri "$ORCH_URL/api/training/toggle" -ContentType "application/json" -Body (@{team_ip=$TEAM_IP; mode="attack"} | ConvertTo-Json) > $null
Start-Sleep -Seconds 2

# 6. Disable Training Mode
Write-Host "Disabling Training Mode..."
Invoke-RestMethod -Method Post -Uri "$ORCH_URL/api/training/toggle" -ContentType "application/json" -Body (@{team_ip=$TEAM_IP; mode="off"} | ConvertTo-Json) > $null

Write-Host "--- Simulation Finished ---"
