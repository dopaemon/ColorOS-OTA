@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ================================================================
REM  ColorOS 17 Full Hybrid ROM Downloader & Auto-Joiner (Windows)
REM
REM  Usage:
REM    download.bat mayfly
REM    download.bat mayfly /out "D:\ROMs"
REM  Default destination: %USERPROFILE%\Downloads
REM ================================================================

set "OTA_REPO=dopaemon/ColorOS-OTA"
if defined COLOROS_OTA_REPO set "OTA_REPO=%COLOROS_OTA_REPO%"
set "DEVICE="
set "TAG_OVERRIDE="
set "OUT_OVERRIDE="
set "KEEP_PARTS=0"

:parse_args
if "%~1"=="" goto :args_done
if /I "%~1"=="/h" goto :usage
if /I "%~1"=="-h" goto :usage
if /I "%~1"=="--help" goto :usage
if /I "%~1"=="/out" (
    set "OUT_OVERRIDE=%~2"
    shift
    shift
    goto :parse_args
)
if /I "%~1"=="-o" (
    set "OUT_OVERRIDE=%~2"
    shift
    shift
    goto :parse_args
)
if /I "%~1"=="--out" (
    set "OUT_OVERRIDE=%~2"
    shift
    shift
    goto :parse_args
)
if /I "%~1"=="/tag" (
    set "TAG_OVERRIDE=%~2"
    shift
    shift
    goto :parse_args
)
if /I "%~1"=="--tag" (
    set "TAG_OVERRIDE=%~2"
    shift
    shift
    goto :parse_args
)
if /I "%~1"=="/keep-parts" (
    set "KEEP_PARTS=1"
    shift
    goto :parse_args
)
if /I "%~1"=="--keep-parts" (
    set "KEEP_PARTS=1"
    shift
    goto :parse_args
)
if not defined DEVICE (
    set "DEVICE=%~1"
    shift
    goto :parse_args
)
echo ERROR: Unknown argument "%~1"
goto :usage

:usage
echo Usage: download.bat ^<device^> [/out ^<dir^>] [/tag ^<release_tag^>] [/keep-parts]
echo Example:
echo   download.bat mayfly
echo Default destination: %%USERPROFILE%%\Downloads
pause
exit /b 2

:args_done
if not defined DEVICE (
    set /p "DEVICE=Enter device codename (default: mayfly): "
    if not defined DEVICE set "DEVICE=mayfly"
)

if defined TAG_OVERRIDE (
    set "TAG=%TAG_OVERRIDE%"
) else (
    set "TAG=base-%DEVICE%"
)
set "BASE_URL=https://github.com/%OTA_REPO%/releases/download/%TAG%"
if defined COLOROS_BASE_URL set "BASE_URL=%COLOROS_BASE_URL%"

REM Locate curl.exe (built into Windows 10/11)
set "CURL_BIN="
if exist "%SystemRoot%\System32\curl.exe" (
    set "CURL_BIN=%SystemRoot%\System32\curl.exe"
) else (
    for /f "delims=" %%I in ('where curl.exe 2^>nul') do (
        if not defined CURL_BIN set "CURL_BIN=%%I"
    )
)
if not defined CURL_BIN (
    echo ERROR: curl.exe not found. Windows 10 1803+ / Windows 11 includes curl.exe.
    goto :fail
)

REM Determine Downloads directory
if defined OUT_OVERRIDE (
    set "DEST_DIR=%OUT_OVERRIDE%"
) else (
    set "DEST_DIR=%USERPROFILE%\Downloads"
)
if not exist "%DEST_DIR%" mkdir "%DEST_DIR%"

set "STAGE_DIR=%DEST_DIR%\.coloros-dl-%TAG%"
if not exist "%STAGE_DIR%" mkdir "%STAGE_DIR%"
set "MANIFEST_FILE=%STAGE_DIR%\manifest.txt"

echo ================================================================
echo   ColorOS 17 Full Hybrid ROM Downloader (Windows)
echo ================================================================
echo   Device      : %DEVICE% (release: %TAG%)
echo   Repository  : %OTA_REPO%
echo   Destination : %DEST_DIR%
echo ================================================================
echo.

echo Fetching release manifest (%BASE_URL%/manifest.txt)...
"%CURL_BIN%" -fsSL --retry 3 --retry-delay 2 "%BASE_URL%/manifest.txt" -o "%MANIFEST_FILE%"
if errorlevel 1 (
    echo ERROR: Could not fetch manifest for device "%DEVICE%" ^(tag "%TAG%"^).
    echo Check that release "%TAG%" exists in https://github.com/%OTA_REPO%/releases
    rmdir /s /q "%STAGE_DIR%" >nul 2>&1
    goto :fail
)

set "FILENAME="
set "TOTAL_SIZE="
set "EXPECTED_SHA="
set "TOTAL_PARTS=0"

for /f "usebackq tokens=1,* delims==" %%K in ("%MANIFEST_FILE%") do (
    if /I "%%K"=="FILENAME" set "FILENAME=%%L"
    if /I "%%K"=="SIZE" set "TOTAL_SIZE=%%L"
    if /I "%%K"=="SHA256" set "EXPECTED_SHA=%%L"
    if /I "%%K"=="PART" (
        set /a TOTAL_PARTS+=1
        set "PART_SPEC_!TOTAL_PARTS!=%%L"
    )
)

if not defined FILENAME goto :bad_manifest
if not defined EXPECTED_SHA goto :bad_manifest
if "%TOTAL_PARTS%"=="0" goto :bad_manifest

