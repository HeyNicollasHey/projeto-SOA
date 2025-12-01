@echo off
echo ====================================
echo    CONFIGURACAO DE MONITORAMENTO
echo ====================================

echo.
echo 1. Verificando servicos de monitoramento...
docker ps --filter "name=prometheus" --format "table {{.Names}}\t{{.Status}}"
docker ps --filter "name=grafana" --format "table {{.Names}}\t{{.Status}}"

echo.
echo 2. Configurando Grafana...
powershell -ExecutionPolicy Bypass -File scripts/setup-grafana.ps1

echo 2b. Importando dashboard para Grafana...
powershell -ExecutionPolicy Bypass -File scripts/import-dashboard.ps1

echo.
echo 3. Verificando metricas no Prometheus...
powershell -ExecutionPolicy Bypass -File scripts/check-prometheus.ps1

echo.
echo 4. URLs de Monitoramento:
echo.
echo Prometheus:  http://localhost:9090
echo Grafana:     http://localhost:3000
echo    Usuario:     admin
echo    Senha:       admin
echo.
echo Dashboard:   http://localhost:3000/d/soa-monitoring
echo.

echo 5. Testando consultas Prometheus...
echo.
echo "Consultas exemplo:"
echo "  requests_total"
echo "  rate(requests_total[5m])"
echo "  up{job='api-gateway'}"
echo "  user_registrations_total"
echo.

echo Configuracao de monitoramento concluida!
pause
