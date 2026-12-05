# Launch all 3 Pro Fitness Studio apps in separate terminal windows
Write-Host "Starting Pro Fitness Studio Apps..." -ForegroundColor Cyan

$baseDir = "c:\Users\hp\OneDrive\Desktop\Pro Fitness Studio"

# 1. Start Super Admin App on default port (e.g. 8080)
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$baseDir\admin_app'; Write-Host '--- SUPER ADMIN APP ---' -ForegroundColor Yellow; flutter run -d chrome --web-port 8080"

# 2. Start Staff App on port 8081
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$baseDir\staff_app'; Write-Host '--- STAFF & TRAINERS APP ---' -ForegroundColor Green; flutter run -d chrome --web-port 8081"

# 3. Start Member App on port 8082
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$baseDir\member_app'; Write-Host '--- MEMBER APP ---' -ForegroundColor Magenta; flutter run -d chrome --web-port 8082"

Write-Host "All 3 apps launched in separate terminal windows!" -ForegroundColor Green
