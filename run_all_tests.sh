#!/bin/bash

# Comprehensive Testing Script for Flutter Info Warga App
# This script runs all tests: unit, integration, linting, and coverage

echo "╔════════════════════════════════════════════════════════════╗"
echo "║     Flutter Info Warga - Comprehensive Test Suite         ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0

# Function to print section header
print_header() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${BLUE}$1${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Function to print success
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
    ((PASSED++))
}

# Function to print error
print_error() {
    echo -e "${RED}❌ $1${NC}"
    ((FAILED++))
}

# Function to print warning
print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Start timestamp
START_TIME=$(date +%s)

# ============================================
# 1. ENVIRONMENT CHECK
# ============================================
print_header "1. Environment Check"

# Check Flutter
if command -v flutter &> /dev/null; then
    FLUTTER_VERSION=$(flutter --version | head -n 1)
    print_success "Flutter installed: $FLUTTER_VERSION"
else
    print_error "Flutter not found! Please install Flutter SDK."
    exit 1
fi

# Check Dart
if command -v dart &> /dev/null; then
    DART_VERSION=$(dart --version 2>&1)
    print_success "Dart installed: $DART_VERSION"
else
    print_error "Dart not found!"
    exit 1
fi

# ============================================
# 2. CLEAN & PREPARE
# ============================================
print_header "2. Clean and Prepare"

echo "Cleaning build artifacts..."
flutter clean
rm -rf coverage/
print_success "Cleaned build artifacts"

echo "Getting dependencies..."
flutter pub get
if [ $? -eq 0 ]; then
    print_success "Dependencies installed"
else
    print_error "Failed to get dependencies"
    exit 1
fi

# ============================================
# 3. LINTING & CODE ANALYSIS
# ============================================
print_header "3. Linting & Static Code Analysis"

echo "Running Dart analyzer..."
flutter analyze > dart_analysis.json 2>&1
ANALYZE_RESULT=$?

if [ $ANALYZE_RESULT -eq 0 ]; then
    print_success "Code analysis passed - No issues found"
else
    print_warning "Code analysis found issues - Check dart_analysis.json"
    cat dart_analysis.json
fi

# Run dart format check
echo "Checking code formatting..."
dart format --set-exit-if-changed . > /dev/null 2>&1
if [ $? -eq 0 ]; then
    print_success "Code formatting is correct"
else
    print_warning "Code needs formatting - Run: dart format ."
fi

# ============================================
# 4. UNIT TESTS
# ============================================
print_header "4. Unit Tests"

echo "Running unit tests..."
flutter test --coverage --reporter expanded
UNIT_TEST_RESULT=$?

if [ $UNIT_TEST_RESULT -eq 0 ]; then
    print_success "All unit tests passed"
else
    print_error "Unit tests failed"
fi

# ============================================
# 5. TEST COVERAGE
# ============================================
print_header "5. Test Coverage Analysis"

if [ ! -f "coverage/lcov.info" ]; then
    print_warning "Coverage file not found, running tests with coverage..."
    flutter test --coverage
fi

