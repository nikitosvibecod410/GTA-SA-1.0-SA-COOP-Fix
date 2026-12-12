@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title SA:COOP 0.3.5 + Видеофикс + Мышь + Фикс миссий + Безлимит FPS + Ping Boost

set "REPO_OWNER=nikitosvibecod410"
set "REPO_NAME=GTA-SA-1.0-SA-COOP-Fix"
set "ASSET_NAME=SA-COOP-0.3.5-GTA-SA-1.0-Fix.zip"
set "DL_URL=https://github.com/%REPO_OWNER%/%REPO_NAME%/releases/latest/download/%ASSET_NAME%"

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"

set "NO_ELEV=0"
set "ELEV_DONE=0"
set "ARG_DIR="
for %%A in (%*) do (
    if /i "%%~A"=="--no-elevate" set "NO_ELEV=1"
    if /i "%%~A"=="--elevated" set "ELEV_DONE=1"
    if exist "%%~A\models\gta3.img" set "ARG_DIR=%%~A"
)

set "IS_ADMIN=0"
net session >nul 2>&1
if not errorlevel 1 (
    set "IS_ADMIN=1"
    goto start_ui
)
if "%NO_ELEV%"=="1" goto start_ui
if "%ELEV_DONE%"=="1" goto start_ui

set "SA_SELF=%~f0"
set "SA_ARG=%ARG_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { $a=@('--elevated'); if($env:SA_ARG){ $a += ('\"' + $env:SA_ARG + '\"') }; Start-Process -FilePath $env:SA_SELF -ArgumentList $a -Verb RunAs; exit 0 } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 exit /b 0

:start_ui
echo ============================================================
echo   SA:COOP 0.3.5 + Видеофикс + Мышь + Фикс миссий + Безлимит FPS + Ping Boost
echo ============================================================
echo.
if "%IS_ADMIN%"=="0" echo [i] Запущено без прав администратора: системный буст сети будет пропущен.
echo.

rem 1. Ensure SA:COOP files exist next to install.bat
if exist "%SRC_DIR%\coop.asi" if exist "%SRC_DIR%\coop\loader\vorbisFile.dll" goto find_game

echo [1/5] Файлы SA:COOP не найдены рядом с install.bat.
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
if defined ARG_DIR (
    if exist "%ARG_DIR%\models\gta3.img" if exist "%ARG_DIR%\gta_sa.exe" (
        set "GAME_DIR=%ARG_DIR%"
        goto check_game_ok
    )
)
if exist "%SRC_DIR%\models\gta3.img" if exist "%SRC_DIR%\gta_sa.exe" (
    set "GAME_DIR=%SRC_DIR%"
    set "IN_GAME=1"
    goto check_game_ok
)

echo [2/5] Укажите папку с оригинальной GTA San Andreas 1.0 (где лежит gta_sa.exe).
echo       Можно просто перетащить папку в это окно и нажать Enter.
echo.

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

echo [2/5] Копирую файлы SA:COOP в папку игры...
copy /y "%SRC_DIR%\coop.asi" "%GAME_DIR%\coop.asi" >nul
if errorlevel 1 goto copy_fail
if exist "%SRC_DIR%\Инструкция.txt" copy /y "%SRC_DIR%\Инструкция.txt" "%GAME_DIR%\Инструкция.txt" >nul
if exist "%SRC_DIR%\install.bat" copy /y "%SRC_DIR%\install.bat" "%GAME_DIR%\install.bat" >nul
robocopy "%SRC_DIR%\coop" "%GAME_DIR%\coop" /E /NFL /NDL /NJH /NJS /NC /NS /NP >nul
if errorlevel 8 goto copy_fail

:install_loader
echo [3/5] Проверяю и устанавливаю загрузчик ASI (vorbisFile.dll)...
if exist "%GAME_DIR%\vorbisHooked.dll" (
    findstr /m /c:"vorbisfile.dll" "%GAME_DIR%\vorbisHooked.dll" >nul
    if errorlevel 1 (
        findstr /m /c:"vorbisHooked" "%GAME_DIR%\vorbisFile.dll" >nul
        if not errorlevel 1 goto restore_loader
    )
    echo       Загрузчик ASI уже установлен.
    goto apply_patches
)

