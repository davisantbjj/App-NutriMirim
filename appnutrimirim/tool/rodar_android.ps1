param(
    [string]$Avd = 'Medium_Phone_API_37.0',
    [switch]$Verificar
)

$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot

try {
    $properties = @{}
    $propertiesPath = Join-Path $projectPath 'android/local.properties'
    if (Test-Path -LiteralPath $propertiesPath) {
        foreach ($line in Get-Content -LiteralPath $propertiesPath) {
            if ($line -match '^(flutter\.sdk|sdk\.dir)=(.*)$') {
                $properties[$Matches[1]] = $Matches[2].Replace('\\', '\').Replace('\:', ':')
            }
        }
    }

    # Prefere a versao com que este projeto foi validado neste computador.
    $flutterPath = Join-Path $env:TEMP 'nutrimirim-flutter-3.35.3/bin/flutter.bat'
    if (-not (Test-Path -LiteralPath $flutterPath) -and $properties['flutter.sdk']) {
        $flutterPath = Join-Path $properties['flutter.sdk'] 'bin/flutter.bat'
    }
    $androidSdk = $properties['sdk.dir']
    if (-not $androidSdk) { $androidSdk = Join-Path $env:LOCALAPPDATA 'Android/sdk' }
    $adbPath = Join-Path $androidSdk 'platform-tools/adb.exe'
    $emulatorPath = Join-Path $androidSdk 'emulator/emulator.exe'

    foreach ($toolPath in @($flutterPath, $adbPath, $emulatorPath)) {
        if (-not (Test-Path -LiteralPath $toolPath)) {
            throw "Ferramenta nao encontrada: $toolPath. Confira android/local.properties."
        }
    }
    $availableAvds = @(& $emulatorPath -list-avds)
    if ($LASTEXITCODE -ne 0 -or $Avd -notin $availableAvds) {
        throw "Emulador '$Avd' nao encontrado. Disponiveis: $($availableAvds -join ', ')"
    }
    Write-Host "Flutter: $flutterPath"
    Write-Host "Emulador: $Avd"
    if ($Verificar) {
        Write-Host 'Configuracao verificada.'
        exit 0
    }

    function Find-Emulator {
        foreach ($deviceLine in (& $adbPath devices)) {
            if ($deviceLine -match '^(emulator-\d+)\s+device\b') {
                $deviceId = $Matches[1]
                $deviceAvd = @(& $adbPath -s $deviceId emu avd name 2>$null)
                if ($Avd -in $deviceAvd) { return $deviceId }
            }
        }
    }

    $deviceId = Find-Emulator
    if (-not $deviceId) {
        # Evita abrir outra instancia enquanto um emulador ainda esta iniciando.
        $offlineDevices = @(& $adbPath devices | Select-String '^emulator-\d+\s+offline\b')
        if ($offlineDevices.Count -eq 0) {
            Write-Host 'Abrindo o emulador...'
            Start-Process -FilePath $emulatorPath -ArgumentList '-avd', $Avd, '-no-snapshot-load'
        }
    }

    Write-Host 'Aguardando o Android iniciar...'
    $deadline = (Get-Date).AddMinutes(3)
    do {
        $deviceId = Find-Emulator
        if ($deviceId) {
            $bootState = & $adbPath -s $deviceId shell getprop sys.boot_completed
            if ($LASTEXITCODE -eq 0 -and "$bootState".Trim() -eq '1') { break }
        }
        if ((Get-Date) -ge $deadline) {
            throw 'O Android nao iniciou em 3 minutos. Confira o emulador e tente novamente.'
        }
        Start-Sleep -Seconds 2
    } while ($true)

    Push-Location -LiteralPath $projectPath
    try {
        Write-Host 'Iniciando NutriMirim. Use r para atualizar, R para reiniciar e q para sair.'
        & $flutterPath run -d $deviceId
        $runExitCode = $LASTEXITCODE
    } finally {
        Pop-Location
    }
    exit $runExitCode
} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
