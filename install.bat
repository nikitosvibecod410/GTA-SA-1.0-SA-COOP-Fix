@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title SA:COOP 0.3.5 + Video Fix — Установка

set "REPO_OWNER=nikitosvibecod410"
set "REPO_NAME=GTA-SA-1.0-SA-COOP-Fix"
set "ASSET_NAME=SA-COOP-0.3.5-GTA-SA-1.0-Fix.zip"
set "DL_URL=https://github.com/%REPO_OWNER%/%REPO_NAME%/releases/latest/download/%ASSET_NAME%"

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"

echo ============================================================
echo   SA:COOP 0.3.5 + Видеофикс для GTA San Andreas 1.0
echo ============================================================
echo.

rem 1. Ensure SA:COOP files exist next to install.bat (download from GitHub Release if needed)
if exist "%SRC_DIR%\coop.asi" if exist "%SRC_DIR%\coop\loader\vorbisFile.dll" goto find_game

echo [1/4] Файлы SA:COOP не найдены рядом с install.bat.
echo       Скачиваю архив %ASSET_NAME% с GitHub...
echo.
set "TMP_ZIP=%TEMP%\%ASSET_NAME%"
if exist "%TMP_ZIP%" del /f /q "%TMP_ZIP%" >nul 2>&1

where curl.exe >nul 2>&1
if not errorlevel 1 (
    curl.exe -L --fail --progress-bar -o "%TMP_ZIP%" "%DL_URL%"
)
if not exist "%TMP_ZIP%" (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%DL_URL%' -OutFile '%TMP_ZIP%' -UseBasicParsing"
)
if not exist "%TMP_ZIP%" (
    echo.
    echo [ОШИБКА] Не удалось скачать архив с GitHub:
    echo          %DL_URL%
    echo Проверьте интернет или скачайте архив вручную из раздела Releases.
    pause
    exit /b 1
)

echo.
echo       Распаковка архива...
tar.exe -x -f "%TMP_ZIP%" -C "%SRC_DIR%"
set "TAR_RC=%errorlevel%"
del /f /q "%TMP_ZIP%" >nul 2>&1
if not "%TAR_RC%"=="0" (
    echo [ОШИБКА] Не удалось распаковать архив %ASSET_NAME%.
    pause
    exit /b 1
)
if not exist "%SRC_DIR%\coop.asi" (
    echo [ОШИБКА] После распаковки не найден coop.asi.
    pause
    exit /b 1
)

:find_game
set "IN_GAME=0"
if not "%~1"=="" (
    if exist "%~1\models\gta3.img" if exist "%~1\gta_sa.exe" (
        set "GAME_DIR=%~1"
        goto check_game_ok
    )
)
if exist "%SRC_DIR%\models\gta3.img" if exist "%SRC_DIR%\gta_sa.exe" (
    set "GAME_DIR=%SRC_DIR%"
    set "IN_GAME=1"
    goto check_game_ok
)

echo [2/4] Укажите папку с оригинальной GTA San Andreas 1.0 (где лежит gta_sa.exe).
echo       Можно просто перетащить папку в это окно и нажать Enter.
echo.

rem Show auto-detected GTA SA folders as hints
for %%R in ("%USERPROFILE%\Desktop" "C:\Games" "D:\Games" "E:\Games" "C:\Program Files (x86)") do (
    if exist "%%~R" (
        for /d %%D in ("%%~R\*GTA*") do (
            if exist "%%~D\models\gta3.img" if exist "%%~D\gta_sa.exe" (
                echo   Найдена игра: %%~D
            )
        )
    )
)
echo.

set "TRIES=0"
:ask_dir
set /a TRIES+=1
if %TRIES% GTR 5 (
    echo [ОШИБКА] Путь к папке с игрой не указан.
    exit /b 1
)
set "GAME_DIR="
echo Введите путь к папке с игрой (или перетащите её сюда) и нажмите Enter:
set /p "GAME_DIR=> "
if not defined GAME_DIR goto ask_dir
set "GAME_DIR=%GAME_DIR:"=%"
if "%GAME_DIR:~-1%"=="\" set "GAME_DIR=%GAME_DIR:~0,-1%"

if not exist "%GAME_DIR%\models\gta3.img" (
    echo [!] В этой папке нет models\gta3.img. Это не папка GTA San Andreas 1.0.
    goto ask_dir
)
if not exist "%GAME_DIR%\gta_sa.exe" (
    echo [!] В этой папке нет gta_sa.exe.
    goto ask_dir
)

:check_game_ok
echo.
echo Папка игры: "%GAME_DIR%"
echo.

if "%IN_GAME%"=="1" goto install_loader

echo [2/4] Копирую файлы SA:COOP в папку игры...
copy /y "%SRC_DIR%\coop.asi" "%GAME_DIR%\coop.asi" >nul
if errorlevel 1 goto copy_fail
if exist "%SRC_DIR%\Инструкция.txt" copy /y "%SRC_DIR%\Инструкция.txt" "%GAME_DIR%\Инструкция.txt" >nul
if exist "%SRC_DIR%\install.bat" copy /y "%SRC_DIR%\install.bat" "%GAME_DIR%\install.bat" >nul
robocopy "%SRC_DIR%\coop" "%GAME_DIR%\coop" /E /NFL /NDL /NJH /NJS /NC /NS /NP >nul
if errorlevel 8 goto copy_fail