if not exist "%GAME_DIR%\vorbisFile.dll" (
    copy /y "%GAME_DIR%\coop\loader\vorbisFile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
    if errorlevel 1 goto copy_fail
    echo       Загрузчик ASI скопирован.
    goto apply_patches
)

findstr /m /c:"vorbisfile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
if errorlevel 1 (
    echo       Обнаружен сторонний загрузчик ASI, оставляю его.
    goto apply_patches
)

ren "%GAME_DIR%\vorbisFile.dll" vorbisHooked.dll
if errorlevel 1 goto copy_fail
copy /y "%GAME_DIR%\coop\loader\vorbisFile.dll" "%GAME_DIR%\vorbisFile.dll" >nul
if errorlevel 1 (
    ren "%GAME_DIR%\vorbisHooked.dll" vorbisFile.dll
    goto copy_fail
)
echo       Загрузчик ASI установлен, оригинал сохранён как vorbisHooked.dll.
goto apply_patches

:restore_loader
del /f /q "%GAME_DIR%\vorbisFile.dll" >nul 2>&1
if exist "%GAME_DIR%\vorbisFile.dll" goto copy_fail
ren "%GAME_DIR%\vorbisHooked.dll" vorbisFile.dll
if errorlevel 1 goto copy_fail
echo       Прежний сторонний загрузчик ASI возвращён на место.

