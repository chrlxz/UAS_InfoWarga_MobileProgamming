@echo off
REM Script untuk menjalankan test coverage dengan kriteria SonarQube (Windows)
REM Requirements: Flutter SDK

echo ======================================
echo Flutter Test Coverage Script
echo SonarQube Quality Gate Compliance
echo ======================================
echo.

REM 1. Clean previous coverage data
echo [92m🧹 Cleaning previous coverage data...[0m
if exist coverage rmdir /s /q coverage
if exist coverage\lcov.info del /f coverage\lcov.info
echo [92m✅ Cleaned[0m
echo.

REM 2. Run tests with coverage
echo [92m🧪 Running unit tests with coverage...[0m
flutter test --coverage
if errorlevel 1 (
    echo [91m❌ Unit tests failed![0m
    exit /b 1
)
echo [92m✅ Unit tests passed[0m
echo.

REM 3. Check if lcov.info was generated
if not exist "coverage\lcov.info" (
    echo [91m❌ Coverage file not generated![0m
    exit /b 1
)

REM 4. Generate coverage summary using Dart
echo [92m📈 Calculating coverage metrics...[0m
for /f "tokens=*" %%a in ('flutter test --coverage 2^>^&1 ^| findstr /C:"All tests passed"') do set TEST_OUTPUT=%%a
echo.

REM 5. Parse coverage from lcov.info
echo [92m📊 Generating coverage report...[0m

REM Count total lines and covered lines
set TOTAL_LINES=0
set COVERED_LINES=0

for /f "tokens=2 delims=," %%a in ('findstr /C:"LF:" coverage\lcov.info') do (
    set /a TOTAL_LINES+=%%a
)

for /f "tokens=2 delims=," %%a in ('findstr /C:"LH:" coverage\lcov.info') do (
    set /a COVERED_LINES+=%%a
)

REM Calculate coverage percentage
if %TOTAL_LINES% GTR 0 (
    set /a COVERAGE_PERCENT=COVERED_LINES*100/TOTAL_LINES
) else (
    set COVERAGE_PERCENT=0
)

echo Coverage: %COVERAGE_PERCENT%%%
echo Total Lines: %TOTAL_LINES%
echo Covered Lines: %COVERED_LINES%
echo.

REM 6. Check against SonarQube threshold (80%)
set THRESHOLD=80
if %COVERAGE_PERCENT% GEQ %THRESHOLD% (
    echo [92m✅ Coverage meets SonarQube threshold ^(^>= %THRESHOLD%%%^)[0m
) else (
    echo [91m❌ Coverage below SonarQube threshold ^(^< %THRESHOLD%%%^)[0m
    echo [93m   Current: %COVERAGE_PERCENT%%%[0m
    echo [93m   Required: %THRESHOLD%%%[0m
    exit /b 1
)
echo.

REM 7. Generate HTML report (if lcov is available)
echo [92m📊 Attempting to generate HTML report...[0m
where perl >nul 2>nul
if %errorlevel% equ 0 (
    where genhtml >nul 2>nul
    if %errorlevel% equ 0 (
        genhtml coverage\lcov.info -o coverage\html
        echo [92m✅ HTML report generated at coverage\html\index.html[0m
    ) else (
        echo [93m⚠️  genhtml not found, skipping HTML report[0m
        echo    Install lcov: http://ltp.sourceforge.net/coverage/lcov.php
    )
) else (
    echo [93m⚠️  Perl not found, skipping HTML report[0m
)
echo.

echo ======================================
echo Coverage Summary
echo ======================================
echo Total Lines: %TOTAL_LINES%
echo Covered Lines: %COVERED_LINES%
echo Coverage: %COVERAGE_PERCENT%%%
echo ======================================
echo.

echo ======================================
echo [92m✅ Coverage check completed successfully![0m
echo ======================================
echo.
echo Next steps:
echo 1. View coverage\lcov.info for detailed line coverage
echo 2. Upload to SonarQube: sonar-scanner.bat
echo 3. View metrics in SonarQube dashboard
echo.

pause
