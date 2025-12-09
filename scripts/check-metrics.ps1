Write-Host "Verificando metricas disponiveis..."
Write-Host ""

# -----------------------------
# 1. Métricas de serviços
# -----------------------------
Write-Host "1. Metricas de servicos:"

$response = Invoke-RestMethod "http://localhost:9090/api/v1/label/job/values"

Write-Host "Jobs monitorados:"
foreach ($job in $response.data) {
    Write-Host "  $job"
}

Write-Host ""

# -----------------------------
# 2. Métricas personalizadas
# -----------------------------
Write-Host "2. Metricas personalizadas:"

$metrics = @(
    "requests_total",
    "user_registrations_total",
    "post_creations_total",
    "request_latency_seconds_count"
)

foreach ($metric in $metrics) {
    Write-Host "Verificando $metric..."

    $resp = Invoke-RestMethod "http://localhost:9090/api/v1/query?query=$metric"

    if ($resp.data.result.Count -gt 0) {
        Write-Host "  $metric - OK"
    } else {
        Write-Host "  $metric - Nao encontrado"
    }
}

Write-Host ""

# -----------------------------
# 3. Health Checks (UP/DOWN)
# -----------------------------
Write-Host "3. Health checks do sistema:"

$health = Invoke-RestMethod "http://localhost:9090/api/v1/query?query=up"

Write-Host "Status dos servicos:"
foreach ($r in $health.data.result) {
    $job = $r.metric.job
    $instance = $r.metric.instance
    $value = $r.value[1]

    if ($value -eq "1") {
        $status = "UP"
    } else {
        $status = "DOWN"
    }

    Write-Host "  $status  $job ($instance)"
}

Write-Host ""
Write-Host "Verificacao de metricas concluida!"
