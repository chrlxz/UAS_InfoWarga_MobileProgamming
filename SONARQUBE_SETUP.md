# SonarQube Setup Guide for Info Warga Flutter Project

## 📋 Overview
Panduan lengkap untuk mengintegrasikan aplikasi Flutter Info Warga dengan SonarQube untuk continuous code quality monitoring.

## 🎯 Prerequisites

1. **Flutter SDK** installed and configured
2. **Java JDK 11 or higher** (required for SonarQube)
3. **SonarQube Server** (local installation or SonarCloud)
4. **SonarQube Scanner** installed

## 🚀 Quick Setup

### Step 1: Install SonarQube Server

#### Option A: Local Installation (Docker - Recommended)
```bash
docker run -d --name sonarqube -p 9000:9000 sonarqube:latest
```

#### Option B: Manual Installation
1. Download from: https://www.sonarqube.org/downloads/
2. Extract and run:
   ```bash
   # Windows
   bin/windows-x86-64/StartSonar.bat
   
   # Linux/Mac
   bin/[OS]/sonar.sh start
   ```

#### Option C: Use SonarCloud (Cloud-based)
- Visit: https://sonarcloud.io/
- Sign up with GitHub account
- Create new organization and project

### Step 2: Access SonarQube Dashboard

1. Open browser: http://localhost:9000
2. Default credentials:
   - Username: `admin`
   - Password: `admin`
3. Change password on first login

### Step 3: Create Project

1. Click "Create Project" → "Manually"
2. Enter Project Information:
   - Project key: `info_warga`
   - Display name: `Info Warga`
3. Click "Set Up"
4. Choose "Locally"
5. Generate Token:
   - Name: `info_warga_token`
   - Click "Generate"
   - **Save this token securely!**

### Step 4: Install SonarQube Scanner

#### Windows
1. Download from: https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/
2. Extract to: `C:\sonar-scanner`
3. Add to PATH:
   ```cmd
   setx PATH "%PATH%;C:\sonar-scanner\bin"
   ```

#### Linux
```bash
wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-4.8.0.2856-linux.zip
unzip sonar-scanner-cli-4.8.0.2856-linux.zip
sudo mv sonar-scanner-4.8.0.2856-linux /opt/sonar-scanner
export PATH=$PATH:/opt/sonar-scanner/bin
```

#### macOS
```bash
brew install sonar-scanner
```

### Step 5: Configure Project

File `sonar-project.properties` sudah tersedia di root project dengan konfigurasi:

```properties
sonar.projectKey=info_warga
sonar.projectName=Info Warga
sonar.projectVersion=1.0.0
sonar.sources=lib
sonar.tests=test,integration_test
sonar.exclusions=**/*.g.dart,**/*.freezed.dart
sonar.dart.coverage.reportPaths=coverage/lcov.info
```

Update `sonar.host.url` dan `sonar.login` jika diperlukan.

### Step 6: Configure Environment Variables

#### Windows
```cmd
setx SONAR_HOST_URL "http://localhost:9000"
setx SONAR_TOKEN "your-token-from-step-3"
```

#### Linux/Mac
Add to `~/.bashrc` or `~/.zshrc`:
```bash
export SONAR_HOST_URL="http://localhost:9000"
export SONAR_TOKEN="your-token-from-step-3"
```

Then reload:
```bash
source ~/.bashrc
```

## 📊 Running Analysis

### Full Analysis Workflow

```bash
# 1. Run tests with coverage
flutter test --coverage

# 2. Run analysis
flutter analyze > dart_analysis.json

# 3. Run SonarQube scanner
sonar-scanner
```

Or use the all-in-one script:
```bash
# Windows
run_all_tests.bat

# Linux/Mac
./run_all_tests.sh
```

### Manual SonarQube Scan

```bash
sonar-scanner \
  -Dsonar.projectKey=info_warga \
  -Dsonar.sources=lib \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.login=your-token-here
```

## 🎯 Quality Gate Configuration

### Default Quality Gate Criteria

The project is configured with these thresholds:

| Metric | Threshold | Description |
|--------|-----------|-------------|
| Coverage | ≥ 80% | Minimum code coverage |
| Duplicated Lines | ≤ 3% | Maximum code duplication |
| Maintainability Rating | A | Code maintainability |
| Reliability Rating | A | Code reliability |
| Security Rating | A | Security standards |
| Cognitive Complexity | ≤ 15 | Per function |

### Customize Quality Gate

1. Go to SonarQube Dashboard
2. Navigate to "Quality Gates"
3. Create new or edit existing
4. Add conditions based on project needs

## 📈 Viewing Results

### Dashboard

1. Open http://localhost:9000
2. Click on "Info Warga" project
3. View:
   - **Overview**: Summary of code quality
   - **Issues**: Code smells, bugs, vulnerabilities
   - **Measures**: Detailed metrics
   - **Code**: Browse code with annotations
   - **Activity**: Historical data

