import os
import sys
import subprocess
import time
import json
import re
from datetime import datetime
from pathlib import Path

class Colors:
    CYAN = '\033[96m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    RED = '\033[91m'
    WHITE = '\033[97m'
    RESET = '\033[0m'

def print_colored(message, color=Colors.WHITE):
    """Print colored message to terminal"""
    print(f"{color}{message}{Colors.RESET}")

def run_command(command, log_file=None, shell=True):
    """Run a command and optionally log output"""
    try:
        result = subprocess.run(
            command,
            shell=shell,
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='ignore',
            timeout=300
        )
        
        if log_file:
            with open(log_file, 'a', encoding='utf-8') as f:
                f.write(f"\n=== Command: {command} ===\n")
                f.write(result.stdout)
                f.write(result.stderr)
        
        return result.stdout + result.stderr, result.returncode
    except subprocess.TimeoutExpired:
        return "Command timed out", 1
    except Exception as e:
        return f"Error: {str(e)}", 1

def main():
    print_colored("=" * 50, Colors.CYAN)
    print_colored("   BEACON APP AUTOMATED TEST SUITE", Colors.CYAN)
    print_colored("=" * 50, Colors.CYAN)
    print()

    # Setup paths - relative to script location
    SCRIPT_DIR = Path(__file__).parent.resolve()  # test/ directory
    PROJECT_ROOT = SCRIPT_DIR.parent  # beacon_app/ directory
    RESULTS_DIR = PROJECT_ROOT / "test_results"
    LOG_DIR = RESULTS_DIR / "logs"
    VIDEO_DIR = RESULTS_DIR / "recordings"
    REPORTS_DIR = RESULTS_DIR / "reports"

    # Create directories
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    VIDEO_DIR.mkdir(parents=True, exist_ok=True)
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    TIMESTAMP = datetime.now().strftime("%Y%m%d_%H%M%S")
    LOG_FILE = LOG_DIR / f"test_log_{TIMESTAMP}.txt"
    TEST_RESULTS_JSON = RESULTS_DIR / f"test_results_{TIMESTAMP}.json"

    # Change to project directory
    os.chdir(PROJECT_ROOT)

    with open(LOG_FILE, 'w', encoding='utf-8') as f:
        f.write(f"[INFO] Starting Auto Test at {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    
    print_colored(f"[INFO] Starting Auto Test at {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}", Colors.WHITE)
    print()

    # ================================
    # Step 1: Check Flutter Installation
    # ================================
    print_colored("[STEP 1] Checking Flutter installation...", Colors.YELLOW)
    output, code = run_command("flutter --version", LOG_FILE)
    
    if code == 0:
        print_colored("[SUCCESS] Flutter is installed", Colors.GREEN)
        print()
    else:
        print_colored("[ERROR] Flutter is not installed or not in PATH", Colors.RED)
        sys.exit(1)

    # ================================
    # Step 2: Get Flutter Dependencies
    # ================================
    print_colored("[STEP 2] Getting Flutter dependencies...", Colors.YELLOW)
    output, code = run_command("flutter pub get", LOG_FILE)
    
    if code == 0:
        print_colored("[SUCCESS] Dependencies installed", Colors.GREEN)
        print()
    else:
        print_colored("[ERROR] Failed to get dependencies", Colors.RED)
        sys.exit(1)

    # ================================
    # Step 3: Generate Mock Files
    # ================================
    print_colored("[STEP 3] Generating mock files...", Colors.YELLOW)
    output, code = run_command("flutter pub run build_runner build --delete-conflicting-outputs", LOG_FILE)
    
    if code == 0:
        print_colored("[SUCCESS] Mock files generated", Colors.GREEN)
        print()
    else:
        print_colored("[WARNING] Mock generation failed, continuing...", Colors.YELLOW)
        print()

    # ================================
    # Step 4: Check Connected Devices
    # ================================
    print_colored("[STEP 4] Checking for connected devices...", Colors.YELLOW)
    devices_output, code = run_command("adb devices", LOG_FILE)
    
    if "device" in devices_output and code == 0:
        print_colored("[SUCCESS] Device connected", Colors.GREEN)
        print()
    else:
        print_colored("[INFO] No device connected. Attempting to start emulator...", Colors.YELLOW)
        print_colored("[INFO] Starting Pixel 6 API 34 emulator...", Colors.YELLOW)
        
        # Start emulator in background
        subprocess.Popen(["emulator", "-avd", "Pixel_6_API_34"], 
                        stdout=subprocess.DEVNULL, 
                        stderr=subprocess.DEVNULL,
                        encoding='utf-8',
                        errors='ignore')
        
        print_colored("[INFO] Waiting for emulator to boot (60 seconds)...", Colors.YELLOW)
        time.sleep(60)
        
        # Wait for device to be ready
        max_attempts = 10
        device_ready = False
        
        for attempt in range(1, max_attempts + 1):
            print_colored(f"[INFO] Checking device status (attempt {attempt}/{max_attempts})...", Colors.YELLOW)
            boot_output, _ = run_command("adb shell getprop sys.boot_completed")
            
            if "1" in boot_output:
                device_ready = True
                print_colored("[SUCCESS] Emulator is ready", Colors.GREEN)
                break
            else:
                print_colored("[INFO] Waiting for emulator...", Colors.YELLOW)
                time.sleep(10)
        
        if not device_ready:
            print_colored("[ERROR] Emulator failed to start properly", Colors.RED)
            sys.exit(1)
    
    print()

    # ================================
    # Step 5: Run Unit Tests (No Recording)
    # ================================
    print_colored("[STEP 5] Running unit tests...", Colors.YELLOW)
    unit_test_start = time.time()
    
    unit_test_output, unit_code = run_command("flutter test --machine", LOG_FILE)
    unit_test_duration = time.time() - unit_test_start
    
    if unit_code == 0 or unit_code == 1:  # 1 means some tests failed but ran
        print_colored(f"[SUCCESS] Unit tests completed in {unit_test_duration:.2f} seconds", Colors.GREEN)
        print()
    else:
        print_colored("[ERROR] Unit tests failed", Colors.RED)
        print()

    # ================================
    # Step 6: Run Widget Tests (No Recording)
    # ================================
    print_colored("[STEP 6] Running widget tests...", Colors.YELLOW)
    widget_test_start = time.time()
    
    widget_test_output, widget_code = run_command("flutter test test/widgets/ --machine", LOG_FILE)
    widget_test_duration = time.time() - widget_test_start
    
    if widget_code == 0 or widget_code == 1:
        print_colored(f"[SUCCESS] Widget tests completed in {widget_test_duration:.2f} seconds", Colors.GREEN)
        print()
    else:
        print_colored("[ERROR] Widget tests failed", Colors.RED)
        print()

    # ================================
    # Step 7-11: Run Integration Test Scenarios with Recordings
    # ================================
    print_colored("[STEP 7] Running integration test scenarios with recordings...", Colors.YELLOW)

    scenarios = [
        {"name": "Scenario 1: App Launch", "file": "scenario_1_app_launch.dart", "description": "App Launch and Initialization"},
        {"name": "Scenario 2: Navigation", "file": "scenario_2_navigation.dart", "description": "Navigation Flow Testing"},
        {"name": "Scenario 3: Resources", "file": "scenario_3_resources.dart", "description": "Resources Management"},
        {"name": "Scenario 4: Performance", "file": "scenario_4_performance.dart", "description": "Performance and Stability"},
        {"name": "Scenario 5: Create Join Room", "file": "scenario_5_create_join_room.dart", "description": "Create and Join Room Flow"},
        {"name": "Scenario 6: Resource Request", "file": "scenario_6_resource_request_flow.dart", "description": "Resource Request Flow"},
        {"name": "Scenario 7: Offer Resource", "file": "scenario_7_offer_resource_flow.dart", "description": "Offer Resource Flow"},
        {"name": "Scenario 8: Profile Management", "file": "scenario_8_profile_management.dart", "description": "Profile Management Flow"},
        {"name": "Scenario 9: Emergency Alerts", "file": "scenario_9_emergency_alert_notifications.dart", "description": "Emergency Alert and Notifications Flow"}
    ]

    scenario_results = []
    scenario_videos = []

    for idx, scenario in enumerate(scenarios):
        print()
        print_colored(f"[INFO] Running {scenario['name']}...", Colors.CYAN)
        
        scenario_timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        scenario_device_video = f"/sdcard/scenario_{idx + 1}_{scenario_timestamp}.mp4"
        safe_name = re.sub(r'[^a-zA-Z0-9]', '_', scenario['name'])
        scenario_local_video = VIDEO_DIR / f"scenario_{idx + 1}_{safe_name}_{scenario_timestamp}.mp4"
        
        # Kill any existing screenrecord processes
        run_command("adb shell pkill -9 screenrecord")
        time.sleep(2)
        
        # Start recording for this scenario in background
        print_colored(f"[INFO] Starting recording for {scenario['name']}...", Colors.YELLOW)
        
        recording_process = subprocess.Popen(
            f"adb shell screenrecord --time-limit 180 {scenario_device_video}",
            shell=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            encoding='utf-8',
            errors='ignore'
        )
        
        time.sleep(3)
        
        # Run the scenario test
        scenario_start = time.time()
        scenario_output, scenario_code = run_command(
            f'flutter test "integration_test\\{scenario["file"]}" --machine',
            LOG_FILE
        )
        scenario_duration = time.time() - scenario_start
        
        if scenario_code == 0:
            print_colored(f"[SUCCESS] {scenario['name']} completed in {scenario_duration:.2f} seconds", Colors.GREEN)
            scenario_results.append({
                "name": scenario['name'],
                "description": scenario['description'],
                "status": "pass",
                "duration": scenario_duration
            })
        else:
            print_colored(f"[ERROR] {scenario['name']} failed", Colors.RED)
            scenario_results.append({
                "name": scenario['name'],
                "description": scenario['description'],
                "status": "fail",
                "duration": 0
            })
        
        # Stop recording for this scenario
        print_colored(f"[INFO] Stopping recording for {scenario['name']}...", Colors.YELLOW)
        
        # Send interrupt signal to screenrecord process
        run_command("adb shell pkill -INT screenrecord")
        time.sleep(2)
        
        # Terminate the Python recording process
        recording_process.terminate()
        
        # Wait for video file to finalize
        print_colored("[INFO] Waiting for video file to finalize...", Colors.YELLOW)
        time.sleep(8)
        
        # Verify recording process stopped
        ps_output, _ = run_command("adb shell ps")
        if "screenrecord" in ps_output:
            print_colored("[WARNING] screenrecord still running, forcing stop...", Colors.YELLOW)
            run_command("adb shell pkill -9 screenrecord")
            time.sleep(3)
        
        # Pull recording from device
        print_colored(f"[INFO] Pulling recording for {scenario['name']}...", Colors.YELLOW)
        
        # Check if file exists
        check_output, _ = run_command(f'adb shell "[ -f {scenario_device_video} ] && echo exists"')
        
        if "exists" in check_output:
            pull_output, pull_code = run_command(f'adb pull {scenario_device_video} "{scenario_local_video}"', LOG_FILE)
            if pull_code == 0:
                print_colored(f"[SUCCESS] Recording saved to: {scenario_local_video}", Colors.GREEN)
                scenario_videos.append(str(scenario_local_video))
            
            # Cleanup device
            run_command(f"adb shell rm {scenario_device_video}")
        else:
            print_colored("[WARNING] Recording file not found on device", Colors.YELLOW)
        
        time.sleep(2)

    print()
    print()

    # ================================
    # Step 8: Parse Test Results
    # ================================
    print_colored("[STEP 8] Parsing test results...", Colors.YELLOW)

    test_results = {
        "timestamp": TIMESTAMP,
        "unitTests": [],
        "widgetTests": [],
        "integrationScenarios": scenario_results,
        "summary": {
            "totalTests": 0,
            "passed": 0,
            "failed": 0,
            "skipped": 0
        },
        "videos": scenario_videos
    }

    # Parse unit test results
    if unit_test_output:
        test_results["summary"]["totalTests"] += unit_test_output.count('"type": "testStart"')
        test_results["summary"]["passed"] += unit_test_output.count('"result": "success"')
        test_results["summary"]["failed"] += unit_test_output.count('"result": "error"')
        test_results["summary"]["skipped"] += unit_test_output.count('"result": "skip"')

    # Parse widget test results
    if widget_test_output:
        test_results["summary"]["totalTests"] += widget_test_output.count('"type": "testStart"')
        test_results["summary"]["passed"] += widget_test_output.count('"result": "success"')
        test_results["summary"]["failed"] += widget_test_output.count('"result": "error"')
        test_results["summary"]["skipped"] += widget_test_output.count('"result": "skip"')

    # Add integration scenario results
    for scenario in scenario_results:
        test_results["summary"]["totalTests"] += 1
        if scenario["status"] == "pass":
            test_results["summary"]["passed"] += 1
        else:
            test_results["summary"]["failed"] += 1

    # Save results to JSON
    with open(TEST_RESULTS_JSON, 'w', encoding='utf-8') as f:
        json.dump(test_results, f, indent=2)

    print_colored("[SUCCESS] Test results parsed", Colors.GREEN)
    print()

    # ================================
    # Step 9: Generate HTML Report
    # ================================
    print_colored("[STEP 9] Generating HTML report...", Colors.YELLOW)

    html_report_path = REPORTS_DIR / f"test_report_{TIMESTAMP}.html"

    # Call the Python HTML report generator
    try:
        from generate_html_report import generate_html_report
        generate_html_report(str(LOG_FILE), str(html_report_path), test_results)
        print_colored(f"[SUCCESS] HTML report generated: {html_report_path}", Colors.GREEN)
    except Exception as e:
        print_colored(f"[WARNING] Failed to generate HTML report: {e}", Colors.YELLOW)

    print()

    # ================================
    # Final Summary
    # ================================
    print_colored("=" * 50, Colors.CYAN)
    print_colored("          TEST SUMMARY", Colors.CYAN)
    print_colored("=" * 50, Colors.CYAN)
    print_colored(f"Total Tests: {test_results['summary']['totalTests']}", Colors.WHITE)
    print_colored(f"Passed: {test_results['summary']['passed']}", Colors.GREEN)
    
    failed_color = Colors.RED if test_results['summary']['failed'] > 0 else Colors.GREEN
    print_colored(f"Failed: {test_results['summary']['failed']}", failed_color)
    print_colored(f"Skipped: {test_results['summary']['skipped']}", Colors.YELLOW)
    print()
    print_colored(f"Log File: {LOG_FILE}", Colors.WHITE)
    print_colored(f"HTML Report: {html_report_path}", Colors.WHITE)
    print()
    print_colored("Integration Scenario Videos:", Colors.CYAN)
    for video in scenario_videos:
        print_colored(f"  - {video}", Colors.WHITE)
    print_colored("=" * 50, Colors.CYAN)
    print()
    print_colored(f"[INFO] Auto Test Completed at {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}", Colors.CYAN)

    # Open HTML report in browser
    if html_report_path.exists():
        print_colored("[INFO] Opening HTML report in browser...", Colors.YELLOW)
        import webbrowser
        webbrowser.open(str(html_report_path))

    # Exit with appropriate code
    if test_results['summary']['failed'] > 0:
        sys.exit(1)
    else:
        sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print_colored("\n[INFO] Test execution interrupted by user", Colors.YELLOW)
        sys.exit(1)
    except Exception as e:
        print_colored(f"\n[ERROR] Unexpected error: {e}", Colors.RED)
        import traceback
        traceback.print_exc()
        sys.exit(1)
