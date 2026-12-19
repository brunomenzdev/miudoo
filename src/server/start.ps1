param([string]$Device = 'emulator-5580', [switch]$PairOnly, [switch]$Demo)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot)
$public = Join-Path $root '.scratch/astra-server/public.pem'
$adb = Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
if ($Device -notmatch '^emulator-\d+$' -or (& $adb -s $Device emu avd name | Select-Object -First 1) -notmatch '^Miudoo(Astra|Acceptance)\s*$') { throw 'Expected dedicated MiudooAstra or MiudooAcceptance emulator' }
if ((& $adb -s $Device shell getprop sys.boot_completed) -ne '1') { throw 'Wait for Android to finish booting before pairing.' }
if (!$PairOnly) {
    [void][System.IO.Directory]::CreateDirectory((Join-Path $root '.scratch'))
    dotnet build $PSScriptRoot
    if ($LASTEXITCODE) { throw 'Build failed' }
    $service = Start-Process -FilePath 'dotnet' -ArgumentList ('"' + (Join-Path $PSScriptRoot 'bin/Debug/net8.0/Miudoo.dll') + '"') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $root '.scratch/astra-service.log') -RedirectStandardError (Join-Path $root '.scratch/astra-error.log')
    $deadline = (Get-Date).AddSeconds(20)
    do {
        Start-Sleep -Milliseconds 300
        if ($service.HasExited -or (Get-Date) -gt $deadline) { throw 'Service failed to start. Check .scratch/astra-error.log.' }
    } until (Select-String -Path (Join-Path $root '.scratch/astra-service.log') -SimpleMatch 'service ready' -Quiet)
    Write-Output "Miudoo service PID $($service.Id)"
}
& $adb -s $Device reverse tcp:17843 tcp:17843
if ($LASTEXITCODE) { throw 'Port forwarding failed' }
& $adb -s $Device shell run-as br.com.miudoo.caderno mkdir -p no_backup
if ($LASTEXITCODE) { throw 'Install the debug APK and run again with -PairOnly' }
Get-Content -LiteralPath $public | & $adb -s $Device shell run-as br.com.miudoo.caderno tee no_backup/service.pem | Out-Null
if ($LASTEXITCODE) { throw 'Install the debug APK and run again with -PairOnly' }
Write-Output 'Paired. Reopen the app.'
if ($Demo) {
    python -B (Join-Path $PSScriptRoot 'demo.py')
    if ($LASTEXITCODE) { throw 'Demo setup failed' }
}
