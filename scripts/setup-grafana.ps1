$headers = @{
    'Content-Type' = 'application/json'
    'Accept' = 'application/json'
}

$auth = 'admin:admin'
$bytes = [System.Text.Encoding]::UTF8.GetBytes($auth)
$base64 = [System.Convert]::ToBase64String($bytes)
$headers.Authorization = 'Basic ' + $base64

$datasource = @{
    name = 'Prometheus'
    type = 'prometheus'
    access = 'proxy'
    url = 'http://prometheus:9090'
    isDefault = $true
    jsonData = @{
        timeInterval = '15s'
        queryTimeout = '60s'
    }
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri 'http://localhost:3000/api/datasources' -Method Post -Headers $headers -Body $datasource
    Write-Host "Datasource Prometheus configurado com sucesso! ID: $($response.datasource.id)" -ForegroundColor Green
} catch {
    Write-Host "Erro ao configurar datasource: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response.StatusCode.Value__ -eq 409) {
        Write-Host 'Datasource já existe, continuando...' -ForegroundColor Yellow
    }
}
