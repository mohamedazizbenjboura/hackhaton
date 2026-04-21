Write-Host "--- Simulation Test Started ---"

Write-Host "1. Starting Battle..."
try {
    $start = Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/battle/start' -TimeoutSec 10
    $start | ConvertTo-Json
} catch {
    Write-Host "Error starting battle: $_"
}

Start-Sleep -Seconds 2

Write-Host "2. Checking Current State..."
try {
    $current = Invoke-RestMethod -Method Get -Uri 'http://localhost:9000/current'
    $current | ConvertTo-Json
    if ($current.battle_started -eq $true) {
        Write-Host "SUCCESS: Battle started."
    } else {
        Write-Host "FAILURE: Battle did not start."
    }
} catch {
    Write-Host "Error checking state: $_"
}

Start-Sleep -Seconds 2

Write-Host "3. Stopping Battle..."
try {
    $stop = Invoke-RestMethod -Method Post -Uri 'http://localhost:9000/battle/stop' -TimeoutSec 10
    $stop | ConvertTo-Json
} catch {
    Write-Host "Error stopping battle: $_"
}

Start-Sleep -Seconds 2

Write-Host "4. Final State Check..."
try {
    $final = Invoke-RestMethod -Method Get -Uri 'http://localhost:9000/current'
    $final | ConvertTo-Json
    if ($final.battle_started -eq $false) {
        Write-Host "SUCCESS: Battle stopped."
    } else {
        Write-Host "FAILURE: Battle is still running."
    }
} catch {
    Write-Host "Error checking final state: $_"
}

Write-Host "--- Simulation Test Finished ---"
