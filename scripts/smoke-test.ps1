# Vérification HTTP réelle, avec attente du démarrage de Spring Boot.
$ErrorActionPreference = 'Stop'
$port = if ($env:HOST_PORT) { $env:HOST_PORT } else { '8585' }
$base = "http://127.0.0.1:$port"
$checks = @(
    @{ Path = '/';             Expected = '^Hello from' },
    @{ Path = '/user';         Expected = '^Users$' },
    @{ Path = '/presentation'; Expected = '^presentation$' }
)
for ($i = 1; $i -le 30; $i++) {
    try {
        foreach ($check in $checks) {
            $response = Invoke-WebRequest -Uri ($base + $check.Path) -UseBasicParsing -TimeoutSec 5
            if ($response.StatusCode -ne 200 -or $response.Content -notmatch $check.Expected) {
                throw "Reponse inattendue : $($check.Path)"
            }
        }
        Write-Host "OK : les trois routes HTTP repondent correctement sur $base."
        exit 0
    }
    catch {
        Write-Host "Tentative $i/30 : $($_.Exception.Message)"
        if ($i -lt 30) { Start-Sleep -Seconds 2 }
    }
}
Write-Error "Le test HTTP a echoue. Verifier le conteneur et les logs."
exit 1
