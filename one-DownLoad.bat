@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ==========================================
echo   正在下载项目文件...
echo ==========================================

:: 定义下载链接和保存文件名
set "URL1=https://github.com/rosemarycox5334-debug/PA_Agent/archive/refs/heads/main.zip"
set "FILE1=PA_Agent.zip"

set "URL2=https://github.com/rosemarycox5334-debug/Detect_support_and_resistance_levels/archive/refs/heads/main.zip"
set "FILE2=DSRL.zip"

:: 下载第一个文件
echo.
echo [1/2] 正在下载 %FILE1% ...
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -Uri '%URL1%' -OutFile '%FILE1%' -UseBasicParsing; Write-Host '      ✔ 下载成功: %FILE1%' -ForegroundColor Green } catch { Write-Host \"      ✘ 下载失败: $_\" -ForegroundColor Red }"

:: 下载第二个文件
echo.
echo [2/2] 正在下载 %FILE2% ...
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -Uri '%URL2%' -OutFile '%FILE2%' -UseBasicParsing; Write-Host '      ✔ 下载成功: %FILE2%' -ForegroundColor Green } catch { Write-Host \"      ✘ 下载失败: $_\" -ForegroundColor Red }"

echo.
echo ==========================================
echo   全部任务完成！
echo ==========================================
pause