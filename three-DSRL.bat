@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

rem ============ 可配置参数 ============
set "CONDA_URL=https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe"
set "CONDA_INSTALLER=Miniconda3-latest-Windows-x86_64.exe"
set "CONDA_ROOT=%USERPROFILE%\Miniconda3"
set "ENV_NAME=DSRL"
set "PY_VER=3.11.13"
set "ZIP_NAME=DSRL.zip"
rem ====================================

echo ==========================================
echo   配置 %ENV_NAME% 环境 (Python %PY_VER%)
echo ==========================================

rem ---- 1. 若未安装 Miniconda 则先安装（若脚本二已装会自动跳过） ----
if not exist "%CONDA_ROOT%\Scripts\conda.exe" (
    if not exist "%~dp0%CONDA_INSTALLER%" (
        echo [1/5] 正在下载 Miniconda ...
        powershell -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%CONDA_URL%' -OutFile '%~dp0%CONDA_INSTALLER%' -UseBasicParsing"
    )
    echo [1/5] 正在静默安装 Miniconda ...
    start /wait "" "%~dp0%CONDA_INSTALLER%" /InstallationType=JustMe /RegisterPython=0 /AddToPath=0 /S /D=%CONDA_ROOT%
) else (
    echo [1/5] 已检测到 Miniconda，跳过。
)

rem ---- 2. 创建 conda 环境 ----
echo.
echo [2/5] 正在创建 conda 环境 %ENV_NAME% (Python %PY_VER%) ...
"%CONDA_ROOT%\Scripts\conda.exe" create -n %ENV_NAME% python=%PY_VER% -y

rem ---- 定位项目目录（兼容多种命名） ----
set "PROJ_DIR=%~dp0DSRL"
if not exist "%PROJ_DIR%\" set "PROJ_DIR=%~dp0DSRL-main"
if not exist "%PROJ_DIR%\" set "PROJ_DIR=%~dp0Detect_support_and_resistance_levels-main"
if not exist "%PROJ_DIR%\" (
    echo       [错误] 未找到 DSRL 项目文件夹，请先运行脚本一下载并解压！
    pause
    exit /b 1
)
echo       项目目录: %PROJ_DIR%

rem ---- 4. 安装 requirements.txt 依赖 ----
echo.
echo [4/5] 正在安装 requirements.txt 依赖 ...
cd /d "%PROJ_DIR%"
"%CONDA_ROOT%\envs\%ENV_NAME%\python.exe" -m pip install --upgrade pip
"%CONDA_ROOT%\envs\%ENV_NAME%\python.exe" -m pip install -r requirements.txt

rem ---- 5. 生成 StartServer.bat ----
echo.
echo [5/5] 正在生成 StartServer.bat ...
(
echo @echo off
echo cd /d "%%~dp0"
echo call "%CONDA_ROOT%\Scripts\activate.bat" %ENV_NAME%
echo python app.py --port 9880
echo pause
) > "%PROJ_DIR%\StartServer.bat"

echo.
echo ==========================================
echo   %ENV_NAME% 环境配置完成！
echo   启动方式: 进入项目文件夹双击 StartServer.bat
echo ==========================================
pause