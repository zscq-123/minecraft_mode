@echo off
rem 凯尔迪亚：剑与魔法 一键启动（构建 + 安装模组 + 启动启动器）
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start_kaldea.ps1" %*
