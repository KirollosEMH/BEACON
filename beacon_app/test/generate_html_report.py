import json
import re
from datetime import datetime
from pathlib import Path


def parse_test_output(output_text):
    """Parse flutter test --machine JSON output to extract test results"""
    tests = {}
    
    if not output_text:
        return tests
    
    lines = output_text.strip().split('\n')
    
    for line in lines:
        try:
            data = json.loads(line)
            
            if data.get('type') == 'testStart':
                test_info = data.get('test', {})
                test_id = test_info.get('id')
                test_name = test_info.get('name', '')
                
                if test_id and test_name and 'loading' not in test_name.lower():
                    tests[test_id] = {
                        'name': test_name,
                        'status': 'running'
                    }
            
            elif data.get('type') == 'testDone':
                test_id = data.get('testID')
                result = data.get('result', 'unknown')
                skipped = data.get('skipped', False)
                hidden = data.get('hidden', False)
                
                if test_id in tests and not hidden:
                    if skipped or result == 'skip':
                        tests[test_id]['status'] = 'skip'
                    elif result == 'success':
                        tests[test_id]['status'] = 'pass'
                    elif result == 'error':
                        tests[test_id]['status'] = 'fail'
                        tests[test_id]['error'] = data.get('error', '')
                    
        except json.JSONDecodeError:
            continue
        except Exception as e:
            continue
    
    return tests


def categorize_test(test_name):
    """Determine test category from test name/path"""
    test_name_lower = test_name.lower()
    
    if 'integration_test' in test_name_lower or 'scenario' in test_name_lower:
        return 'Integration'
    elif '/views/' in test_name_lower or 'screen_test' in test_name_lower:
        return 'View'
    elif '/widgets/' in test_name_lower or 'widget_test' in test_name_lower:
        return 'Widget'
    elif '/services/' in test_name_lower or 'service_test' in test_name_lower:
        return 'Service'
    elif 'main_test' in test_name_lower:
        return 'Main'
    else:
        return 'Other'


def extract_test_description(test_name):
    """Extract readable description from test name"""
    # Remove file paths
    if '/' in test_name or '\\' in test_name:
        parts = re.split(r'[/\\]', test_name)
        test_name = parts[-1] if parts else test_name
    
    # Remove .dart extension
    test_name = test_name.replace('.dart', '')
    
    # Remove _test suffix
    test_name = test_name.replace('_test', '')
    
    # Clean up the name
    test_name = test_name.replace('_', ' ').strip()
    
    return test_name