### Key Metrics to Monitor

- **Bugs**: Issues that could cause crashes
- **Vulnerabilities**: Security issues
- **Code Smells**: Maintainability issues
- **Coverage**: Test coverage percentage
- **Duplications**: Duplicated code blocks
- **Technical Debt**: Time to fix all issues

## 🔧 Advanced Configuration

### Exclude Files from Analysis

Edit `sonar-project.properties`:
```properties
sonar.exclusions=\
  **/*.g.dart,\
  **/*.freezed.dart,\
  **/generated_plugin_registrant.dart,\
  build/**,\
  android/**,\
  ios/**
```

### Configure Coverage Exclusions

```properties
sonar.coverage.exclusions=\
  **/*_test.dart,\
  **/test/**,\
  **/integration_test/**
```

### Multi-Module Projects

```properties
sonar.modules=lib,test

sonar.lib.sonar.projectName=Library Code
sonar.lib.sonar.sources=lib

sonar.test.sonar.projectName=Tests
sonar.test.sonar.sources=test
```

## 🔄 CI/CD Integration

### GitHub Actions

Create `.github/workflows/sonarqube.yml`:

```yaml
name: SonarQube Analysis

on:
  push:
    branches: [main, develop]
  pull_request:
    types: [opened, synchronize, reopened]

jobs:
  sonarqube:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
        with:
          fetch-depth: 0
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.x'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run tests with coverage
        run: flutter test --coverage
      
      - name: Run Flutter analyze
        run: flutter analyze > dart_analysis.json
      
      - name: SonarQube Scan
        uses: sonarsource/sonarqube-scan-action@master
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
          SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

### GitLab CI

Create `.gitlab-ci.yml`:

```yaml
sonarqube:
  image: openjdk:11
  script:
    - flutter pub get
    - flutter test --coverage
    - flutter analyze > dart_analysis.json
    - sonar-scanner
  only:
    - main
    - develop
```

## 🐛 Troubleshooting

### Issue: Scanner Not Found
```bash
# Verify installation
sonar-scanner --version

# Check PATH
echo $PATH  # Linux/Mac
echo %PATH% # Windows
```

### Issue: Coverage Not Showing
```bash
# Ensure coverage file exists
ls -la coverage/lcov.info

# Regenerate coverage
flutter clean
flutter pub get
flutter test --coverage
```

### Issue: Authentication Failed
```bash
# Test connection
curl -u $SONAR_TOKEN: $SONAR_HOST_URL/api/system/status

# Verify token in SonarQube dashboard
# User → My Account → Security → Tokens
```

### Issue: Analysis Takes Too Long
```properties
# Add to sonar-project.properties
sonar.scm.disabled=true
sonar.sourceEncoding=UTF-8
```

### Issue: Out of Memory
```bash
# Increase heap size
export SONAR_SCANNER_OPTS="-Xmx2048m"

# Or in sonar-scanner properties
sonar.scanner.opts=-Xmx2048m
```

## 📊 Best Practices

### 1. Run Analysis Regularly
- Before every commit (pre-commit hook)
- On every PR (CI/CD)
- Daily on main branch

### 2. Fix Issues Promptly
- Critical: Fix immediately
- Major: Fix within sprint
- Minor: Plan for next sprint

### 3. Maintain Coverage
- Always maintain ≥ 80% coverage
- Add tests for new features
- Refactor complex functions

### 4. Monitor Trends
- Track metrics over time
- Set up alerts for regressions
- Review reports weekly

### 5. Code Reviews
- Check SonarQube before approving PRs
- Address new issues before merging
- Don't ignore code smells

## 📚 Resources

- [SonarQube Documentation](https://docs.sonarqube.org/)
- [SonarQube Scanner CLI](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner/)
- [Flutter Testing Guide](https://docs.flutter.dev/testing)
- [Dart Analysis Options](https://dart.dev/guides/language/analysis-options)

## 📞 Support

### SonarQube Community
- Forum: https://community.sonarsource.com/
- Stack Overflow: Tag `sonarqube`

### Project Issues
- Check logs: `~/.sonar/scanner-report/`
- Enable debug mode: `sonar-scanner -X`

## ✅ Verification Checklist

Before deployment, ensure:
- [ ] SonarQube server is running
- [ ] Scanner is installed and in PATH
- [ ] Token is configured
- [ ] Project is created in SonarQube
- [ ] Coverage is ≥ 80%
- [ ] No critical issues
- [ ] Quality gate is passing

## 🎓 Training Resources

1. **SonarQube Basics** (2 hours)
   - Installation and setup
   - Understanding metrics
   - Quality gates

2. **Flutter Testing** (3 hours)
   - Unit testing
   - Integration testing
   - Coverage analysis

3. **CI/CD Integration** (2 hours)
   - GitHub Actions
   - GitLab CI
   - Automated analysis

---

**Note**: Update configuration files with your actual SonarQube server URL and tokens before running analysis.
