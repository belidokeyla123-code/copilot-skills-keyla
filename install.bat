@echo off
REM Instalador universal para GitHub Copilot Instructions
REM Funciona no Windows (cmd / PowerShell)

setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "SRC_INSTRUCTIONS=%SCRIPT_DIR%.github\copilot-instructions.md"
set "SRC_INSTRUCTIONS_DIR=%SCRIPT_DIR%.github\instructions"
set "SRC_SKILLS=%SCRIPT_DIR%skills"

echo.
echo ====================================
echo   GitHub Copilot Instructions Setup
echo   Windows Installer
echo ====================================
echo.

if "%1"=="--local" goto :install_local
if "%1"=="--global" goto :install_global
if "%1"=="--help" goto :help
if "%1"=="" goto :install_global

echo Argumento desconhecido: %1
goto :help

:install_local
set "TARGET_DIR=%2"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%CD%"

if not exist "%SRC_INSTRUCTIONS%" (
    echo [ERR] copilot-instructions.md nao encontrado
    exit /b 1
)

if not exist "%TARGET_DIR%\.github" mkdir "%TARGET_DIR%\.github"
copy /Y "%SRC_INSTRUCTIONS%" "%TARGET_DIR%\.github\copilot-instructions.md" >nul
echo [OK] Instalado: %TARGET_DIR%\.github\copilot-instructions.md

if exist "%SRC_INSTRUCTIONS_DIR%" (
    if not exist "%TARGET_DIR%\.github\instructions" mkdir "%TARGET_DIR%\.github\instructions"
    xcopy /E /I /Y "%SRC_INSTRUCTIONS_DIR%" "%TARGET_DIR%\.github\instructions\" >nul
    dir /B "%TARGET_DIR%\.github\instructions\*.md" 2>nul | find /c /v "" >nul
    echo [OK] Instrucoes instaladas
)

if exist "%SRC_SKILLS%" (
    if not exist "%TARGET_DIR%\.github\skills" mkdir "%TARGET_DIR%\.github\skills"
    xcopy /E /I /Y "%SRC_SKILLS%" "%TARGET_DIR%\.github\skills\" >nul
    echo [OK] Skills instaladas
)

goto :done

:install_global
set "CONFIG_DIR=%APPDATA%\Code\User"
if not exist "!CONFIG_DIR!" (
    echo [AVISO] VS Code config nao encontrado em !CONFIG_DIR!
    echo Instalando no diretorio atual...
    goto :install_local
)

if not exist "%SRC_INSTRUCTIONS%" (
    echo [ERR] copilot-instructions.md nao encontrado
    exit /b 1
)

copy /Y "%SRC_INSTRUCTIONS%" "!CONFIG_DIR!\copilot-instructions.md" >nul
echo [OK] Instalado globalmente: !CONFIG_DIR!\copilot-instructions.md
goto :done

:help
echo Uso: install.bat [--local ^<dir^> ^| --global]
echo   --local ^<dir^>   Instala no diretorio do projeto
echo   --global        Instala no VS Code global (padrao)
echo   --help          Mostra esta ajuda
exit /b 0

:done
echo.
echo [OK] Instalacao concluida!
echo Reinicie o VS Code para ativar as novas instrucoes.
echo O Copilot usara automaticamente estas regras nos seus projetos.
endlocal
