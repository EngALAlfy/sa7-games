@echo off
echo Creating keystore for Pomodoro Timer app...
cd /d "%~dp0"

REM Generate the keystore file
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pomodoro-key -storepass pomodoro123 -keypass pomodoro123 -dname "CN=Pomodoro Timer, OU=Development, O=YourCompany, L=YourCity, S=YourState, C=US"

echo.
echo Keystore created successfully!
echo File location: %cd%\key.jks
echo.
echo You can now build a signed release APK with:
echo flutter build apk --release
echo.
pause