:apply_patches
echo [4/5] Применяю видеофикс, фикс мышки, фикс миссий, снятие лимита FPS и буст ENet (1 мс)...
set "SA_GAME_DIR=%GAME_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$exe=Join-Path $env:SA_GAME_DIR 'gta_sa.exe'; $eb=[IO.File]::ReadAllBytes($exe); $eq={param($a,$o,$b) for($i=0;$i -lt $b.Length;$i++){if($a[$o+$i] -ne $b[$i]){return $false}} return $true}; $ch=$false; if($eb.Length -eq 14383616){ $h=0x3456A1; $c=0x456180; $origV=[byte[]]@(0x8B,0x0D,0x20,0x68,0xBA,0x00,0x83,0x3C,0x88,0x00); $patV=[byte[]]@(0xE9,0xDA,0x0A,0x11,0x00,0x90,0x90,0x90,0x90,0x90); if(& $eq $eb $h $origV){ $z=$true; for($i=0;$i -lt 32;$i++){if($eb[$c+$i] -ne 0){$z=$false}}; if($z){ $cave=[byte[]]@(0x50,0xE8,0x3A,0xBF,0xF9,0xFF,0x8B,0x0D,0x20,0x68,0xBA,0x00,0x3B,0xC8,0x58,0x0F,0x83,0xCD,0xF5,0xEE,0xFF,0x83,0x3C,0x88,0x00,0xE9,0x0D,0xF5,0xEE,0xFF); [Array]::Copy($patV,0,$eb,$h,$patV.Length); [Array]::Copy($cave,0,$eb,$c,$cave.Length); $ch=$true; Write-Host '      gta_sa.exe: видеофикс psSelectDevice установлен.' } } elseif(& $eq $eb $h $patV){ Write-Host '      gta_sa.exe: видеофикс уже установлен.' }; $m1=0x345DAF; $origM1=[byte[]]@(0x1B,0xC0,0x83,0xC0,0x06); $patM1=[byte[]]@(0xB8,0x06,0x00,0x00,0x00); if(& $eq $eb $m1 $origM1){ [Array]::Copy($patM1,0,$eb,$m1,$patM1.Length); $ch=$true; Write-Host '      gta_sa.exe: фикс мышки psMouseInit (DISCL_NONEXCLUSIVE) установлен.' } elseif(& $eq $eb $m1 $patM1){ Write-Host '      gta_sa.exe: фикс мышки psMouseInit уже установлен.' }; $m2=0x346338; if($eb[$m2] -eq 0x74 -and $eb[$m2+1] -eq 0xEA){ $eb[$m2]=0x90; $eb[$m2+1]=0x90; $ch=$true }; $mu=0x13E80A; $origMU=[byte[]]@(0x85,0xC0,0x0F,0x84,0x14,0x01,0x00,0x00); $patMU=[byte[]]@(0x90,0x90,0x90,0x90,0x90,0x90,0x90,0x90); if(& $eq $eb $mu $origMU){ [Array]::Copy($patMU,0,$eb,$mu,$patMU.Length); $ch=$true }; $mg=0x3462D0; $mc=0xDB1460; $origMG=[byte[]]@(0xA1,0x54,0x70,0xC1,0x00,0x8B,0x48,0x1C); $patMG=[byte[]]@(0xE9,0x8B,0x9B,0xE2,0x00,0x90,0x90,0x90); $caveM=[Convert]::FromBase64String('U1ZXg+wgi3QkMDHAiQaJRgSJRgiJRgyJRhCDPWy3UgEAdU5oKQ1XAf8VaICFAInDhdt0PWg0DVcBU/8VbICFAKNgt1IBaEENVwFT/xVsgIUAo2S3UgFoVQ1XAVP/FWyAhQCjaLdSAccFbLdSAQEAAAChVHDBAIXAdF6LQByFwHRXiwhWahRQ/1EkhcB9Q6FUcMEAi0AciwhQ/1EcMcCJBolGBIlGCIlGDIlGEKFUcMEAi0AciwhWahRQ/1EkhcB9EDHAiQaJRgSJRgiJRgyJRhAxwIkGiUYEoVRwwQCFwA+EwQEAAIs4hf8PhLcBAACLHWS3UgGF2w+EqQEAAP/TOfgPhZ8BAACNBCRQV/8VBIOFAIXAD4SMAQAAi0QkCIXAD46AAQAAi0wkDIXJD450AQAAix1ot1IBhdt0RmoB/9NmqQCAdASATgyAagL/02apAIB0BIBODYBqBP/TZqkAgHQEgE4OgGoF/9NmqQCAdASATg+Aagb/02apAIB0BIBOEICLRCQI0fiJRCQYi0wkDNH5iUwkHI1EJBhQV/8V/IKFAIsdYLdSAYXbD4QQAQAAjUQkEFD/04XAD4TnAAAAgD2kZ7oAAA+FiQAAAIM9eLdSAQF0Nv90JBz/dCQc/xUAg4UAjUQkEFD/04tEJBCjcLdSAYtEJBSjdLdSAccFeLdSAQEAAADptQAAAItEJBArBXC3UgGJBotMJBQrDXS3UgGJTgQJyA+ElAAAAP90JBz/dCQc/xUAg4UAjUQkEFD/04tEJBCjcLdSAYtEJBSjdLdSAetrgz14t1IBAnQei0QkEKNwt1IBi0QkFKN0t1IBxwV4t1IBAgAAAOtEi0QkEInCKxVwt1IBiRajcLdSAYtMJBSJyisVdLdSAYlWBIkNdLdSAesaxwV4t1IBAAAAADHAiQaJRgSJRgiJRgyJRhAxwIPEIF9eW8N1c2VyMzIuZGxsAEdldEN1cnNvclBvcwBHZXRGb3JlZ3JvdW5kV2luZG93AEdldEFzeW5jS2V5U3RhdGUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='); if(& $eq $eb $mg $origMG){ $z=$true; for($i=0;$i -lt $caveM.Length;$i++){if($eb[$mc+$i] -ne 0){$z=$false}}; if($z){ [Array]::Copy($patMG,0,$eb,$mg,$patMG.Length); [Array]::Copy($caveM,0,$eb,$mc,$caveM.Length); $ch=$true; Write-Host '      gta_sa.exe: Win32 фикс мышки/камеры (GetCursorPos + SetCursorPos) установлен.' } } elseif(& $eq $eb $mg $patMG){ if(-not (& $eq $eb $mc $caveM)){ [Array]::Copy($caveM,0,$eb,$mc,$caveM.Length); $ch=$true; Write-Host '      gta_sa.exe: Win32 фикс мышки/камеры обновлён (свободная мышка в меню Esc).' } else { Write-Host '      gta_sa.exe: Win32 фикс мышки/камеры уже установлен.' } }; if($ch){ [IO.File]::WriteAllBytes($exe,$eb) } } else { Write-Host '      gta_sa.exe: нестандартный размер exe, бинарные патчи пропущены.' }"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$exe=Join-Path $env:SA_GAME_DIR 'gta_sa.exe'; $eb=[IO.File]::ReadAllBytes($exe); $eq={param($a,$o,$b) for($i=0;$i -lt $b.Length;$i++){if($a[$o+$i] -ne $b[$i]){return $false}} return $true}; $ch=$false; if($eb.Length -eq 14383616){ $lh=0x14120B; $lc=0x4561A0; $origL=[byte[]]@(0xE8,0x30,0xFE,0xFF,0xFF); $patL=[byte[]]@(0xE8,0x90,0x4F,0x31,0x00); $caveL=[byte[]]@(0xFF,0x74,0x24,0x04,0xE8,0x97,0xAE,0xCE,0xFF,0xA1,0x5C,0xE5,0x8A,0x00,0x83,0xE8,0x02,0x83,0xF8,0x01,0x77,0x47,0xBA,0x00,0x34,0xB7,0x00,0x66,0x83,0x7A,0x5C,0x00,0x75,0x1A,0x31,0xC0,0x66,0x83,0x7A,0xBA,0x00,0x74,0x03,0x83,0xC0,0x80,0x66,0x83,0x7A,0xBC,0x00,0x74,0x03,0x83,0xE8,0x80,0x66,0x89,0x42,0x5C,0x66,0x83,0x7A,0x5E,0x00,0x75,0x1A,0x31,0xC0,0x66,0x83,0x7A,0xB6,0x00,0x74,0x03,0x83,0xC0,0x80,0x66,0x83,0x7A,0xB8,0x00,0x74,0x03,0x83,0xE8,0x80,0x66,0x89,0x42,0x5E,0xC2,0x04,0x00); $oldBadL=[byte[]]@(0xE8,0x9B,0xAE,0xCE,0xFF); if(& $eq $eb $lh $origL){ $z=$true; for($i=0;$i -lt 96;$i++){if($eb[$lc+$i] -ne 0){$z=$false}}; if($z){ [Array]::Copy($patL,0,$eb,$lh,$patL.Length); [Array]::Copy($caveL,0,$eb,$lc,$caveL.Length); $ch=$true; Write-Host '      gta_sa.exe: фикс стрелочек Lowrider (Cesar Vialpando) установлен.' } } elseif(& $eq $eb $lh $patL){ if(& $eq $eb $lc $oldBadL){ [Array]::Copy($caveL,0,$eb,$lc,$caveL.Length); $ch=$true; Write-Host '      gta_sa.exe: фикс стрелочек Lowrider обновлён (стек __thiscall исправлен).' } else { Write-Host '      gta_sa.exe: фикс стрелочек Lowrider уже установлен.' } }; $sh=0x28A8AB; $scv=0x4560A0; $origS=[byte[]]@(0xE8,0x20,0xED,0xFF,0xFF); $patS=[byte[]]@(0xE8,0xF0,0xB7,0x1C,0x00); if(& $eq $eb $sh $origS){ $z=$true; for($i=0;$i -lt 117;$i++){if($eb[$scv+$i] -ne 0){$z=$false}}; if($z){ $caveS=[byte[]]@(0x51,0xFF,0xB6,0xDC,0x04,0x00,0x00,0xFF,0xB6,0xD8,0x04,0x00,0x00,0x68,0x55,0x55,0xD5,0x3F,0xD9,0x04,0x24,0xD8,0x35,0x5C,0xCB,0xB7,0x00,0xD9,0x1C,0x24,0x58,0x3D,0x00,0x00,0x00,0x3F,0x73,0x05,0xB8,0x00,0x00,0x00,0x3F,0x3D,0x00,0x00,0x40,0x41,0x76,0x05,0xB8,0x00,0x00,0x40,0x41,0x50,0xD9,0x04,0x24,0xD9,0xC0,0xD8,0x8E,0xD8,0x04,0x00,0x00,0xD9,0x9E,0xD8,0x04,0x00,0x00,0xD8,0x8E,0xDC,0x04,0x00,0x00,0xD9,0x9E,0xDC,0x04,0x00,0x00,0x83,0xC4,0x04,0x8B,0x4C,0x24,0x08,0xFF,0x74,0x24,0x10,0xE8,0xCB,0x34,0xE3,0xFF,0x8F,0x86,0xD8,0x04,0x00,0x00,0x8F,0x86,0xDC,0x04,0x00,0x00,0x59,0xC2,0x04,0x00); [Array]::Copy($patS,0,$eb,$sh,$patS.Length); [Array]::Copy($caveS,0,$eb,$scv,$caveS.Length); $ch=$true; Write-Host '      gta_sa.exe: фикс плавания и ныряния при высоком FPS установлен.' } } elseif(& $eq $eb $sh $patS){ Write-Host '      gta_sa.exe: фикс плавания при высоком FPS уже установлен.' }; $fl=0x34816A; $origFL=[byte[]]@(0x80,0x3D,0x88,0x30,0xA4,0x00,0x01,0x74,0x0E); $patFL=[byte[]]@(0xEB,0x2C,0x90,0x90,0x90,0x90,0x90,0x90,0x90); if(& $eq $eb $fl $origFL){ [Array]::Copy($patFL,0,$eb,$fl,$patFL.Length); $ch=$true; Write-Host '      gta_sa.exe: принудительное ограничение FPS в кат-сценах и ритм-миссиях снято.' } elseif(& $eq $eb $fl $patFL){ Write-Host '      gta_sa.exe: ограничение FPS уже снято.' }; if($ch){ [IO.File]::WriteAllBytes($exe,$eb) } }"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$eq={param($a,$o,$b) for($i=0;$i -lt $b.Length;$i++){if($a[$o+$i] -ne $b[$i]){return $false}} return $true}; $scm=Join-Path $env:SA_GAME_DIR 'data\script\main.scm'; if(Test-Path $scm){ $mb=[IO.File]::ReadAllBytes($scm); if($mb.Length -eq 3079599){ $mc=$false; $zOrig=[byte[]]@(0x13,0x00,0x03,0x3D,0x00,0x06,0x00,0x00,0xC8,0x42,0x90,0x00,0x02,0xFC,0x73,0x03,0x3D,0x00); $zBad=[byte[]]@(0x13,0x00,0x03,0x3D,0x00,0x06,0x00,0x00,0x48,0x43,0x7E,0x00,0x02,0xFC,0x73,0x03,0x3D,0x00); foreach($off in @(1877324,1881597)){ if(& $eq $mb $off $zBad){ [Array]::Copy($zOrig,0,$mb,$off,$zOrig.Length); $mc=$true } }; $d1Orig=[byte[]]@(0x0D,0x00,0x02,0x2C,0x01,0x06,0xA6,0x9B,0x44,0x3B); $d1Pat=[byte[]]@(0x7E,0x00,0x02,0x2C,0x01,0x06,0xA6,0x9B,0xC4,0x3A); if(& $eq $mb 1498161 $d1Orig){ [Array]::Copy($d1Pat,0,$mb,1498161,$d1Pat.Length); $mc=$true }; $d2Orig=[byte[]]@(0x09,0x00,0x02,0x2C,0x01,0x06,0x42,0x60,0x65,0x3C); $d2Pat=[byte[]]@(0x78,0x00,0x02,0x2C,0x01,0x06,0x42,0x60,0xE5,0x3B); if(& $eq $mb 1498440 $d2Orig){ [Array]::Copy($d2Pat,0,$mb,1498440,$d2Pat.Length); $mc=$true }; $cOrig=[byte[]]@(0x0F,0x00,0x03,0x8F,0x00,0x06,0x9A,0x99,0x99,0x3D); $cPat=[byte[]]@(0x7F,0x00,0x03,0x8F,0x00,0x06,0x9A,0x99,0x19,0x3D); if(& $eq $mb 2936376 $cOrig){ [Array]::Copy($cPat,0,$mb,2936376,$cPat.Length); $mc=$true }; $m5Orig=[byte[]]@(0x0B,0x00,0x03,0x37,0x00,0x06,0x96,0x43,0x0B,0x3C,0x0F,0x00,0x03,0x38,0x00,0x06,0xCD,0xCC,0x4C,0x3D,0x0B,0x00,0x03,0x3A,0x00,0x06,0x96,0x43,0x0B,0x3C,0x0F,0x00,0x03,0x3B,0x00,0x06,0xCD,0xCC,0x4C,0x3D); $m5Pat=[byte[]]@(0x79,0x00,0x03,0x37,0x00,0x06,0x96,0x43,0x8B,0x3B,0x7F,0x00,0x03,0x38,0x00,0x06,0xCD,0xCC,0xCC,0x3C,0x79,0x00,0x03,0x3A,0x00,0x06,0x96,0x43,0x8B,0x3B,0x7F,0x00,0x03,0x3B,0x00,0x06,0xCD,0xCC,0xCC,0x3C); if(& $eq $mb 2537235 $m5Orig){ [Array]::Copy($m5Pat,0,$mb,2537235,$m5Pat.Length); $mc=$true }; if($mc){ [IO.File]::WriteAllBytes($scm,$mb); Write-Host '      main.scm: фиксы миссий (Dam Jump, Vigilante, A Home In The Hills) установлены.' } else { Write-Host '      main.scm: фиксы миссий уже установлены.' } } }; $asi=Join-Path $env:SA_GAME_DIR 'coop.asi'; if(Test-Path $asi){ $ab=[IO.File]::ReadAllBytes($asi); $ac=$false; if($ab[0x1394B4] -eq 0x6A -and $ab[0x1394B5] -eq 0x02){$ab[0x1394B5]=1;$ac=$true}; if($ab[0x1387D3] -eq 0x6A -and $ab[0x1387D4] -eq 0x32){$ab[0x1387D4]=5;$ac=$true}; if($ab[0x138FDC] -eq 0x6A -and $ab[0x138FDD] -eq 0x32){$ab[0x138FDD]=5;$ac=$true}; if($ac){[IO.File]::WriteAllBytes($asi,$ab); Write-Host '      coop.asi: ENet опрос ускорен (1 мс).' } else { Write-Host '      coop.asi: ENet ускорение уже активно.' } }; $srv=Join-Path $env:SA_GAME_DIR 'coop\coop-server.exe'; if(Test-Path $srv){ $sb2=[IO.File]::ReadAllBytes($srv); if($sb2[0x6159] -eq 0x6A -and $sb2[0x615A] -eq 0x05){$sb2[0x615A]=1; [IO.File]::WriteAllBytes($srv,$sb2); Write-Host '      coop-server.exe: ENet опрос ускорен (5 мс -> 1 мс).' } }; $setPath=Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'GTA San Andreas User Files\gta_sa.set'; if(Test-Path $setPath){ $sb=[IO.File]::ReadAllBytes($setPath); if($sb.Length -eq 2900){ $sc=$false; if($sb[0xB35] -ne 0){ $sb[0xB35]=0;$sc=$true; Write-Host '      gta_sa.set: ограничение FPS выключено (безлимит FPS).' }; if([BitConverter]::ToInt32($sb,0xB36) -ne 0){ $sb[0xB36]=0;$sb[0xB37]=0;$sb[0xB38]=0;$sb[0xB39]=0;$sc=$true; Write-Host '      gta_sa.set: сохранённый видеорежим сброшен на 0.' }; if($sb[0xB3A] -ne 0){ $sb[0xB3A]=0;$sc=$true; Write-Host '      gta_sa.set: управление переключено на Мышь + Клавиатура (камера мышкой включена).' }; if([BitConverter]::ToSingle($sb,0xB14) -lt 0.0002){ $sb[0xB14]=0x0A;$sb[0xB15]=0xD7;$sb[0xB16]=0x23;$sb[0xB17]=0x3B;$sc=$true; Write-Host '      gta_sa.set: чувствительность мышки сброшена на стандартную.' }; if($sc){ [IO.File]::WriteAllBytes($setPath,$sb) } } }"

