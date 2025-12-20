<#
.SYNOPSIS
    BEACON App Automated Test Suite - PowerShell Version
.DESCRIPTION
    Runs unit tests, widget tests, and integration test scenarios with screen recording
.PARAMETER UnitOnly
    Run only unit and widget tests (skip integration scenarios)
#>

param(
    [switch]$UnitOnly
)

# Color functions
function Write-Cyan { param($Message) Write-Host $Message -ForegroundColor Cyan }
function Write-Success { param($Message) Write-Host $Message -ForegroundColor Green }
function Write-Warning { param($Message) Write-Host $Message -ForegroundColor Yellow }
function Write-Error { param($Message) Write-Host $Message -ForegroundColor Red }
function Write-Info { param($Message) Write-Host $Message -ForegroundColor White }

function Invoke-Command-Logged {
    param(
        [string]$Command,
        [string]$LogFile = $null
    )
    
    try {
        $output = Invoke-Expression $Command 2>&1 | Out-String
        
        if ($LogFile) {
            Add-Content -Path $LogFile -Value "`n=== Command: $Command ===`n$output" -Encoding UTF8
        }
        
        return @{
            Output = $output
            ExitCode = $LASTEXITCODE
        }
    }
    catch {
        return @{
            Output = "Error: $($_.Exception.Message)"
            ExitCode = 1
        }
    }
}

function Classify-TestType {
    param(
        [string]$PathOrName
    )
    
    $pathLower = $PathOrName.ToLower()
    
    # Check if it's a services test (unit test)
    if ($pathLower -match 'services[/\\]' -or $pathLower -match 'test[/\\]services') {
        return 'unit'
    }
    
    # Check if it's a database test (unit test)
    if ($pathLower -match 'database[/\\]' -or $pathLower -match 'test[/\\]database') {
        return 'unit'
    }
    
    # Check if it's a views or widgets test (widget test)
    if ($pathLower -match 'views[/\\]' -or $pathLower -match 'test[/\\]views' -or
        $pathLower -match 'widgets[/\\]' -or $pathLower -match 'test[/\\]widgets') {
        return 'widget'
    }
    
    # Default to unit if can't determine
    return 'unit'
}

function Parse-FlutterTestMachineOutput {
    param(
        [string]$Output
    )
    
    $unitTests = @()
    $widgetTests = @()
    $testMap = @{}
    
    if (-not $Output) {
        return @{ unitTests = $unitTests; widgetTests = $widgetTests }
    }
    
    $lines = $Output -split "`n"
    
    foreach ($line in $lines) {
        $line = $line.Trim()
        if (-not $line) { continue }
        
        try {
            $event = $line | ConvertFrom-Json -ErrorAction SilentlyContinue
            if (-not $event) { continue }
            
            $eventType = $event.type
            
            if ($eventType -eq 'testStart') {
                $testInfo = $event.test
                $testId = $testInfo.id
                $testName = $testInfo.name
                # Get the file path - check root_url first, then url, then name
                $testUrl = if ($testInfo.root_url) { $testInfo.root_url } elseif ($testInfo.url) { $testInfo.url } else { $testName }
                
                if ($null -ne $testId) {
                    # Classify based on URL/path or test name
                    $classifiedType = Classify-TestType -PathOrName $testUrl
                    $testMap[$testId] = @{
                        name = $testName
                        type = $classifiedType
                        status = "running"
                        duration = 0
                        error = $null
                    }
                }
            }
            elseif ($eventType -eq 'testDone') {
                $testId = $event.testID
                $result = $event.result
                $hidden = $event.hidden
                
                if ($testMap.ContainsKey($testId) -and -not $hidden) {
                    switch ($result) {
                        'success' { $testMap[$testId].status = 'pass' }
                        'failure' { $testMap[$testId].status = 'fail' }
                        'error' { $testMap[$testId].status = 'fail' }
                        'skip' { $testMap[$testId].status = 'skip' }
                        default { $testMap[$testId].status = $result }
                    }
                }
            }
            elseif ($eventType -eq 'error') {
                $testId = $event.testID
                $errorMsg = $event.error
                
                if ($testMap.ContainsKey($testId)) {
                    $testMap[$testId].error = if ($errorMsg.Length -gt 500) { $errorMsg.Substring(0, 500) } else { $errorMsg }
                    # Mark test as failed if an error occurred (even after testDone with success)
                    $testMap[$testId].status = 'fail'
                }
            }
        }
        catch {
            continue
        }
    }
    
    # Convert map to lists, filtering out setup/teardown tests
    foreach ($testId in $testMap.Keys) {
        $testInfo = $testMap[$testId]
        # Skip loading/setup tests
        if ($testInfo.name -like "loading *" -or $testInfo.status -eq 'running') {
            continue
        }
        
        if ($testInfo.type -eq 'unit') {
            $unitTests += $testInfo
        } else {
            $widgetTests += $testInfo
        }
    }
    
    return @{ unitTests = $unitTests; widgetTests = $widgetTests }
}

