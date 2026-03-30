@echo off
if not exist "assets" mkdir "assets"
copy "C:\Users\Prawler\.gemini\antigravity\brain\fdd0fbf0-2fdb-4570-99ae-77b613f87886\drift_app_icon_1774808262153.png" "assets\icon.png"
call flutter pub get
call flutter pub run flutter_launcher_icons > launcher_icons_out.txt 2>&1
echo Done!
