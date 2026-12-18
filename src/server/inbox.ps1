param([Parameter(Mandatory)][string]$Address)
$ErrorActionPreference = 'Stop'
if ($Address -notmatch '^[a-z0-9][a-z0-9._-]{0,47}@example\.test$') { throw 'Use an @example.test address' }
Add-Type -AssemblyName System.Windows.Forms
$pin = $Address | dotnet (Join-Path $PSScriptRoot 'bin/Debug/net8.0/Miudoo.dll') mailbox
if ($LASTEXITCODE -or !$pin) { throw 'Request a new code in the test app.' }
[void][System.Windows.Forms.MessageBox]::Show($pin, 'Miudoo - Caixa de teste')
Remove-Variable pin
