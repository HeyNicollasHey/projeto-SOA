# Credenciais do Grafana
$User = "admin"
$Password = "admin"
$headers = @{
    Authorization = ("Basic {0}" -f [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("$User`:$Password")))
    "Content-Type" = "application/json"
}

# Lendo o JSON do dashboard
$dashboardJson = Get-Content -Raw "grafana/provisioning/dashboards/soa-dashboard.json"

# Chamando API do Grafana
Invoke-RestMethod -Uri "http://localhost:3000/api/dashboards/db" -Method Post -Headers $headers -Body $dashboardJson
Write-Host "Dashboard importado com sucesso!"
