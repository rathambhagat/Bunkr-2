# 05_GITHUB_ACTIONS.md - Robust CI/CD Pipeline

## 1. Instructions for the AI Agent
This file defines the exact GitHub Actions workflow to build the Android APK in the cloud. It includes caching to speed up builds and prevent the "429 Too Many Requests" Maven errors.

## 2. The Workflow File (`.github/workflows/build-apk.yml`)
Create this exact file path in the root of the repository.

```yaml
name: Build Android APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch: # Allows manual triggering from the GitHub UI

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
      
    - name: Setup Java
      uses: actions/setup-java@v4
      with:
        distribution: 'zulu'
        java-version: '17'
        
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.24.0'
        channel: 'stable'
        cache: true # Caches Flutter SDK to speed up builds
        
    - name: Cache Gradle
      uses: actions/cache@v4
      with:
        path: |
          ~/.gradle/caches
          ~/.gradle/wrapper
        key: ${{ runner.os }}-gradle-${{ hashFiles('**/*.gradle*', '**/gradle-wrapper.properties') }}
        restore-keys: |
          ${{ runner.os }}-gradle-
          
    - name: Get dependencies
      run: flutter pub get
      
    - name: Build APK (Release)
      run: flutter build apk --release
      
    - name: Upload APK artifact
      uses: actions/upload-artifact@v4
      with:
        name: bunkr-release-apk
        path: build/app/outputs/flutter-apk/app-release.apk
        retention-days: 14
```

## 3. Why this prevents the 429 Error:
1. **Gradle Caching**: The `actions/cache@v4` step saves downloaded Maven dependencies. On subsequent runs, GitHub won't need to download them from Maven Central, completely bypassing the rate limit.
2. **Workflow Dispatch**: The `workflow_dispatch` trigger allows you to manually click "Run workflow" in the GitHub Actions tab if a push fails due to a temporary network blip.
```

***

### 🚀 What to do with these:
1. Save these as `04_GLUE_AND_ROUTING.md` and `05_GITHUB_ACTIONS.md` in your project folder.
2. You now have the **complete 5-file Spec-Driven Architecture**. 
3. When you are ready to add the Stats screen or the Weekly Timetable screen, you can feed these files to Cursor or any AI agent, and it will generate perfectly integrated code.

### ⏳ Regarding the GitHub Actions Build:
The `.github/workflows/build-apk.yml` file I provided above **already includes the Gradle caching fix**. 

**Your Action Plan:**
1. Make sure the `.github/workflows/build-apk.yml` file in your repo matches the one above.
2. Wait about 15-30 minutes for GitHub's servers to reset their rate limits.
3. Go to your GitHub repo → **Actions** tab → Click the failed workflow → Click **"Re-run all jobs"** in the top right.

Because of the new caching step, it has a massively higher chance of succeeding on the retry. Let me know when you try the re-run!
