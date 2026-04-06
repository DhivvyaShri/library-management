@echo off
REM Create directory structure for Library Management System

cd /d "c:\project div\library management"

echo Creating directories...
mkdir server\config 2>nul
mkdir server\routes 2>nul
mkdir server\middleware 2>nul
mkdir client\css 2>nul
mkdir client\js 2>nul

echo ✓ Directory structure created
echo.
echo Now run: npm install
