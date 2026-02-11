@echo off
REM Touring Places WordPress Theme - Build Script (Windows)
REM This script builds the React app and packages the WordPress theme

echo ======================================
echo Touring Places Theme Builder
echo ======================================
echo.

REM Check if node_modules exists
if not exist "node_modules" (
    echo Installing dependencies...
    call npm install
    if errorlevel 1 (
        echo Failed to install dependencies
        pause
        exit /b 1
    )
)

REM Clean previous build
echo Cleaning previous build...
if exist "tpsa-theme\dist" (
    rmdir /s /q "tpsa-theme\dist"
)

REM Build the project
echo Building React application...
call npm run build

if errorlevel 1 (
    echo Build failed!
    pause
    exit /b 1
)

REM Verify build output
if not exist "tpsa-theme\dist" (
    echo Build directory not found!
    pause
    exit /b 1
)

echo Build completed successfully!
echo.

REM Ask if user wants to create a zip file
set /p createzip="Create a ZIP file for WordPress upload? (y/n): "

if /i "%createzip%"=="y" (
    echo Creating ZIP file...
    
    REM Remove old zip if exists
    if exist "tpsa-theme.zip" (
        del "tpsa-theme.zip"
    )
    
    REM Create zip using PowerShell
    powershell -Command "Compress-Archive -Path 'tpsa-theme\*' -DestinationPath 'tpsa-theme.zip' -Force"
    
    if exist "tpsa-theme.zip" (
        echo ZIP file created: tpsa-theme.zip
        for %%A in (tpsa-theme.zip) do echo Size: %%~zA bytes
    ) else (
        echo Failed to create ZIP file
        pause
        exit /b 1
    )
)

echo.
echo ======================================
echo Build process complete!
echo ======================================
echo.
echo Next steps:
echo 1. Upload tpsa-theme\ folder to wp-content\themes\
echo    OR upload tpsa-theme.zip via WordPress admin
echo 2. Activate the theme in WordPress
echo 3. Go to Settings -^> Permalinks and save
echo.
echo For detailed instructions, see DEPLOYMENT.md
echo.
pause
