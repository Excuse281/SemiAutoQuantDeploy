@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

rem ============ 可配置参数 ============
set "CONDA_URL=https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe"
set "CONDA_INSTALLER=Miniconda3-latest-Windows-x86_64.exe"
set "CONDA_ROOT=%USERPROFILE%\Miniconda3"
set "ENV_NAME=PA_Agent"
set "PY_VER=3.11.13"
set "ZIP_NAME=PA_Agent.zip"
rem ====================================

echo ==========================================
echo   配置 %ENV_NAME% 环境 (Python %PY_VER%)
echo ==========================================

rem ---- 1. 下载 Miniconda 安装包 ----
if not exist "%CONDA_ROOT%\Scripts\conda.exe" (
    if not exist "%~dp0%CONDA_INSTALLER%" (
        echo.
        echo [1/6] 正在下载 Miniconda ...
        powershell -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%CONDA_URL%' -OutFile '%~dp0%CONDA_INSTALLER%' -UseBasicParsing"
    ) else (
        echo.
        echo [1/6] 已检测到安装包，跳过下载。
    )

    rem ---- 2. 静默安装 Miniconda ----
    echo [2/6] 正在静默安装 Miniconda 到 %CONDA_ROOT% ...
    start /wait "" "%~dp0%CONDA_INSTALLER%" /InstallationType=JustMe /RegisterPython=0 /AddToPath=0 /S /D=%CONDA_ROOT%
) else (
    echo.
    echo [1/6][2/6] 已检测到 Miniconda，跳过下载与安装。
)

rem ---- 3. 创建 conda 环境 ----
echo.
echo [3/6] 正在创建 conda 环境 %ENV_NAME% (Python %PY_VER%) ...
"%CONDA_ROOT%\Scripts\conda.exe" create -n %ENV_NAME% python=%PY_VER% -y

rem ---- 定位项目目录（兼容 PA_Agent 与 PA_Agent-main 两种命名） ----
set "PROJ_DIR=%~dp0PA_Agent"
if not exist "%PROJ_DIR%\" set "PROJ_DIR=%~dp0PA_Agent-main"
if not exist "%PROJ_DIR%\" (
    echo       [错误] 未找到 PA_Agent 项目文件夹，请先运行脚本一下载并解压！
    pause
    exit /b 1
)
echo       项目目录: %PROJ_DIR%

rem ---- 5. 安装依赖（直接调用环境内的 python，无需手动 activate） ----
echo.
echo [5/6] 正在安装依赖 ...
cd /d "%PROJ_DIR%"
"%CONDA_ROOT%\envs\%ENV_NAME%\python.exe" -m pip install --upgrade pip
"%CONDA_ROOT%\envs\%ENV_NAME%\python.exe" -m pip install -e .
"%CONDA_ROOT%\envs\%ENV_NAME%\python.exe" -m pip install tvDatafeed

rem ---- 6. 生成 StartServer.bat ----
echo.
echo [6/6] 正在生成 StartServer.bat ...
(
echo @echo off
echo cd /d "%%~dp0"
echo call "%CONDA_ROOT%\Scripts\activate.bat" %ENV_NAME%
echo python -m pa_agent.main
echo pause
) > "%PROJ_DIR%\StartServer.bat"

rem ---- 让今后的终端也能直接用 conda 命令 ----
"%CONDA_ROOT%\Scripts\conda.exe" init cmd.exe >nul 2>&1

echo.
echo ==========================================
echo   %ENV_NAME% 环境配置完成！
echo   启动方式: 进入项目文件夹双击 StartServer.bat
echo ==========================================
pause