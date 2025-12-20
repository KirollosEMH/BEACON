<#
.SYNOPSIS
    Generate HTML test report from test results
.DESCRIPTION
    Creates a beautiful HTML test report from Flutter test results JSON
.PARAMETER LogFile
    Path to the log file
.PARAMETER OutputFile
    Path for the output HTML file
.PARAMETER TestResultsJson
    Path to the test results JSON file
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$LogFile,
    
    [Parameter(Mandatory=$true)]
    [string]$OutputFile,
    
    [Parameter(Mandatory=$true)]
    [string]$TestResultsJson
)

function Generate-HtmlReport {
    param(
        [string]$LogFile,
        [string]$OutputFile,
        [string]$TestResultsJson
    )
    
    Write-Host "[INFO] Generating HTML report from test results..."
    
    # Load test results JSON
    $testData = Get-Content -Path $TestResultsJson -Raw | ConvertFrom-Json
    
    $timestamp = $testData.timestamp
    if (-not $timestamp) {
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    }
    
    $summary = $testData.summary
    if (-not $summary) {
        $summary = @{
            totalTests = 0
            passed = 0
            failed = 0
            skipped = 0
        }
    }
    
    $total = $summary.totalTests
    $passed = $summary.passed
    $failed = $summary.failed
    $skipped = $summary.skipped
    
    $passRate = if ($total -gt 0) { [math]::Round(($passed / $total * 100), 1) } else { 0 }
    
    # Process unit tests
    $unitWidgetTests = @()
    $unitTestIdCounter = 1
    $widgetTestIdCounter = 1
    
    # Process unit tests from JSON (services folder)
    $unitTestsData = $testData.unitTests
    foreach ($test in $unitTestsData) {
        $testName = $test.name
        if (-not $testName) { $testName = "Unknown Test" }
        if ($testName -like "*loading*") { continue }
        
        $unitWidgetTests += @{
            id = "UT$($unitTestIdCounter.ToString('D3'))"
            category = "Unit"
            description = $testName
            status = if ($test.status) { $test.status } else { "unknown" }
            error = $test.error
        }
        $unitTestIdCounter++
    }
    
    # Process widget tests from JSON (views/widgets folders)
    $widgetTestsData = $testData.widgetTests
    foreach ($test in $widgetTestsData) {
        $testName = $test.name
        if (-not $testName) { $testName = "Unknown Test" }
        if ($testName -like "*loading*") { continue }
        
        $unitWidgetTests += @{
            id = "WT$($widgetTestIdCounter.ToString('D3'))"
            category = "Widget"
            description = $testName
            status = if ($test.status) { $test.status } else { "unknown" }
            error = $test.error
        }
        $widgetTestIdCounter++
    }
    
    # Process integration scenarios
    $integrationTests = @()
    $scenarioCounter = 1
    $integrationScenarios = $testData.integrationScenarios
    foreach ($scenario in $integrationScenarios) {
        $integrationTests += @{
            id = "IT$($scenarioCounter.ToString('D3'))"
            category = "Integration"
            description = $scenario.name
            status = $scenario.status
            duration = if ($scenario.duration) { $scenario.duration } else { 0 }
        }
        $scenarioCounter++
    }
    
    # Calculate section summaries (use @() to ensure array for correct Count)
    $unitWidgetPassed = @($unitWidgetTests | Where-Object { $_.status -eq 'pass' }).Count
    $unitWidgetFailed = @($unitWidgetTests | Where-Object { $_.status -eq 'fail' }).Count
    $unitWidgetSkipped = @($unitWidgetTests | Where-Object { $_.status -eq 'skip' }).Count
    
    $integrationPassed = @($integrationTests | Where-Object { $_.status -eq 'pass' }).Count
    $integrationFailed = @($integrationTests | Where-Object { $_.status -eq 'fail' }).Count
    
    # Build unit/widget test rows HTML
    $unitWidgetRowsHtml = ""
    if ($unitWidgetTests.Count -gt 0) {
        foreach ($test in $unitWidgetTests) {
            $statusClass = "status-$($test.status)"
            $categoryClass = "cat-$($test.category.ToLower())"
            $unitWidgetRowsHtml += @"
                    <tr class="test-row" data-status="$($test.status)">
                        <td><strong>$($test.id)</strong></td>
                        <td><span class="category-badge $categoryClass">$($test.category)</span></td>
                        <td>$($test.description)</td>
                        <td><span class="status-badge $statusClass">$($test.status.ToUpper())</span></td>
                    </tr>
"@
        }
    }
    
    # Build integration test rows HTML
    $integrationRowsHtml = ""
    if ($integrationTests.Count -gt 0) {
        foreach ($test in $integrationTests) {
            $statusClass = "status-$($test.status)"
            $duration = $test.duration
            $durationStr = if ($duration -gt 0) { "$([math]::Round($duration, 2))s" } else { "-" }
            $integrationRowsHtml += @"
                    <tr class="test-row" data-status="$($test.status)">
                        <td><strong>$($test.id)</strong></td>
                        <td>$($test.description)</td>
                        <td class="duration">$durationStr</td>
                        <td><span class="status-badge $statusClass">$($test.status.ToUpper())</span></td>
                    </tr>
"@
        }
    }
    
    $currentYear = (Get-Date).Year
    $generatedTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    # Build unit/widget tests section
    $unitWidgetSection = ""
    if ($unitWidgetTests.Count -gt 0) {
        $unitWidgetSection = @"
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Category</th>
                        <th>Description</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
$unitWidgetRowsHtml
                </tbody>
            </table>
"@
    } else {
        $unitWidgetSection = @"
            <div class="empty-state">
                <p>No unit or widget tests were executed in this run.</p>
            </div>
"@
    }
    
    # Build integration tests section
    $integrationSection = ""
    if ($integrationTests.Count -gt 0) {
        $integrationSection = @"
            <table>
                <thead class="integration-header">
                    <tr>
                        <th>ID</th>
                        <th>Scenario</th>
                        <th>Duration</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
$integrationRowsHtml
                </tbody>
            </table>
"@
    } else {
        $integrationSection = @"
            <div class="empty-state">
                <p>No integration test scenarios were executed in this run.</p>
            </div>
"@
    }
    
    # Generate full HTML
    $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BEACON Test Report - $timestamp</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 40px;
            text-align: center;
        }
        
        .header h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
        }
        
        .timestamp {
            opacity: 0.9;
            font-size: 1.1em;
        }
        
        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            padding: 40px;
            background: #f8f9fa;
        }
        
        .summary-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            text-align: center;
            transition: transform 0.3s;
        }
        
        .summary-card:hover {
            transform: translateY(-5px);
        }
        
        .summary-card h3 {
            font-size: 2.5em;
            margin: 10px 0;
        }
        
        .total-card { border-left: 4px solid #667eea; }
        .passed-card { border-left: 4px solid #4caf50; }
        .failed-card { border-left: 4px solid #f44336; }
        .skipped-card { border-left: 4px solid #ff9800; }
        
        .progress-container {
            padding: 40px;
            background: white;
        }
        
        .progress-bar {
            height: 40px;
            background: #e0e0e0;
            border-radius: 20px;
            overflow: hidden;
            position: relative;
        }
        
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #4caf50 0%, #8bc34a 100%);
            transition: width 1s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }
        
        .section {
            padding: 40px;
            border-top: 1px solid #e0e0e0;
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .section-title {
            font-size: 1.5em;
            color: #333;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .section-badge {
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.7em;
            font-weight: bold;
        }
        
        .badge-unit { background: #e3f2fd; color: #1976d2; }
        .badge-integration { background: #fce4ec; color: #c2185b; }
        
        .section-stats {
            display: flex;
            gap: 15px;
        }
        
        .stat {
            padding: 5px 15px;
            border-radius: 5px;
            font-size: 0.9em;
            font-weight: 600;
        }
        
        .stat-pass { background: #e8f5e9; color: #388e3c; }
        .stat-fail { background: #ffebee; color: #c62828; }
        .stat-skip { background: #fff3e0; color: #ef6c00; }
        
        .filters {
            padding: 20px 40px;
            background: white;
            border-top: 1px solid #e0e0e0;
        }
        
        .filter-btn {
            padding: 10px 20px;
            margin: 0 5px;
            border: 2px solid #667eea;
            background: white;
            color: #667eea;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s;
        }
        
        .filter-btn:hover, .filter-btn.active {
            background: #667eea;
            color: white;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        thead {
            background: #667eea;
            color: white;
        }
        
        thead.integration-header {
            background: #c2185b;
        }
        
        th {
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        td {
            padding: 12px 15px;
            border-bottom: 1px solid #e0e0e0;
        }
        
        .test-row:hover {
            background: #f5f5f5;
        }
        
        .status-badge {
            padding: 5px 15px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
        }
        
        .status-pass { background: #4caf50; color: white; }
        .status-fail { background: #f44336; color: white; }
        .status-skip { background: #ff9800; color: white; }
        
        .category-badge {
            padding: 5px 10px;
            border-radius: 5px;
            font-size: 0.85em;
            font-weight: 600;
        }
        
        .cat-main { background: #e3f2fd; color: #1976d2; }
        .cat-service { background: #f3e5f5; color: #7b1fa2; }
        .cat-widget { background: #e8f5e9; color: #388e3c; }
        .cat-view { background: #fff3e0; color: #f57c00; }
        .cat-integration { background: #fce4ec; color: #c2185b; }
        .cat-other { background: #f5f5f5; color: #666; }
        .cat-summary { background: #e0e0e0; color: #333; }
        .cat-unit { background: #e3f2fd; color: #1976d2; }
        
        .duration {
            color: #666;
            font-size: 0.85em;
        }
        
        .empty-state {
            text-align: center;
            padding: 40px;
            color: #666;
        }
        
        .footer {
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            color: #666;
            border-top: 1px solid #e0e0e0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>BEACON Test Report</h1>
            <p class="timestamp">Generated: $generatedTime</p>
        </div>
        
        <div class="summary">
            <div class="summary-card total-card">
                <p>Total Tests</p>
                <h3>$total</h3>
            </div>
            <div class="summary-card passed-card">
                <p>Passed</p>
                <h3 style="color: #4caf50">$passed</h3>
            </div>
            <div class="summary-card failed-card">
                <p>Failed</p>
                <h3 style="color: #f44336">$failed</h3>
            </div>
            <div class="summary-card skipped-card">
                <p>Skipped</p>
                <h3 style="color: #ff9800">$skipped</h3>
            </div>
        </div>
        
        <div class="progress-container">
            <h3 style="margin-bottom: 15px;">Overall Pass Rate</h3>
            <div class="progress-bar">
                <div class="progress-fill" style="width: $passRate%">
                    $passRate%
                </div>
            </div>
        </div>
        
        <div class="filters">
            <button class="filter-btn active" onclick="filterTests('all')">All</button>
            <button class="filter-btn" onclick="filterTests('pass')">Passed</button>
            <button class="filter-btn" onclick="filterTests('fail')">Failed</button>
            <button class="filter-btn" onclick="filterTests('skip')">Skipped</button>
        </div>
        
        <!-- Unit & Widget Tests Section -->
        <div class="section">
            <div class="section-header">
                <div class="section-title">
                    <span>Unit and Widget Tests</span>
                    <span class="section-badge badge-unit">$($unitWidgetTests.Count) tests</span>
                </div>
                <div class="section-stats">
                    <span class="stat stat-pass">Passed: $unitWidgetPassed</span>
                    <span class="stat stat-fail">Failed: $unitWidgetFailed</span>
                    <span class="stat stat-skip">Skipped: $unitWidgetSkipped</span>
                </div>
            </div>
$unitWidgetSection
        </div>
        
        <!-- Integration Test Scenarios Section -->
        <div class="section">
            <div class="section-header">
                <div class="section-title">
                    <span>Integration Test Scenarios</span>
                    <span class="section-badge badge-integration">$($integrationTests.Count) scenarios</span>
                </div>
                <div class="section-stats">
                    <span class="stat stat-pass">Passed: $integrationPassed</span>
                    <span class="stat stat-fail">Failed: $integrationFailed</span>
                </div>
            </div>
$integrationSection
        </div>
        
        <div class="footer">
            <p>Beacon App - Automated Testing Framework</p>
            <p>$currentYear All Rights Reserved</p>
        </div>
    </div>
    
    <script>
        function filterTests(filter) {
            const rows = document.querySelectorAll('.test-row');
            const buttons = document.querySelectorAll('.filter-btn');
            
            buttons.forEach(btn => btn.classList.remove('active'));
            event.target.classList.add('active');
            
            rows.forEach(row => {
                if (filter === 'all') {
                    row.style.display = '';
                } else {
                    row.style.display = row.dataset.status === filter ? '' : 'none';
                }
            });
        }
        
        window.addEventListener('load', function() {
            const progressFill = document.querySelector('.progress-fill');
            const width = progressFill.style.width;
            progressFill.style.width = '0%';
            setTimeout(() => {
                progressFill.style.width = width;
            }, 100);
        });
    </script>
</body>
</html>
"@
    
    # Write HTML file
    $html | Out-File -FilePath $OutputFile -Encoding UTF8
    
    Write-Host "[SUCCESS] HTML report generated at: $OutputFile" -ForegroundColor Green
}

# Main execution
Generate-HtmlReport -LogFile $LogFile -OutputFile $OutputFile -TestResultsJson $TestResultsJson
