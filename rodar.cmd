@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0appnutrimirim\tool\rodar_android.ps1" %*
if errorlevel 1 (
    echo.
    echo Nao foi possivel iniciar o aplicativo. Veja o erro acima.
    pause
    exit /b 1
)
