@echo off
chcp 936 >nul
cd /d "%~dp0"

rem ------------------------------------------------------------------
rem 模型聚合服务 ModelHub：一张卡上的生图 / 图片编辑 / 配音 / 文本生成，
rem 统一成一套 /v1/*。默认 GPU 2、端口 8790。
rem
rem   run_modelhub.bat                  默认：GPU 2、端口 8790
rem   run_modelhub.bat --gpu 3          换一张卡（只占这一张）
rem   run_modelhub.bat --port 8791      换端口
rem   run_modelhub.bat --runtime D:\mh  换运行目录（日志 / 临时配置）
rem
rem 生图 / 图片编辑用的 ComfyUI 由本服务自己托管（用到才拉起，钉在指定卡上），
rem 不需要另外起 ComfyUI。
rem 剧本台或桌面的「启动ModelHub.bat」都会转到这里。
rem ------------------------------------------------------------------

set "PY="

for %%P in (
    "%USERPROFILE%\miniconda3\python.exe"
    "%USERPROFILE%\anaconda3\python.exe"
    "%USERPROFILE%\AppData\Local\miniconda3\python.exe"
    "%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
    "%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
    "C:\ProgramData\miniconda3\python.exe"
    "C:\ProgramData\anaconda3\python.exe"
) do (
    if exist %%P set "PY=%%~P"
)

if not defined PY (
    where py >nul 2>nul
    if not errorlevel 1 set "PY=py"
)

if not defined PY (
    echo 没找到 Python。
    echo 请安装 Miniconda（https://docs.conda.io/en/latest/miniconda.html），
    echo 或者把本文件里  set "PY=..."  的改成你的 python.exe 完整路径。
    echo.
    pause
    exit /b 1
)

rem 已经在跑就先停掉再起：实现在子进程里，光杀父进程会残留显存
set "PORT=8790"
:kh_parse
if "%~1"=="" goto kh_ready
if /i "%~1"=="--port" goto kh_take
shift
goto kh_parse
:kh_take
set "PORT=%~2"
shift
shift
goto kh_parse
:kh_ready
call "%~dp0scripts\kill-port.bat" %PORT%
if errorlevel 1 (
    echo 端口 %PORT% 停不下来，请先手动处理再试。
    echo.
    pause
    exit /b 1
)

echo 使用解释器: %PY%
echo.
"%PY%" -m modelhub serve %*

echo.
echo 模型服务已退出。若有模型仍在显存里，重启一次即可完全卸载。
pause
