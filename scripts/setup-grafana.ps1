Write-Host "Configurando Grafana automaticamente..." -ForegroundColor Cyan

Write-Host "`n1. Aguardando Grafana ficar disponível..." -ForegroundColor Yellow

while ($true) {
    try {
        $health = Invoke-RestMethod -Uri "http://localhost:3000/api/health" -TimeoutSec 3 -ErrorAction Stop
        Write-Host "Grafana está respondendo!" -ForegroundColor Green
        break
    } catch {
        Write-Host "Grafana ainda não está pronto, aguardando..." -ForegroundColor DarkYellow
        Start-Sleep -Seconds 5
    }
}

Write-Host "`n2. Configurando datasource do Prometheus..." -ForegroundColor Yellow

try {
    $headers = @{
        "Content-Type" = "application/json"
        "Accept"       = "application/json"
    }

    $auth = "admin:admin"
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($auth)
    $base64 = [System.Convert]::ToBase64String($bytes)
    $headers.Authorization = "Basic $base64"

    $datasource = @{
        name      = "Prometheus"
        type      = "prometheus"
        access    = "proxy"
        url       = "http://prometheus:9090"
        isDefault = $true
        jsonData  = @{
            timeInterval  = "15s"
            queryTimeout  = "60s"
        }
    }

    $jsonBody = $datasource | ConvertTo-Json -Depth 6

    $response = Invoke-RestMethod `
        -Uri "http://localhost:3000/api/datasources" `
        -Method POST `
        -Headers $headers `
        -Body $jsonBody

    Write-Host "Datasource Prometheus configurado com sucesso! ID: $($response.datasource.id)" -ForegroundColor Green

} catch {
    if ($_.Exception.Response.StatusCode.Value__ -eq 409) {
        Write-Host "Datasource já existe, continuando..." -ForegroundColor Yellow
    } else {
        Write-Host "Erro ao configurar datasource: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n3. Importando dashboard padrão..." -ForegroundColor Yellow

$dashboardJson = @'
{
  "dashboard": {
    "id": null,
    "title": "SOA Architecture Monitoring",
    "tags": ["soa", "monitoring"],
    "timezone": "browser",
    "panels": [
      {
        "id": 1,
        "title": "HTTP Requests Total",
        "type": "stat",
        "targets": [
          {
            "expr": "sum(requests_total)",
            "legendFormat": "Total Requests",
            "refId": "A"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 0},
        "fieldConfig": {
          "defaults": {
            "color": {"mode": "palette-classic"},
            "unit": "short"
          }
        }
      },
      {
        "id": 2,
        "title": "Request Latency",
        "type": "timeseries",
        "targets": [
          {
            "expr": "rate(request_latency_seconds_sum[5m]) / rate(request_latency_seconds_count[5m])",
            "legendFormat": "Avg Latency",
            "refId": "A"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 0},
        "fieldConfig": {
          "defaults": {
            "unit": "s",
            "color": {"mode": "palette-classic"}
          }
        }
      },
      {
        "id": 3,
        "title": "User Registrations",
        "type": "stat",
        "targets": [
          {
            "expr": "user_registrations_total",
            "legendFormat": "Registrations",
            "refId": "A"
          }
        ],
        "gridPos": {"h": 8, "w": 8, "x": 0, "y": 8},
        "fieldConfig": {
          "defaults": {
            "color": {"mode": "palette-classic"}
          }
        }
      },
      {
        "id": 4,
        "title": "Post Creations",
        "type": "stat",
        "targets": [
          {
            "expr": "post_creations_total",
            "legendFormat": "Posts Created",
            "refId": "A"
          }
        ],
        "gridPos": {"h": 8, "w": 8, "x": 8, "y": 8},
        "fieldConfig": {
          "defaults": {
            "color": {"mode": "palette-classic"}
          }
        }
      },
      {
        "id": 5,
        "title": "Service Health",
        "type": "stat",
        "targets": [
          {
            "expr": "up{job=~\"api-gateway|usuarios-service|posts-service\"}",
            "legendFormat": "{{job}}",
            "refId": "A"
          }
        ],
        "gridPos": {"h": 8, "w": 8, "x": 16, "y": 8},
        "fieldConfig": {
          "defaults": {
            "color": {"mode": "thresholds"},
            "thresholds": {
              "steps": [
                {"color": "red", "value": null},
                {"color": "green", "value": 1}
              ]
            },
            "unit": "short"
          }
        }
      }
    ],
    "time": {"from": "now-1h", "to": "now"},
    "templating": {"list": []},
    "refresh": "10s",
    "schemaVersion": 35,
    "version": 1
  },
  "folderId": 0,
  "overwrite": true
}
'@

try {
    $obj = $dashboardJson | ConvertFrom-Json
    $json = $obj | ConvertTo-Json -Depth 10

    $response = Invoke-RestMethod `
        -Uri "http://localhost:3000/api/dashboards/db" `
        -Method POST `
        -Headers $headers `
        -Body $json

    Write-Host "Dashboard SOA Architecture importado com sucesso!" -ForegroundColor Green
    Write-Host "URL: http://localhost:3000$($response.url)" -ForegroundColor Cyan

} catch {
    Write-Host "Erro ao importar dashboard: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n4. Configuração completa!" -ForegroundColor Green
Write-Host "Acesse: http://localhost:3000" -ForegroundColor White
Write-Host "Usuário: admin | Senha: admin" -ForegroundColor Gray
