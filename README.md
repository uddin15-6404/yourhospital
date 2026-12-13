# Hospital App – File Downloader

Simple Flutter app to download files with progress and open them from the app documents folder (no storage permission needed).

## Prerequisites
- Flutter SDK at `D:\tools\flutter` (already set)
- Visual Studio Build Tools 2022 (Desktop C++ workload) for Windows builds
- Chrome for web runs

## Run on Windows (debug with hot reload)
```powershell
cd D:\hospital
flutter run -d windows
```
Press `r` for hot reload, `R` for hot restart, `q` to quit.

## Build Windows release (produces .exe)
```powershell
cd D:\hospital
flutter build windows
# Output: build\windows\runner\Release\hospital_app.exe
```

## Run on Web (Chrome, debug)
```powershell
cd D:\hospital
flutter run -d chrome --web-hostname=localhost --web-port=8080
```
Then open http://localhost:8080 if it doesn’t auto-open.

## Build Web release (static files)
```powershell
cd D:\hospital
flutter build web
# Output in build\web
```

## Notes
- Change the shared REST and WebSocket API origin in `lib/core/api/api_config.dart`.
- Android SDK not configured (not needed for web/Windows).
- If `flutter` isn’t recognized in a new shell, open a fresh terminal or append PATH:
  ```powershell
  $Env:PATH += ';D:\tools\flutter\bin'
  ```
Run Hospitla Backed api 
 cd .\hospital_backend\
 go run ./cmd/api  