# Main execution
Write-Cyan ("=" * 50)
Write-Cyan "   BEACON APP AUTOMATED TEST SUITE"
Write-Cyan ("=" * 50)

if ($UnitOnly) {
    Write-Warning "   Mode: Unit & Widget Tests Only"
} else {
    Write-Info "   Mode: Full Test Suite"
}

Write-Host ""

# Setup paths
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir
$ResultsDir = Join-Path $ProjectRoot "test_results"
$LogDir = Join-Path $ResultsDir "logs"
$VideoDir = Join-Path $ResultsDir "recordings"
$ReportsDir = Join-Path $ResultsDir "reports"

# Create directories
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
New-Item -ItemType Directory -Force -Path $VideoDir | Out-Null
New-Item -ItemType Directory -Force -Path $ReportsDir | Out-Null

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = Join-Path $LogDir "test_log_$Timestamp.txt"
$TestResultsJson = Join-Path $ResultsDir "test_results_$Timestamp.json"

# Change to project directory
Set-Location $ProjectRoot

"[INFO] Starting Auto Test at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" | Out-File -FilePath $LogFile -Encoding UTF8
Write-Info "[INFO] Starting Auto Test at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host ""

# ================================
# Step 1: Check Flutter Installation
# ================================
Write-Warning "[STEP 1] Checking Flutter installation..."
$result = Invoke-Command-Logged -Command "flutter --version" -LogFile $LogFile

if ($result.ExitCode -eq 0) {
    Write-Success "[SUCCESS] Flutter is installed"
    Write-Host ""
} else {
    Write-Error "[ERROR] Flutter is not installed or not in PATH"
    exit 1
}

# ================================
# Step 2: Get Flutter Dependencies
# ================================
Write-Warning "[STEP 2] Getting Flutter dependencies..."
$result = Invoke-Command-Logged -Command "flutter pub get" -LogFile $LogFile

if ($result.ExitCode -eq 0) {
    Write-Success "[SUCCESS] Dependencies installed"
    Write-Host ""
} else {
    Write-Error "[ERROR] Failed to get dependencies"
    exit 1
}

# ================================
# Step 3: Generate Mock Files
# ================================
Write-Warning "[STEP 3] Generating mock files..."
$result = Invoke-Command-Logged -Command "flutter pub run build_runner build --delete-conflicting-outputs" -LogFile $LogFile

if ($result.ExitCode -eq 0) {
    Write-Success "[SUCCESS] Mock files generated"
    Write-Host ""
} else {
    Write-Warning "[WARNING] Mock generation failed, continuing..."
    Write-Host ""
}

# ================================
# Step 4: Check Connected Devices
# ================================
Write-Warning "[STEP 4] Checking for connected devices..."
$result = Invoke-Command-Logged -Command "adb devices" -LogFile $LogFile

# Check for actual device entries (not just the header "List of devices attached")
# Device lines look like: "emulator-5554	device" or "XXXXXX	device"
$deviceConnected = $false
$lines = $result.Output -split "`n"
foreach ($line in $lines) {
    $line = $line.Trim()
    # Skip empty lines and the header line
    if ($line -and $line -notmatch "^List of devices" -and $line -match "^\S+\s+(device|emulator)$") {
        $deviceConnected = $true
        break
    }
}