def generate_html_report(log_file, output_file, test_results_json):
    """Generate HTML test report from actual test results"""
    
    print("[INFO] Generating HTML report from test results...")
    
    # Load test results JSON - support both file path and dict
    if isinstance(test_results_json, dict):
        test_data = test_results_json
    else:
        with open(test_results_json, 'r', encoding='utf-8') as f:
            test_data = json.load(f)
    
    timestamp = test_data.get("timestamp", datetime.now().strftime("%Y%m%d_%H%M%S"))
    summary = test_data.get("summary", {"totalTests": 0, "passed": 0, "failed": 0, "skipped": 0})
    
    total = summary["totalTests"]
    passed = summary["passed"]
    failed = summary["failed"]
    skipped = summary["skipped"]
    
    pass_rate = (passed / total * 100) if total > 0 else 0
    
    # Parse unit and widget test outputs to get individual test details
    unit_widget_tests = []
    integration_tests = []
    test_id_counter = 1
    
    # Read the log file to parse individual test results
    unit_tests = {}
    widget_tests = {}
    
    if Path(log_file).exists():
        with open(log_file, 'r', encoding='utf-8', errors='ignore') as f:
            log_content = f.read()
            
            # Split by test file sections
            unit_section = re.search(r'Unit Tests:.*?(?=(Widget Tests:|Integration Scenarios:|$))', log_content, re.DOTALL)
            if unit_section:
                unit_tests = parse_test_output(unit_section.group(0))
            
            widget_section = re.search(r'Widget Tests:.*?(?=(Integration Scenarios:|$))', log_content, re.DOTALL)
            if widget_section:
                widget_tests = parse_test_output(widget_section.group(0))
    
    # Add unit tests
    for test_id, test_info in unit_tests.items():
        if not test_info['name'] or 'loading' in test_info['name'].lower():
            continue
        
        unit_widget_tests.append({
            'id': f'UT{test_id_counter:03d}',
            'category': categorize_test(test_info['name']),
            'description': extract_test_description(test_info['name']),
            'status': test_info['status']
        })
        test_id_counter += 1
    
    # Add widget tests
    for test_id, test_info in widget_tests.items():
        if not test_info['name'] or 'loading' in test_info['name'].lower():
            continue
        
        unit_widget_tests.append({
            'id': f'WT{test_id_counter:03d}',
            'category': categorize_test(test_info['name']),
            'description': extract_test_description(test_info['name']),
            'status': test_info['status']
        })
        test_id_counter += 1
    
    # Add integration scenarios
    integration_scenarios = test_data.get("integrationScenarios", [])
    scenario_counter = 1
    for scenario in integration_scenarios:
        integration_tests.append({
            'id': f'IT{scenario_counter:03d}',
            'category': 'Integration',
            'description': scenario['name'],
            'status': scenario['status'],
            'duration': scenario.get('duration', 0)
        })
        scenario_counter += 1
    
    # Calculate section summaries
    unit_widget_passed = sum(1 for t in unit_widget_tests if t['status'] == 'pass')
    unit_widget_failed = sum(1 for t in unit_widget_tests if t['status'] == 'fail')
    unit_widget_skipped = sum(1 for t in unit_widget_tests if t['status'] == 'skip')
    
    integration_passed = sum(1 for t in integration_tests if t['status'] == 'pass')
    integration_failed = sum(1 for t in integration_tests if t['status'] == 'fail')
    
    # Generate HTML
    html = f'''<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BEACON Test Report - {timestamp}</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        
        body {{
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }}
        
        .container {{
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }}
        
        .header {{
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 40px;
            text-align: center;
        }}
        
        .header h1 {{
            font-size: 2.5em;
            margin-bottom: 10px;
        }}
        
        .timestamp {{
            opacity: 0.9;
            font-size: 1.1em;
        }}
        
        .summary {{
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            padding: 40px;
            background: #f8f9fa;
        }}
        
        .summary-card {{
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            text-align: center;
            transition: transform 0.3s;
        }}
        
        .summary-card:hover {{
            transform: translateY(-5px);
        }}
        
        .summary-card h3 {{
            font-size: 2.5em;
            margin: 10px 0;
        }}
        
        .total-card {{ border-left: 4px solid #667eea; }}
        .passed-card {{ border-left: 4px solid #4caf50; }}
        .failed-card {{ border-left: 4px solid #f44336; }}
        .skipped-card {{ border-left: 4px solid #ff9800; }}
        
        .progress-container {{
            padding: 40px;
            background: white;
        }}
        
        .progress-bar {{
            height: 40px;
            background: #e0e0e0;
            border-radius: 20px;
            overflow: hidden;
            position: relative;
        }}
        
        .progress-fill {{
            height: 100%;
            background: linear-gradient(90deg, #4caf50 0%, #8bc34a 100%);
            transition: width 1s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }}
        
        .section {{
            padding: 40px;
            border-top: 1px solid #e0e0e0;
        }}
        
        .section-header {{
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }}
        
        .section-title {{
            font-size: 1.5em;
            color: #333;
            display: flex;
            align-items: center;
            gap: 10px;
        }}
        
        .section-badge {{
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.7em;
            font-weight: bold;
        }}
        
        .badge-unit {{ background: #e3f2fd; color: #1976d2; }}
        .badge-integration {{ background: #fce4ec; color: #c2185b; }}
        
        .section-stats {{
            display: flex;
            gap: 15px;
        }}
        
        .stat {{
            padding: 5px 15px;
            border-radius: 5px;
            font-size: 0.9em;
            font-weight: 600;
        }}
        
        .stat-pass {{ background: #e8f5e9; color: #388e3c; }}
        .stat-fail {{ background: #ffebee; color: #c62828; }}
        .stat-skip {{ background: #fff3e0; color: #ef6c00; }}
        
        .filters {{
            padding: 20px 40px;
            background: white;
            border-top: 1px solid #e0e0e0;
        }}
        
        .filter-btn {{
            padding: 10px 20px;
            margin: 0 5px;
            border: 2px solid #667eea;
            background: white;
            color: #667eea;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: all 0.3s;
        }}
        
        .filter-btn:hover, .filter-btn.active {{
            background: #667eea;
            color: white;
        }}
        
        table {{
            width: 100%;
            border-collapse: collapse;
        }}
        
        thead {{
            background: #667eea;
            color: white;
        }}
        
        thead.integration-header {{
            background: #c2185b;
        }}
        
        th {{
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }}
        
        td {{
            padding: 12px 15px;
            border-bottom: 1px solid #e0e0e0;
        }}
        
        .test-row:hover {{
            background: #f5f5f5;
        }}
        
        .status-badge {{
            padding: 5px 15px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
        }}
        
        .status-pass {{ background: #4caf50; color: white; }}
        .status-fail {{ background: #f44336; color: white; }}
        .status-skip {{ background: #ff9800; color: white; }}
        
        .category-badge {{
            padding: 5px 10px;
            border-radius: 5px;
            font-size: 0.85em;
            font-weight: 600;
        }}
        
        .cat-main {{ background: #e3f2fd; color: #1976d2; }}
        .cat-service {{ background: #f3e5f5; color: #7b1fa2; }}
        .cat-widget {{ background: #e8f5e9; color: #388e3c; }}
        .cat-view {{ background: #fff3e0; color: #f57c00; }}
        .cat-integration {{ background: #fce4ec; color: #c2185b; }}
        .cat-other {{ background: #f5f5f5; color: #666; }}
        .cat-summary {{ background: #e0e0e0; color: #333; }}
        
        .duration {{
            color: #666;
            font-size: 0.85em;
        }}
        
        .empty-state {{
            text-align: center;
            padding: 40px;
            color: #666;
        }}
        
        .footer {{
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            color: #666;
            border-top: 1px solid #e0e0e0;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>BEACON Test Report</h1>
            <p class="timestamp">Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>
        </div>
        
        <div class="summary">
            <div class="summary-card total-card">
                <p>Total Tests</p>
                <h3>{total}</h3>
            </div>
            <div class="summary-card passed-card">
                <p>Passed</p>
                <h3 style="color: #4caf50">{passed}</h3>
            </div>
            <div class="summary-card failed-card">
                <p>Failed</p>
                <h3 style="color: #f44336">{failed}</h3>
            </div>
            <div class="summary-card skipped-card">
                <p>Skipped</p>
                <h3 style="color: #ff9800">{skipped}</h3>
            </div>
        </div>
        
        <div class="progress-container">
            <h3 style="margin-bottom: 15px;">Overall Pass Rate</h3>
            <div class="progress-bar">
                <div class="progress-fill" style="width: {pass_rate:.1f}%">
                    {pass_rate:.1f}%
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
                    <span class="section-badge badge-unit">{len(unit_widget_tests)} tests</span>
                </div>
                <div class="section-stats">
                    <span class="stat stat-pass">Passed: {unit_widget_passed}</span>
                    <span class="stat stat-fail">Failed: {unit_widget_failed}</span>
                    <span class="stat stat-skip">Skipped: {unit_widget_skipped}</span>
                </div>
            </div>
'''
    
    if unit_widget_tests:
        html += '''            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Category</th>
                        <th>Description</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
'''
        for test in unit_widget_tests:
            status_class = f"status-{test['status']}"
            category_class = f"cat-{test['category'].lower()}"
            
            html += f'''                    <tr class="test-row" data-status="{test['status']}">
                        <td><strong>{test['id']}</strong></td>
                        <td><span class="category-badge {category_class}">{test['category']}</span></td>
                        <td>{test['description']}</td>
                        <td><span class="status-badge {status_class}">{test['status'].upper()}</span></td>
                    </tr>
'''
        html += '''                </tbody>
            </table>
'''
    else:
        html += '''            <div class="empty-state">
                <p>No unit or widget tests were executed in this run.</p>
            </div>
'''
    
    html += f'''        </div>
        
        <!-- Integration Test Scenarios Section -->
        <div class="section">
            <div class="section-header">
                <div class="section-title">
                    <span>Integration Test Scenarios</span>
                    <span class="section-badge badge-integration">{len(integration_tests)} scenarios</span>
                </div>
                <div class="section-stats">
                    <span class="stat stat-pass">Passed: {integration_passed}</span>
                    <span class="stat stat-fail">Failed: {integration_failed}</span>
                </div>
            </div>
'''
    
    if integration_tests:
        html += '''            <table>
                <thead class="integration-header">
                    <tr>
                        <th>ID</th>
                        <th>Scenario</th>
                        <th>Duration</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
'''
        for test in integration_tests:
            status_class = f"status-{test['status']}"
            duration = test.get('duration', 0)
            duration_str = f"{duration:.2f}s" if duration > 0 else "-"
            
            html += f'''                    <tr class="test-row" data-status="{test['status']}">
                        <td><strong>{test['id']}</strong></td>
                        <td>{test['description']}</td>
                        <td class="duration">{duration_str}</td>
                        <td><span class="status-badge {status_class}">{test['status'].upper()}</span></td>
                    </tr>
'''
        html += '''                </tbody>
            </table>
'''
    else:
        html += '''            <div class="empty-state">
                <p>No integration test scenarios were executed in this run.</p>
            </div>
'''
    
    html += '''        </div>
        
        <div class="footer">
            <p>Beacon App - Automated Testing Framework</p>
            <p>''' + str(datetime.now().year) + ''' All Rights Reserved</p>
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
'''
    
    # Write HTML file
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(html)
    
    print(f"[SUCCESS] HTML report generated at: {output_file}")


if __name__ == "__main__":
    import sys
    if len(sys.argv) >= 4:
        generate_html_report(sys.argv[1], sys.argv[2], sys.argv[3])
