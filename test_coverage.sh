#!/bin/bash

# Script untuk menjalankan test coverage dengan kriteria SonarQube
# Requirements: Flutter SDK, lcov (untuk Linux/Mac) atau OpenCppCoverage (untuk Windows)

echo "======================================"
echo "Flutter Test Coverage Script"
echo "SonarQube Quality Gate Compliance"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Clean previous coverage data
echo "🧹 Cleaning previous coverage data..."
rm -rf coverage/
rm -f coverage/lcov.info
echo "✅ Cleaned"
echo ""

# 2. Run tests with coverage
echo "🧪 Running unit tests with coverage..."
flutter test --coverage
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Unit tests failed!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Unit tests passed${NC}"
echo ""

# 3. Check if lcov.info was generated
if [ ! -f "coverage/lcov.info" ]; then
    echo -e "${RED}❌ Coverage file not generated!${NC}"
    exit 1
fi

# 4. Remove generated files and test files from coverage
echo "🔧 Filtering coverage data..."
lcov --remove coverage/lcov.info \
    '*.g.dart' \
    '*.freezed.dart' \
    '*_test.dart' \
    '*/test/*' \
    '*/integration_test/*' \
    'generated_plugin_registrant.dart' \
    -o coverage/lcov_filtered.info 2>/dev/null

if [ -f "coverage/lcov_filtered.info" ]; then
    mv coverage/lcov_filtered.info coverage/lcov.info
    echo "✅ Coverage data filtered"
else
    echo -e "${YELLOW}⚠️  lcov not found, using unfiltered coverage${NC}"
fi
echo ""

# 5. Generate HTML report
echo "📊 Generating HTML coverage report..."
genhtml coverage/lcov.info -o coverage/html 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ HTML report generated at coverage/html/index.html${NC}"
else
    echo -e "${YELLOW}⚠️  genhtml not found, skipping HTML report${NC}"
fi
echo ""

# 6. Calculate coverage percentage
echo "📈 Calculating coverage metrics..."
COVERAGE_PERCENT=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines" | awk '{print $2}' | sed 's/%//')

if [ -z "$COVERAGE_PERCENT" ]; then
    # Alternative method using dart
    COVERAGE_PERCENT=$(flutter test --coverage 2>&1 | grep -o '[0-9]\+\.[0-9]\+%' | head -1 | sed 's/%//')
fi

echo "Coverage: ${COVERAGE_PERCENT}%"
echo ""

# 7. Check against SonarQube threshold (80%)
THRESHOLD=80
if (( $(echo "$COVERAGE_PERCENT >= $THRESHOLD" | bc -l 2>/dev/null || echo "0") )); then
    echo -e "${GREEN}✅ Coverage meets SonarQube threshold (>= ${THRESHOLD}%)${NC}"
else
    echo -e "${RED}❌ Coverage below SonarQube threshold (< ${THRESHOLD}%)${NC}"
    echo -e "${YELLOW}   Current: ${COVERAGE_PERCENT}%${NC}"
    echo -e "${YELLOW}   Required: ${THRESHOLD}%${NC}"
    exit 1
fi
echo ""

# 8. Generate coverage summary
echo "======================================"
echo "Coverage Summary"
echo "======================================"
lcov --summary coverage/lcov.info 2>/dev/null || echo "Install lcov for detailed summary"
echo ""

echo "======================================"
echo "✅ Coverage check completed successfully!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. View HTML report: open coverage/html/index.html"
echo "2. Upload to SonarQube: sonar-scanner"
echo "3. View metrics in SonarQube dashboard"
