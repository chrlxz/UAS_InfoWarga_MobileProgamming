@echo off
REM Comprehensive Testing Script for Flutter Info Warga App (Windows)
REM This script runs all tests: unit, integration, linting, and coverage

echo ╔════════════════════════════════════════════════════════════╗
echo ║     Flutter Info Warga - Comprehensive Test Suite         ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

setlocal enabledelayedexpansion

REM Counters
set PASSED=0
set FAILED=0

REM Start timestamp
set START_TIME=%time%

REM ============================================
REM 1. ENVIRONMENT CHECK
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m1. Environment Check[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

where flutter >nul 2>nul
if %errorlevel% equ 0 (
    echo [92m✅ Flutter installed[0m
    set /a PASSED+=1
) else (
    echo [91m❌ Flutter not found! Please install Flutter SDK.[0m
    exit /b 1
)

where dart >nul 2>nul
if %errorlevel% equ 0 (
    echo [92m✅ Dart installed[0m
    set /a PASSED+=1
) else (
    echo [91m❌ Dart not found![0m
    exit /b 1
)

REM ============================================
REM 2. CLEAN & PREPARE
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m2. Clean and Prepare[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo Cleaning build artifacts...
call flutter clean
if exist coverage rmdir /s /q coverage
echo [92m✅ Cleaned build artifacts[0m
set /a PASSED+=1

echo Getting dependencies...
call flutter pub get
if %errorlevel% equ 0 (
    echo [92m✅ Dependencies installed[0m
    set /a PASSED+=1
) else (
    echo [91m❌ Failed to get dependencies[0m
    set /a FAILED+=1
    exit /b 1
)

REM ============================================
REM 3. LINTING & CODE ANALYSIS
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m3. Linting ^& Static Code Analysis[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo Running Dart analyzer...
call flutter analyze > dart_analysis.json 2>&1
if %errorlevel% equ 0 (
    echo [92m✅ Code analysis passed - No issues found[0m
    set /a PASSED+=1
) else (
    echo [93m⚠️  Code analysis found issues - Check dart_analysis.json[0m
    type dart_analysis.json
    set /a FAILED+=1
)

echo Checking code formatting...
call dart format --set-exit-if-changed . >nul 2>&1
if %errorlevel% equ 0 (
    echo [92m✅ Code formatting is correct[0m
    set /a PASSED+=1
) else (
    echo [93m⚠️  Code needs formatting - Run: dart format .[0m
    set /a FAILED+=1
)

REM ============================================
REM 4. UNIT TESTS
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m4. Unit Tests[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo Running unit tests...
call flutter test --coverage --reporter expanded
set UNIT_TEST_RESULT=%errorlevel%

if %UNIT_TEST_RESULT% equ 0 (
    echo [92m✅ All unit tests passed[0m
    set /a PASSED+=1
) else (
    echo [91m❌ Unit tests failed[0m
    set /a FAILED+=1
)

REM ============================================
REM 5. TEST COVERAGE
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m5. Test Coverage Analysis[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if not exist "coverage\lcov.info" (
    echo [93m⚠️  Coverage file not found, running tests with coverage...[0m
    call flutter test --coverage
)

if exist "coverage\lcov.info" (
    REM Calculate coverage percentage
    set TOTAL_LINES=0
    set COVERED_LINES=0
    
    for /f "tokens=2 delims=," %%a in ('findstr /C:"LF:" coverage\lcov.info') do (
        set /a TOTAL_LINES+=%%a
    )
    
    for /f "tokens=2 delims=," %%a in ('findstr /C:"LH:" coverage\lcov.info') do (
        set /a COVERED_LINES+=%%a
    )
    
    if !TOTAL_LINES! GTR 0 (
        set /a COVERAGE_PERCENT=COVERED_LINES*100/TOTAL_LINES
    ) else (
        set COVERAGE_PERCENT=0
    )
    
    echo Coverage: !COVERAGE_PERCENT!%%
    
    REM Check threshold (80% for SonarQube)
    set THRESHOLD=80
    if !COVERAGE_PERCENT! GEQ !THRESHOLD! (
        echo [92m✅ Coverage meets SonarQube threshold ^(^>= !THRESHOLD!%%^)[0m
        set /a PASSED+=1
    ) else (
        echo [93m⚠️  Coverage below threshold: !COVERAGE_PERCENT!%% ^< !THRESHOLD!%%[0m
        set /a FAILED+=1
    )
    
    echo [92m✅ Coverage report available at coverage\lcov.info[0m
) else (
    echo [91m❌ Coverage file not generated[0m
    set /a FAILED+=1
)

REM ============================================
REM 6. INTEGRATION TESTS
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m6. Integration Tests[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "integration_test" (
    echo Running integration tests...
    call flutter test integration_test
    set INTEGRATION_TEST_RESULT=!errorlevel!
    
    if !INTEGRATION_TEST_RESULT! equ 0 (
        echo [92m✅ Integration tests passed[0m
        set /a PASSED+=1
    ) else (
        echo [91m❌ Integration tests failed[0m
        set /a FAILED+=1
    )
) else (
    echo [93m⚠️  No integration tests found[0m
)

REM ============================================
REM 7. SONARQUBE PREPARATION
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m7. SonarQube Preparation[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "sonar-project.properties" (
    echo [92m✅ SonarQube configuration found[0m
    set /a PASSED+=1
    
    where sonar-scanner >nul 2>nul
    if %errorlevel% equ 0 (
        echo SonarQube scanner available
        echo [93m⚠️  Run 'sonar-scanner' to upload results to SonarQube[0m
    ) else (
        echo [93m⚠️  sonar-scanner not installed[0m
        echo   Download from: https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/
    )
) else (
    echo [93m⚠️  sonar-project.properties not found[0m
    set /a FAILED+=1
)

REM ============================================
REM 8. SUMMARY
REM ============================================
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo [94m8. Test Summary[0m
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                      TEST RESULTS                          ║
echo ╠════════════════════════════════════════════════════════════╣
echo ║  Tests Passed: %PASSED%
echo ║  Tests Failed/Warnings: %FAILED%
echo ╠════════════════════════════════════════════════════════════╣

if %UNIT_TEST_RESULT% equ 0 (
    echo ║  [92m✅ Unit Tests: PASSED[0m
) else (
    echo ║  [91m❌ Unit Tests: FAILED[0m
)

if defined COVERAGE_PERCENT (
    echo ║  📊 Coverage: !COVERAGE_PERCENT!%%
)

if exist "integration_test" (
    if defined INTEGRATION_TEST_RESULT (
        if !INTEGRATION_TEST_RESULT! equ 0 (
            echo ║  [92m✅ Integration Tests: PASSED[0m
        ) else (
            echo ║  [91m❌ Integration Tests: FAILED[0m
        )
    )
)

echo ╚════════════════════════════════════════════════════════════╝
echo.

REM ============================================
REM 9. NEXT STEPS
REM ============================================
if %UNIT_TEST_RESULT% equ 0 (
    echo [92m✅ All critical tests passed![0m
    echo.
    echo Next steps:
    echo   1. View coverage report: coverage\lcov.info
    echo   2. Upload to SonarQube: sonar-scanner
    echo   3. Review code analysis: type dart_analysis.json
    echo.
    pause
    exit /b 0
) else (
    echo [91m❌ Some tests failed. Please fix the issues.[0m
    echo.
    pause
    exit /b 1
)