if ($deviceConnected -and $result.ExitCode -eq 0) {
    Write-Success "[SUCCESS] Device connected"
    Write-Host ""
} else {
    Write-Info "[INFO] No device connected. Attempting to start emulator..."
    Write-Warning "[INFO] Starting Pixel 6 API 34 emulator..."
    
    # Start emulator in background
    Start-Process -FilePath "emulator" -ArgumentList "-avd", "Pixel_6_API_34" -WindowStyle Hidden
    
    Write-Warning "[INFO] Waiting for emulator to boot (60 seconds)..."
    Start-Sleep -Seconds 60
    
    # Wait for device to be ready
    $maxAttempts = 10
    $deviceReady = $false
    
    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        Write-Warning "[INFO] Checking device status (attempt $attempt/$maxAttempts)..."
        $bootResult = Invoke-Command-Logged -Command "adb shell getprop sys.boot_completed"
        
        if ($bootResult.Output -match "1") {
            $deviceReady = $true
            Write-Success "[SUCCESS] Emulator is ready"
            break
        } else {
            Write-Warning "[INFO] Waiting for emulator..."
            Start-Sleep -Seconds 10
        }
    }
    
    if (-not $deviceReady) {
        Write-Error "[ERROR] Emulator failed to start properly"
        exit 1
    }
}

Write-Host ""

# Variables to store parsed test results
$unitTestsParsed = @()
$widgetTestsParsed = @()

# ================================
# Step 5: Run All Unit and Widget Tests
# ================================
Write-Warning "[STEP 5] Running all unit and widget tests..."
$testStart = Get-Date

$testResult = Invoke-Command-Logged -Command "flutter test --machine" -LogFile $LogFile
$testDuration = ((Get-Date) - $testStart).TotalSeconds

# Parse test results with automatic classification
$parsedResults = Parse-FlutterTestMachineOutput -Output $testResult.Output
$unitTestsParsed = $parsedResults.unitTests
$widgetTestsParsed = $parsedResults.widgetTests

if ($testResult.ExitCode -eq 0 -or $testResult.ExitCode -eq 1) {
    Write-Success "[SUCCESS] Tests completed in $([math]::Round($testDuration, 2)) seconds"
    Write-Info "[INFO] Found $($unitTestsParsed.Count) unit tests (services)"
    Write-Info "[INFO] Found $($widgetTestsParsed.Count) widget tests (views/widgets)"
    Write-Host ""
} else {
    Write-Error "[ERROR] Tests failed"
    Write-Host ""
}

# ================================
# Step 6: (Skipped - tests already classified above)
# ================================
Write-Warning "[STEP 6] Test classification complete (services=UT, views/widgets=WT)"
Write-Host ""

# ================================
# Step 7-11: Run Integration Test Scenarios with Recordings
# ================================
$scenarioResults = @()
$scenarioVideos = @()

