@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 博客本地预览

where py >nul 2>nul
if %errorlevel%==0 (
    py -3 "%~dp0preview.py" %*
) else (
    python "%~dp0preview.py" %*
)

if errorlevel 1 (
    echo.
    echo 预览启动失败，请检查上方错误信息。
    pause
)
