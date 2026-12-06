@echo off
cd /d "%~dp0"
echo Adicionando academia.html...
git add academia.html
echo.
echo Fazendo commit...
git commit -m "Adiciona Academia Vegadlyra - agente local offline"
echo.
echo Enviando para o GitHub...
git push origin main
echo.
echo Se tudo correu bem, aceda a:
echo https://vegadlyra.github.io/integrarIA.github.io/academia.html
echo.
pause
