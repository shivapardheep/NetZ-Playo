param([switch]$Rebuild, [switch]$NoBrowser, [int]$Port = 8095)
$ErrorActionPreference = 'Stop'
$workspace = $PSScriptRoot
$platformDirectory = Join-Path $workspace 'platform'
$mobileDirectory = Join-Path $workspace 'netz-mobile-prototype'
$flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
$flutterExecutable = if ($flutterCommand) { $flutterCommand.Source } else { 'C:\Users\admin\develop\netz-flutter-sdk\bin\flutter.bat' }
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Install Node.js 22.17 or newer before running this launcher.' }
if ((-not (Test-Path (Join-Path $platformDirectory 'node_modules/pngjs'))) -or (-not (Test-Path (Join-Path $platformDirectory 'node_modules/pdfkit')))) {
    Push-Location $platformDirectory
    try { & npm.cmd ci --no-audit --no-fund; if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' } } finally { Pop-Location }
}
if ($Rebuild -or -not (Test-Path (Join-Path $mobileDirectory 'build/web/index.html'))) {
    if (-not (Test-Path $flutterExecutable)) { throw 'Flutter was not found. Install Flutter or update the SDK path in this launcher.' }
    Push-Location $mobileDirectory
    try {
        & $flutterExecutable pub get
        if ($LASTEXITCODE -ne 0) { throw 'Flutter dependency setup failed.' }
        & $flutterExecutable build web --release --base-href /app/ --no-web-resources-cdn
        if ($LASTEXITCODE -ne 0) { throw 'Flutter web build failed.' }
    } finally { Pop-Location }
}
$address = "http://localhost:$Port"
Add-Type -AssemblyName System.Net.Http
function Test-NetZServer {
    $handler = [System.Net.Http.HttpClientHandler]::new()
    $handler.UseProxy = $false
    $client = [System.Net.Http.HttpClient]::new($handler)
    $client.Timeout = [TimeSpan]::FromSeconds(3)
    try {
        $body = $client.GetStringAsync("http://127.0.0.1:$Port/api/health").GetAwaiter().GetResult()
        $health = $body | ConvertFrom-Json
        return $health.status -eq 'ok' -and $health.mode -eq 'local-development'
    } catch { return $false } finally { $client.Dispose() }
}
$running = $false
$running = Test-NetZServer
if (-not $running) {
    $nodeExecutable = (Get-Command node).Source
    $serverPath = Join-Path $platformDirectory 'server.mjs'
    $previousPort = $env:PORT
    try {
        $env:PORT = "$Port"
        $serverProcess = Start-Process -FilePath $nodeExecutable -ArgumentList @('"' + $serverPath + '"') -WorkingDirectory $platformDirectory -WindowStyle Hidden -RedirectStandardOutput (Join-Path $platformDirectory 'server.log') -RedirectStandardError (Join-Path $platformDirectory 'server-error.log') -PassThru
    } finally { $env:PORT = $previousPort }
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        $running = Test-NetZServer
        if ($running -or $serverProcess.HasExited) { break }
        Start-Sleep -Milliseconds 500
    }
}
if (-not $running) { throw 'Could not start Net Z. Check platform/server-error.log or choose a free -Port.' }
Write-Host "Website: $address"
Write-Host "Flutter app: $address/app/"
Write-Host "Administration: $address/admin"
Write-Host "Local account credentials: $(Join-Path $platformDirectory 'data/LOCAL_ACCOUNTS.txt')"
if (-not $NoBrowser) { Start-Process "$address/app/" }