echo [5/5] Системный буст пинга (отключение троттлинга Windows, QoS, фаервол)...
if "%IS_ADMIN%"=="0" (
    echo       Пропущено ^(нужны права администратора для реестра, адаптера и фаервола^).
    goto done_ok
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$mm='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'; if(Test-Path $mm){ Set-ItemProperty -Path $mm -Name 'NetworkThrottlingIndex' -Value ([uint32]::MaxValue) -Type DWord -Force; Set-ItemProperty -Path $mm -Name 'SystemResponsiveness' -Value 0 -Type DWord -Force; Write-Host '      Windows NetworkThrottlingIndex отключён, SystemResponsiveness = 0.' }; Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object {$_.Status -eq 'Up'} | ForEach-Object { $n=$_.Name; foreach($kw in @('*InterruptModeration','*EEE','GreenEthernet','PowerSavingMode')){ Set-NetAdapterAdvancedProperty -Name $n -RegistryKeyword $kw -RegistryValue 0 -NoRestart -ErrorAction SilentlyContinue }; Write-Host ('      Сетевой адаптер ' + $n + ': оптимизирован для минимальной задержки.') }; $exe=Join-Path $env:SA_GAME_DIR 'gta_sa.exe'; $srv=Join-Path $env:SA_GAME_DIR 'coop\coop-server.exe'; foreach($rn in @('SA-COOP-Game-In','SA-COOP-Game-Out','SA-COOP-Server-In','SA-COOP-Server-Out','SA-COOP-UDP-7788-In','SA-COOP-UDP-7788-Out')){ Remove-NetFirewallRule -DisplayName $rn -ErrorAction SilentlyContinue }; New-NetFirewallRule -DisplayName 'SA-COOP-Game-In' -Direction Inbound -Program $exe -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; New-NetFirewallRule -DisplayName 'SA-COOP-Game-Out' -Direction Outbound -Program $exe -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; New-NetFirewallRule -DisplayName 'SA-COOP-Server-In' -Direction Inbound -Program $srv -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; New-NetFirewallRule -DisplayName 'SA-COOP-Server-Out' -Direction Outbound -Program $srv -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; New-NetFirewallRule -DisplayName 'SA-COOP-UDP-7788-In' -Direction Inbound -Protocol UDP -LocalPort 7788 -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; New-NetFirewallRule -DisplayName 'SA-COOP-UDP-7788-Out' -Direction Outbound -Protocol UDP -LocalPort 7788 -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null; Write-Host '      Брандмауэр Windows: правила для gta_sa.exe, coop-server.exe и UDP 7788 добавлены.'; if(Get-Command New-NetQosPolicy -ErrorAction SilentlyContinue){ Remove-NetQosPolicy -Name 'SA-COOP-Game-DSCP' -Confirm:$false -ErrorAction SilentlyContinue; Remove-NetQosPolicy -Name 'SA-COOP-Server-DSCP' -Confirm:$false -ErrorAction SilentlyContinue; New-NetQosPolicy -Name 'SA-COOP-Game-DSCP' -AppPathNameMatchCondition 'gta_sa.exe' -IPProtocolMatchCondition UDP -DSCPAction 46 -ErrorAction SilentlyContinue | Out-Null; New-NetQosPolicy -Name 'SA-COOP-Server-DSCP' -AppPathNameMatchCondition 'coop-server.exe' -IPProtocolMatchCondition UDP -DSCPAction 46 -ErrorAction SilentlyContinue | Out-Null; Write-Host '      QoS DSCP 46 для UDP-пакетов игры активирован.' }"

:done_ok
echo.
echo ============================================================
echo   Готово! Игра, мышка/камера, фикс миссий, безлимит FPS, SA:COOP и буст пинга установлены.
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
