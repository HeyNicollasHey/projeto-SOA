$response = Invoke-RestMethod "http://localhost:9090/api/v1/query?query=up"

if ($response.status -eq "success") {
    foreach ($r in $response.data.result) {
        $job = $r.metric.job
        $value = $r.value[1]
        $status = if ($value -eq "1") { "OK" } else { "ERROR" }

        Write-Host "${status} ${job}: ${value}"
    }
} else {
    Write-Host "Nenhuma métrica encontrada"
}
