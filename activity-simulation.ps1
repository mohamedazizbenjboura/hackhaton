Write-Host "--- Starting Battle Activity Simulation (Run 2) ---"

# 1. Start Battle if not started
try {
    $current = Invoke-RestMethod -Method Get -Uri 'http://localhost:9000/current'
    if ($current.battle_started -eq $false) {
        Write-Host "Starting Battle..."
        Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/battle/start' > $null
    }
} catch {
    Write-Host "Orchestrator not ready."
    exit
}

# 2. Simulate Attacks (Team 4 attacking Team 5)
Write-Host "Simulating attacks from Team 4 to Team 5..."
for ($i=1; $i -le 5; $i++) {
    $event = @{
        type = "exploit_success"
        source_team_ip = "team4-proxy"
        target_team_ip = "team5-proxy"
        target_service = "web"
        vuln = "xss"
        hp_delta = -12
    }
    Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/events' -ContentType 'application/json' -Body ($event | ConvertTo-Json) > $null
    Write-Host "Attack $i sent."
    Start-Sleep -Milliseconds 500
}

# 3. Simulate Blocks (Team 6 defending)
Write-Host "Simulating blocks for Team 6..."
for ($i=1; $i -le 4; $i++) {
    $event = @{
        type = "block"
        source_team_ip = "team6-proxy"
    }
    Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/events' -ContentType 'application/json' -Body ($event | ConvertTo-Json) > $null
    Write-Host "Block $i sent."
    Start-Sleep -Milliseconds 500
}

# 4. Simulate Heals (Team 5 healing itself)
Write-Host "Simulating heals for Team 5..."
for ($i=1; $i -le 3; $i++) {
    $event = @{
        type = "heal"
        source_team_ip = "team5-proxy"
        target_team_ip = "team5-proxy"
        target_service = "web"
        hp_delta = 8
    }
    Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/events' -ContentType 'application/json' -Body ($event | ConvertTo-Json) > $null
    Write-Host "Heal $i sent."
    Start-Sleep -Milliseconds 500
}

Write-Host "--- Simulation Activity Completed ---"
Write-Host "Check http://localhost:4000 and http://localhost:5000 now!"