set "FINAL_PATH=%DEST_DIR%\%FILENAME%"

REM Check if already downloaded and verified
if exist "%FINAL_PATH%" (
    echo Existing file found at "%FINAL_PATH%" - verifying SHA-256...
    call :calc_sha256 "%FINAL_PATH%" CUR_SHA
    if /I "!CUR_SHA!"=="%EXPECTED_SHA%" (
        echo.
        echo OK! File already downloaded and verified:
        echo   %FINAL_PATH%
        echo   SHA-256: !CUR_SHA!
        rmdir /s /q "%STAGE_DIR%" >nul 2>&1
        pause
        exit /b 0
    ) else (
        echo Existing file SHA-256 mismatch - re-downloading cleanly.
        del /f /q "%FINAL_PATH%" >nul 2>&1
    )
)

echo Target file : %FILENAME% (%TOTAL_PARTS% parts)
echo.

set "COPY_LIST="
for /L %%I in (1,1,%TOTAL_PARTS%) do (
    for /f "tokens=1,2,3 delims=|" %%A in ("!PART_SPEC_%%I!") do (
        set "PNAME=%%A"
        set "PSIZE=%%B"
        set "PSHA=%%C"
    )
    set "PPATH=%STAGE_DIR%\!PNAME!"
    set "PURL=%BASE_URL%/!PNAME!"
    set "VERIFIED=0"

    REM Check if already downloaded & verified on disk (resume support)
    if exist "!PPATH!" (
        echo [%%I/%TOTAL_PARTS%] Checking existing !PNAME!...
        call :calc_sha256 "!PPATH!" GOT_SHA
        if /I "!GOT_SHA!"=="!PSHA!" (
            echo [%%I/%TOTAL_PARTS%] !PNAME! already verified - skipping download.
            set "VERIFIED=1"
        )
    )

    if "!VERIFIED!"=="0" (
        for /L %%A in (1,1,3) do (
            if "!VERIFIED!"=="0" (
                echo [%%I/%TOTAL_PARTS%] Downloading !PNAME! ^(attempt %%A/3^)...
                "%CURL_BIN%" -fL --retry 5 --retry-delay 3 -C - --progress-bar -o "!PPATH!" "!PURL!"
                if not errorlevel 1 (
                    echo [%%I/%TOTAL_PARTS%] Verifying !PNAME! SHA-256...
                    call :calc_sha256 "!PPATH!" GOT_SHA
                    if /I "!GOT_SHA!"=="!PSHA!" (
                        set "VERIFIED=1"
                    ) else (
                        echo WARNING: !PNAME! SHA-256 mismatch - retrying fresh...
                        del /f /q "!PPATH!" >nul 2>&1
                    )
                ) else (
                    echo WARNING: Download failed for !PNAME! - retrying...
                    del /f /q "!PPATH!" >nul 2>&1
                )
            )
        )
    )

    if "!VERIFIED!"=="0" (
        echo ERROR: Failed to download verified part !PNAME! after 3 attempts.
        goto :fail
    )

    if defined COPY_LIST (
        set "COPY_LIST=!COPY_LIST!+"!PNAME!""
    ) else (
        set "COPY_LIST="!PNAME!""
    )
)

echo.
echo Joining %TOTAL_PARTS% parts into %FILENAME% (please wait)...
pushd "%STAGE_DIR%"
copy /b %COPY_LIST% "merged.zip" >nul
if errorlevel 1 (
    popd
    echo ERROR: Failed to join parts! Check free disk space in "%DEST_DIR%".
    goto :fail
)
popd

echo Verifying final joined archive SHA-256 (please wait)...
call :calc_sha256 "%STAGE_DIR%\merged.zip" FINAL_SHA
if /I not "%FINAL_SHA%"=="%EXPECTED_SHA%" (
    echo ERROR: Final SHA-256 mismatch!
    echo   Expected: %EXPECTED_SHA%
    echo   Got     : %FINAL_SHA%
    goto :fail
)

move /y "%STAGE_DIR%\merged.zip" "%FINAL_PATH%" >nul
if errorlevel 1 (
    echo ERROR: Failed to move verified file to "%FINAL_PATH%".
    goto :fail
)

if "%KEEP_PARTS%"=="0" (
    rmdir /s /q "%STAGE_DIR%" >nul 2>&1
)

echo.
echo ================================================================
echo   DOWNLOAD ^& MERGE COMPLETE ^(100%% VERIFIED^)!
echo ================================================================
echo   Saved to : %FINAL_PATH%
echo   SHA-256  : %FINAL_SHA%
echo ================================================================
echo   Mode 1 ^(TWRP^)    : Copy ZIP to phone -^> Install in OrangeFox/TWRP
echo   Mode 2 ^(Fastboot^): Extract ZIP ^(7-Zip/WinRAR^) -^> run clean_flash.bat
echo ================================================================
pause
exit /b 0

:calc_sha256
set "HASH_TMP="
set "LINE_NO=0"
for /f "usebackq delims=" %%H in (`certutil -hashfile "%~1" SHA256 2^>nul`) do (
    set /a LINE_NO+=1
    if "!LINE_NO!"=="2" set "HASH_TMP=%%H"
)
set "HASH_TMP=!HASH_TMP: =!"
set "%~2=!HASH_TMP!"
exit /b 0

:bad_manifest
echo ERROR: Invalid manifest.txt format.
goto :fail

:fail
echo.
echo ================================================================
echo   DOWNLOAD FAILED! See error message above.
echo ================================================================
pause
exit /b 1