:install_loader
echo [3/4] Проверяю и устанавливаю загрузчик ASI (vorbisFile.dll)...
if exist "%GAME_DIR%\vorbisHooked.dll" (
    findstr /m /c:"vorbisfile.dll" "%GAME_DIR%\vorbisHooked.dll" >nul
    if errorlevel 1 (
        findstr /m /c:"vorbisHooked" "%GAME_DIR%\vorbisFile.dll" >nul
        if not errorlevel 1 goto restore_loader
    )
    echo       Загрузчик ASI уже установлен.
    goto apply_fix
)

if not exist "%GAME_DIR%\vorbisFile.dll" (
    echo [!] В папке игры нет vorbisFile.dll. Копирую загрузчик напрямую...
    copy /y "%GAME_DIR%\coop\loader\vorbisFile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
    if errorlevel 1 goto copy_fail
    goto apply_fix
)

findstr /m /c:"vorbisfile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
if errorlevel 1 (
    echo       Обнаружен сторонний загрузчик ASI, оставляю его.
    goto apply_fix
)

ren "%GAME_DIR%\vorbisFile.dll" vorbisHooked.dll
if errorlevel 1 goto copy_fail
copy /y "%GAME_DIR%\coop\loader\vorbisFile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
if errorlevel 1 (
    ren "%GAME_DIR%\vorbisHooked.dll" vorbisFile.dll
    goto copy_fail
)
echo       Загрузчик ASI установлен, оригинал сохранён как vorbisHooked.dll.
goto apply_fix

:restore_loader
del /f /q "%GAME_DIR%\vorbisFile.dll" >nul 2>&1
if exist "%GAME_DIR%\vorbisFile.dll" goto copy_fail
ren "%GAME_DIR%\vorbisHooked.dll" vorbisFile.dll
if errorlevel 1 goto copy_fail
echo       Прежний сторонний загрузчик ASI возвращён на место.

:apply_fix
echo [4/4] Применяю фикс видеорежима (gta_sa.exe + gta_sa.set)...
set "SA_GAME_DIR=%GAME_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$exe=Join-Path $env:SA_GAME_DIR 'gta_sa.exe'; $eb=[IO.File]::ReadAllBytes($exe); $h=0x3456A1; $c=0x456180; $orig=[byte[]]@(0x8B,0x0D,0x20,0x68,0xBA,0x00,0x83,0x3C,0x88,0x00); $patched=[byte[]]@(0xE9,0xDA,0x0A,0x11,0x00,0x90,0x90,0x90,0x90,0x90); $eq={param($a,$o,$b) for($i=0;$i -lt $b.Length;$i++){if($a[$o+$i] -ne $b[$i]){return $false}} return $true}; if($eb.Length -eq 14383616 -and (& $eq $eb $h $orig)){ $z=$true; for($i=0;$i -lt 32;$i++){if($eb[$c+$i] -ne 0){$z=$false}}; if($z){ $cave=[byte[]]@(0x50,0xE8,0x3A,0xBF,0xF9,0xFF,0x8B,0x0D,0x20,0x68,0xBA,0x00,0x3B,0xC8,0x58,0x0F,0x83,0xCD,0xF5,0xEE,0xFF,0x83,0x3C,0x88,0x00,0xE9,0x0D,0xF5,0xEE,0xFF); [Array]::Copy($patched,0,$eb,$h,$patched.Length); [Array]::Copy($cave,0,$eb,$c,$cave.Length); [IO.File]::WriteAllBytes($exe,$eb); Write-Host '      gta_sa.exe: видеофикс psSelectDevice установлен.' } else { Write-Host '      gta_sa.exe: область патча занята, пропуск.' } } elseif($eb.Length -eq 14383616 -and (& $eq $eb $h $patched)){ Write-Host '      gta_sa.exe: видеофикс уже установлен.' } else { Write-Host '      gta_sa.exe: нестандартный exe, бинарный патч пропущен.' }; $setPath=Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'GTA San Andreas User Files\gta_sa.set'; if(Test-Path $setPath){ $sb=[IO.File]::ReadAllBytes($setPath); if($sb.Length -eq 2900 -and ([BitConverter]::ToInt32($sb,0xB36) -ne 0)){ $sb[0xB36]=0;$sb[0xB37]=0;$sb[0xB38]=0;$sb[0xB39]=0; [IO.File]::WriteAllBytes($setPath,$sb); Write-Host '      gta_sa.set: сохранённый видеорежим сброшен на 0.' } }"

echo.
echo ============================================================
echo   Готово! Игра и SA:COOP полностью установлены.
echo   Запуск: "%GAME_DIR%\gta_sa.exe" (окно коопа — клавиша F9)
echo ============================================================
echo.
choice /c YN /n /m "Запустить игру сейчас? (Y - да, N - выход): "
if errorlevel 2 exit /b 0
start "" /d "%GAME_DIR%" "%GAME_DIR%\gta_sa.exe"
exit /b 0

:copy_fail
echo.
echo [ОШИБКА] Не удалось скопировать или изменить файлы в папке игры.
echo Если игра установлена в Program Files, запустите install.bat от имени администратора.
pause
exit /b 1