# Calculate coverage
if [ -f "coverage/lcov.info" ]; then
    # Filter coverage
    if command -v lcov &> /dev/null; then
        lcov --remove coverage/lcov.info \
            '*.g.dart' \
            '*.freezed.dart' \
            '*_test.dart' \
            '*/test/*' \
            '*/integration_test/*' \
            'generated_plugin_registrant.dart' \
            -o coverage/lcov_filtered.info --ignore-errors unused 2>/dev/null
        
        if [ -f "coverage/lcov_filtered.info" ]; then
            mv coverage/lcov_filtered.info coverage/lcov.info
        fi
        
        # Generate HTML report
        genhtml coverage/lcov.info -o coverage/html --ignore-errors source 2>/dev/null
        
        # Get coverage percentage
        COVERAGE_SUMMARY=$(lcov --summary coverage/lcov.info 2>&1)
        COVERAGE_PERCENT=$(echo "$COVERAGE_SUMMARY" | grep "lines" | awk '{print $2}' | sed 's/%//')
        
        echo "Coverage: ${COVERAGE_PERCENT}%"
        
        # Check threshold (80% for SonarQube)
        THRESHOLD=80
        if (( $(echo "$COVERAGE_PERCENT >= $THRESHOLD" | bc -l 2>/dev/null || echo "0") )); then
            print_success "Coverage meets SonarQube threshold (>= ${THRESHOLD}%)"
        else
            print_warning "Coverage below threshold: ${COVERAGE_PERCENT}% < ${THRESHOLD}%"
        fi
        
        print_success "HTML coverage report generated at coverage/html/index.html"
    else
        print_warning "lcov not installed - Install for detailed coverage reports"
        print_warning "  Linux: sudo apt-get install lcov"
        print_warning "  macOS: brew install lcov"
    fi
else
    print_error "Coverage file not generated"
fi

# ============================================
# 6. INTEGRATION TESTS
# ============================================
print_header "6. Integration Tests"

if [ -d "integration_test" ]; then
    echo "Running integration tests..."
    flutter test integration_test
    INTEGRATION_TEST_RESULT=$?
    
    if [ $INTEGRATION_TEST_RESULT -eq 0 ]; then
        print_success "Integration tests passed"
    else
        print_error "Integration tests failed"
    fi
else
    print_warning "No integration tests found"
fi

# ============================================
# 7. SONARQUBE PREPARATION
# ============================================
print_header "7. SonarQube Preparation"

if [ -f "sonar-project.properties" ]; then
    print_success "SonarQube configuration found"
    
    if command -v sonar-scanner &> /dev/null; then
        echo "SonarQube scanner available"
        print_warning "Run 'sonar-scanner' to upload results to SonarQube"
    else
        print_warning "sonar-scanner not installed"
        echo "  Download from: https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/"
    fi
else
    print_warning "sonar-project.properties not found"
fi

# ============================================
# 8. SUMMARY
# ============================================
print_header "8. Test Summary"

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                      TEST RESULTS                          ║"
echo "╠════════════════════════════════════════════════════════════╣"
echo "║  Duration: ${DURATION}s"
echo "║  Tests Passed: ${PASSED}"
echo "║  Tests Failed/Warnings: ${FAILED}"
echo "╠════════════════════════════════════════════════════════════╣"

if [ $UNIT_TEST_RESULT -eq 0 ]; then
    echo "║  ✅ Unit Tests: PASSED"
else
    echo "║  ❌ Unit Tests: FAILED"
fi

if [ ! -z "$COVERAGE_PERCENT" ]; then
    echo "║  📊 Coverage: ${COVERAGE_PERCENT}%"
fi

if [ -d "integration_test" ]; then
    if [ $INTEGRATION_TEST_RESULT -eq 0 ]; then
        echo "║  ✅ Integration Tests: PASSED"
    else
        echo "║  ❌ Integration Tests: FAILED"
    fi
fi

if [ $ANALYZE_RESULT -eq 0 ]; then
    echo "║  ✅ Code Analysis: PASSED"
else
    echo "║  ⚠️  Code Analysis: HAS ISSUES"
fi

echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# ============================================
# 9. NEXT STEPS
# ============================================
if [ $UNIT_TEST_RESULT -eq 0 ] && [ $ANALYZE_RESULT -eq 0 ]; then
    echo -e "${GREEN}✅ All critical tests passed!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. View coverage report: open coverage/html/index.html"
    echo "  2. Upload to SonarQube: sonar-scanner"
    echo "  3. Review code analysis: cat dart_analysis.json"
    echo ""
    exit 0
else
    echo -e "${RED}❌ Some tests failed. Please fix the issues.${NC}"
    echo ""
    exit 1
fi
