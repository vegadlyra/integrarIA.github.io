@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

echo.
echo ========================================
echo   Launcher da Academia Vegadlyra
echo ========================================
echo.

REM --- 1. Verificar Python ---
echo [1/6] A verificar Python...
where python >nul 2>nul
if errorlevel 1 (
    echo [FALTA] Python nao encontrado no PATH.
    echo         Instale em https://python.org
    goto fim
) else (
    echo [OK] Python encontrado
)

REM --- 2. Verificar Ollama instalado ---
echo [2/6] A verificar Ollama...
where ollama >nul 2>nul
if errorlevel 1 (
    echo [FALTA] Ollama nao encontrado.
    echo         Instale em https://ollama.com
    goto fim
) else (
    echo [OK] Ollama encontrado
)

REM --- 3. Verificar se Ollama esta a correr ---
echo [3/6] A verificar se o Ollama esta a correr...
curl -s http://127.0.0.1:11434/api/tags >nul 2>nul
if errorlevel 1 (
    echo [AVISO] Ollama nao parece estar a correr.
    echo         Inicie o Ollama e execute este launcher novamente.
    echo         (Pode rodar: ollama serve)
    goto fim
) else (
    echo [OK] Ollama esta a correr
)

REM --- 4. Verificar modelo qwen3.5:4b ---
echo [4/6] A verificar modelo qwen3.5:4b...
ollama list 2>nul | findstr /i "qwen3.5:4b" >nul
if errorlevel 1 (
    echo [AVISO] Modelo qwen3.5:4b nao encontrado.
    echo         A baixar modelo (pode demorar alguns minutos)...
    ollama pull qwen3.5:4b >nul 2>&1
    if errorlevel 1 (
        echo [FALHA] Nao foi possivel baixar o modelo.
        goto fim
    )
    echo [OK] Modelo qwen3.5:4b baixado
) else (
    echo [OK] Modelo qwen3.5:4b ja disponível
)

REM --- 5. Verificar porta 5000 ---
echo [5/6] A verificar porta 5000...
netstat -ano 2>nul | findstr ":5000" >nul
if errorlevel 1 (
    echo [OK] Porta 5000 livre
) else (
    echo [AVISO] Porta 5000 ja esta em uso.
    echo         Feche outra instancia da Academia e tente novamente.
    goto fim
)

REM --- 6. Lançar Academia ---
echo [6/6] A iniciar a Academia...
start "" /min python agente_local_rapido.py

REM Esperar ate a ponte responder (max 60 segundos)
set /a tentativas=0
:espera
if %tentativas% geq 30 goto timeout
timeout /t 2 >nul
curl -s http://127.0.0.1:5000/academia >nul 2>nul
if errorlevel 1 (
    set /a tentativas+=1
    goto espera
)

echo [OK] Academia esta a correr!
echo     Abrir browser em http://127.0.0.1:5000/academia
start "" http://127.0.0.1:5000/academia
goto fim

:timeout
echo [FALHA] A Academia nao respondeu a tempo (60s).

:fim
echo.
echo Pressione qualquer tecla para fechar...
pause >nul