if (-not $UnitOnly) {
    Write-Warning "[STEP 7] Running integration test scenarios with recordings..."
    
    $scenarios = @(
        @{ name = "Scenario 1: App Launch"; file = "scenario_1_app_launch.dart"; description = "App Launch and Initialization" }
        @{ name = "Scenario 2: Navigation"; file = "scenario_2_navigation.dart"; description = "Navigation Flow Testing" }
        @{ name = "Scenario 3: Resources"; file = "scenario_3_resources.dart"; description = "Resources Management" }
        @{ name = "Scenario 4: Performance"; file = "scenario_4_performance.dart"; description = "Performance and Stability" }
        @{ name = "Scenario 5: Create Join Room"; file = "scenario_5_create_join_room.dart"; description = "Create and Join Room Flow" }
        @{ name = "Scenario 6: Resource Request"; file = "scenario_6_resource_request_flow.dart"; description = "Resource Request Flow" }
        @{ name = "Scenario 7: Offer Resource"; file = "scenario_7_offer_resource_flow.dart"; description = "Offer Resource Flow" }
        @{ name = "Scenario 8: Profile Management"; file = "scenario_8_profile_management.dart"; description = "Profile Management Flow" }
        @{ name = "Scenario 9: Emergency Alerts"; file = "scenario_9_emergency_alert_notifications.dart"; description = "Emergency Alert and Notifications Flow" }
    )
    
    for ($idx = 0; $idx -lt $scenarios.Count; $idx++) {
        $scenario = $scenarios[$idx]
        Write-Host ""
        Write-Cyan "[INFO] Running $($scenario.name)..."
        
        $scenarioTimestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $scenarioDeviceVideo = "/sdcard/scenario_$($idx + 1)_$scenarioTimestamp.mp4"
        $safeName = $scenario.name -replace '[^a-zA-Z0-9]', '_'
        $scenarioLocalVideo = Join-Path $VideoDir "scenario_$($idx + 1)_${safeName}_$scenarioTimestamp.mp4"
        
        # Kill any existing screenrecord processes
        Invoke-Command-Logged -Command "adb shell pkill -9 screenrecord" | Out-Null
        Start-Sleep -Seconds 2
        
        # Start recording for this scenario in background
        Write-Warning "[INFO] Starting recording for $($scenario.name)..."
        
        $recordingProcess = Start-Process -FilePath "adb" -ArgumentList "shell", "screenrecord", "--time-limit", "180", $scenarioDeviceVideo -PassThru -WindowStyle Hidden
        
        Start-Sleep -Seconds 3
        
        # Run the scenario test
        $scenarioStart = Get-Date
        $scenarioResult = Invoke-Command-Logged -Command "flutter test `"integration_test\$($scenario.file)`" --machine" -LogFile $LogFile
        $scenarioDuration = ((Get-Date) - $scenarioStart).TotalSeconds
        
        if ($scenarioResult.ExitCode -eq 0) {
            Write-Success "[SUCCESS] $($scenario.name) completed in $([math]::Round($scenarioDuration, 2)) seconds"
            $scenarioResults += @{
                name = $scenario.name
                description = $scenario.description
                status = "pass"
                duration = $scenarioDuration
            }
        } else {
            Write-Error "[ERROR] $($scenario.name) failed"
            $scenarioResults += @{
                name = $scenario.name
                description = $scenario.description
                status = "fail"
                duration = 0
            }
        }
        
        # Stop recording for this scenario
        Write-Warning "[INFO] Stopping recording for $($scenario.name)..."
        
        # Send interrupt signal to screenrecord process
        Invoke-Command-Logged -Command "adb shell pkill -INT screenrecord" | Out-Null
        Start-Sleep -Seconds 2
        
        # Terminate the recording process
        if ($recordingProcess -and -not $recordingProcess.HasExited) {
            $recordingProcess.Kill()
        }
        
        # Wait for video file to finalize
        Write-Warning "[INFO] Waiting for video file to finalize..."
        Start-Sleep -Seconds 8
        
        # Verify recording process stopped
        $psResult = Invoke-Command-Logged -Command "adb shell ps"
        if ($psResult.Output -match "screenrecord") {
            Write-Warning "[WARNING] screenrecord still running, forcing stop..."
            Invoke-Command-Logged -Command "adb shell pkill -9 screenrecord" | Out-Null
            Start-Sleep -Seconds 3
        }
        
        # Pull recording from device
        Write-Warning "[INFO] Pulling recording for $($scenario.name)..."
        
        # Check if file exists
        $checkResult = Invoke-Command-Logged -Command "adb shell `"[ -f $scenarioDeviceVideo ] && echo exists`""
        
        if ($checkResult.Output -match "exists") {
            $pullResult = Invoke-Command-Logged -Command "adb pull $scenarioDeviceVideo `"$scenarioLocalVideo`"" -LogFile $LogFile
            if ($pullResult.ExitCode -eq 0) {
                Write-Success "[SUCCESS] Recording saved to: $scenarioLocalVideo"
                $scenarioVideos += $scenarioLocalVideo
            }
            
            # Cleanup device
            Invoke-Command-Logged -Command "adb shell rm $scenarioDeviceVideo" | Out-Null
        } else {
            Write-Warning "[WARNING] Recording file not found on device"
        }
        
        Start-Sleep -Seconds 2
    }
} else {
    Write-Warning "[STEP 7] Skipping integration tests (--UnitOnly mode)"
}

Write-Host ""
Write-Host ""

# ================================
# Step 8: Parse Test Results
# ================================
Write-Warning "[STEP 8] Parsing test results..."

# Calculate summary
$totalTests = 0
$passed = 0
$failed = 0
$skipped = 0

foreach ($test in $unitTestsParsed) {
    $totalTests++
    switch ($test.status) {
        'pass' { $passed++ }
        'fail' { $failed++ }
        'skip' { $skipped++ }
    }
}

foreach ($test in $widgetTestsParsed) {
    $totalTests++
    switch ($test.status) {
        'pass' { $passed++ }
        'fail' { $failed++ }
        'skip' { $skipped++ }
    }
}

foreach ($scenario in $scenarioResults) {
    $totalTests++
    if ($scenario.status -eq 'pass') {
        $passed++
    } else {
        $failed++
    }
}

$testResults = @{
    timestamp = $Timestamp
    unitTests = $unitTestsParsed
    widgetTests = $widgetTestsParsed
    integrationScenarios = $scenarioResults
    summary = @{
        totalTests = $totalTests
        passed = $passed
        failed = $failed
        skipped = $skipped
    }
    videos = $scenarioVideos
}

# Save results to JSON
$testResults | ConvertTo-Json -Depth 10 | Out-File -FilePath $TestResultsJson -Encoding UTF8

Write-Success "[SUCCESS] Test results parsed"
Write-Info "[INFO] Unit Tests: $($unitTestsParsed.Count), Widget Tests: $($widgetTestsParsed.Count), Scenarios: $($scenarioResults.Count)"
Write-Host ""

# ================================
# Step 9: Generate HTML Report
# ================================
Write-Warning "[STEP 9] Generating HTML report..."

$htmlReportPath = Join-Path $ReportsDir "test_report_$Timestamp.html"

# Call the PowerShell HTML report generator
$generateHtmlScript = Join-Path $ScriptDir "generate_html_report.ps1"
if (Test-Path $generateHtmlScript) {
    try {
        & $generateHtmlScript -LogFile $LogFile -OutputFile $htmlReportPath -TestResultsJson $TestResultsJson
        Write-Success "[SUCCESS] HTML report generated: $htmlReportPath"
    }
    catch {
        Write-Warning "[WARNING] Failed to generate HTML report: $($_.Exception.Message)"
    }
} else {
    Write-Warning "[WARNING] HTML report generator not found at: $generateHtmlScript"
}

Write-Host ""

# ================================
# Final Summary
# ================================
Write-Cyan ("=" * 50)
Write-Cyan "          TEST SUMMARY"
Write-Cyan ("=" * 50)

# Breakdown by test type
Write-Info "Unit Tests: $($unitTestsParsed.Count)"
Write-Info "Widget Tests: $($widgetTestsParsed.Count)"
Write-Info "Integration Scenarios: $($scenarioResults.Count)"
Write-Cyan ("-" * 30)
Write-Info "Total Tests: $totalTests"
Write-Success "Passed: $passed"

if ($failed -gt 0) {
    Write-Error "Failed: $failed"
} else {
    Write-Success "Failed: $failed"
}

Write-Warning "Skipped: $skipped"
Write-Host ""
Write-Info "Log File: $LogFile"
Write-Info "HTML Report: $htmlReportPath"
Write-Host ""

if ($scenarioVideos.Count -gt 0) {
    Write-Cyan "Integration Scenario Videos:"
    foreach ($video in $scenarioVideos) {
        Write-Info "  - $video"
    }
}

Write-Cyan ("=" * 50)
Write-Host ""
Write-Cyan "[INFO] Auto Test Completed at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

# Open HTML report in browser
if (Test-Path $htmlReportPath) {
    Write-Warning "[INFO] Opening HTML report in browser..."
    Start-Process $htmlReportPath
}

# Exit with appropriate code
if ($failed -gt 0) {
    exit 1
} else {
    exit 0
}
