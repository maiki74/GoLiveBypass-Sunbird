param([switch]$ApplyOnly)

$ErrorActionPreference = 'Stop'
$serviceName = 'wiresock-client-service'
$vpnDir = Join-Path $env:LOCALAPPDATA 'GoLiveBypass\plugin-vpn'
$profile = Join-Path $vpnDir 'wiresock-discord.conf'
$pending = Join-Path $vpnDir '.phoenix-reload-pending'
$phoenixDir = Join-Path $env:LOCALAPPDATA 'DiscordPhoenix\app'
$launcher = Join-Path $env:LOCALAPPDATA 'Sunbird\sunbird.exe'
$sdkRoot = [Environment]::GetEnvironmentVariable('ProgramW6432')
if (-not $sdkRoot) { $sdkRoot = $env:ProgramFiles }
$sdk = Join-Path $sdkRoot 'WireSock Secure Connect\sdk\wiresock-client.exe'
$expectedImage = '"{0}" service -config "{1}" -log-level info -network-lock disabled' -f $sdk, $profile

function Get-OwnedService {
    $service = Get-CimInstance -ClassName Win32_Service -Filter "Name='wiresock-client-service'"
    if (-not $service -or $service.PathName -ine $expectedImage) {
        throw 'O servico WireSock nao usa o perfil esperado do GoLiveBypass. Confira a VPN pelo painel original.'
    }
    return $service
}

function Apply-Service([bool]$mustReload) {
    # O processo elevado apenas controla o servico de nome fixo, apos reconferir seu ImagePath.
    $expectedText = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($expectedImage))
    $command = @'
$ErrorActionPreference = 'Stop'
try {
    $expected = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('__IMAGE__'))
    $serviceName = 'wiresock-client-service'
    $info = Get-CimInstance Win32_Service -Filter "Name='wiresock-client-service'"
    if (-not $info -or $info.PathName -ine $expected) { exit 20 }
    $service = Get-Service -Name $serviceName
    if ($service.Status -eq 'Running' -and __RELOAD__) {
        Stop-Service -Name $serviceName
        $service.WaitForStatus('Stopped', [TimeSpan]::FromSeconds(20))
    }
    $service.Refresh()
    if ($service.Status -eq 'Stopped') { Start-Service -Name $serviceName }
    $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(25))
    exit 0
} catch { exit 21 }
'@
    $flag = if ($mustReload) { '$true' } else { '$false' }
    $command = $command.Replace('__IMAGE__', $expectedText).Replace('__RELOAD__', $flag)
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
    $psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $argsList = @('-NoLogo', '-NoProfile', '-NonInteractive', '-EncodedCommand', $encoded)
    $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        & $psExe @argsList
        $code = $LASTEXITCODE
    } else {
        $p = Start-Process -FilePath $psExe -ArgumentList $argsList -Verb RunAs -WindowStyle Hidden -Wait -PassThru
        $code = $p.ExitCode
    }
    if ($code -eq 20) { throw 'Outro perfil assumiu o WireSock. Operacao cancelada.' }
    if ($code -ne 0) { throw "O Windows nao confirmou a ativacao do WireSock (codigo $code)." }
}

if (-not $ApplyOnly -and -not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw 'Sunbird nao encontrado.' }
$clients = @('Discord.exe', 'DiscordDevelopment.exe') | ForEach-Object { Join-Path $phoenixDir $_ }
if (-not ($clients | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })) { throw 'Discord Phoenix nao encontrado.' }
$paths = @($clients) + (Join-Path $phoenixDir 'discord_media.exe')
$mutex = New-Object Threading.Mutex($false, 'Local\GoLiveBypassPhoenixApply')
$locked = $false
try {
    try { $locked = $mutex.WaitOne([TimeSpan]::FromSeconds(60)) }
    catch [Threading.AbandonedMutexException] { $locked = $true }
    if (-not $locked) { throw 'Outra ativacao do GoLive esta em andamento.' }
    $service = Get-OwnedService
    $original = [IO.File]::ReadAllText($profile)
    $filterPattern = '(?im)^(?<prefix>[ \t]*#@ws:[ \t]*AllowedApps[ \t]*=[ \t]*)(?<apps>[^\r\n]*)'
    $rows = [regex]::Matches($original, $filterPattern)
    if ($rows.Count -ne 1) { throw 'O perfil precisa ter exatamente uma lista AllowedApps gerada pelo GoLiveBypass.' }
    $row = $rows[0]
    $allowed = @($row.Groups['apps'].Value.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($allowed.Count -eq 0) { throw 'A lista de aplicativos do GoLiveBypass esta vazia.' }
    $missing = @($paths | Where-Object { $allowed -notcontains $_ })
    if ($missing.Count) {
        $replacement = $row.Value.TrimEnd() + ', ' + ($missing -join ', ')
        $updated = $original.Substring(0, $row.Index) + $replacement + $original.Substring($row.Index + $row.Length)
        $staging = Join-Path $vpnDir ([Guid]::NewGuid().ToString('N') + '.tmp')
        try {
            [IO.File]::WriteAllText($staging, $updated, (New-Object Text.UTF8Encoding($false)))
            if ([IO.File]::ReadAllText($profile) -cne $original) { throw 'O perfil mudou durante a ativacao. Tente novamente.' }
            [IO.File]::WriteAllText($pending, 'reload')
            [IO.File]::Replace($staging, $profile, [System.Management.Automation.Language.NullString]::Value)
        } finally {
            if ([IO.File]::Exists($staging)) { [IO.File]::Delete($staging) }
        }
    }
    $reload = [IO.File]::Exists($pending)
    if (-not $reload -and $service.State -eq 'Running') {
        $worker = Get-CimInstance Win32_Process -Filter ("ProcessId=" + [uint32]$service.ProcessId)
        if ($worker -and $worker.CreationDate) {
            $reload = [IO.File]::GetLastWriteTimeUtc($profile) -gt $worker.CreationDate.ToUniversalTime()
        }
    }
    if ($reload -or $service.State -ne 'Running') {
        Apply-Service $reload
        if ((Get-OwnedService).State -ne 'Running') { throw 'O WireSock nao iniciou.' }
        if ([IO.File]::Exists($pending)) { [IO.File]::Delete($pending) }
    }
    $current = [regex]::Matches([IO.File]::ReadAllText($profile), $filterPattern)
    if ($current.Count -ne 1) { throw 'O GoLive trocou o perfil durante a ativacao. Tente novamente.' }
    $applied = @($current[0].Groups['apps'].Value.Split(',') | ForEach-Object { $_.Trim() })
    foreach ($exe in $paths) {
        if ($applied -notcontains $exe) { throw 'O GoLive alterou a lista durante a ativacao. Tente novamente.' }
    }
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
Write-Output 'WireSock ativo com o perfil GoLiveBypass e o filtro do Phoenix configurado.'
if (-not $ApplyOnly) { Start-Process -FilePath $launcher }
