param([switch]$InstallOnly, [switch]$ImportOnly)
$ErrorActionPreference = 'Stop'
$phoenix = Join-Path $env:LOCALAPPDATA 'DiscordPhoenix\app'
$plugins = Join-Path $env:LOCALAPPDATA 'DiscordPhoenix\sunbird\plugins'
if (!(Test-Path "$phoenix\Discord.exe") -or !(Test-Path "$env:LOCALAPPDATA\Sunbird\sunbird.exe")) { throw 'Instale Phoenix e Sunbird primeiro.' }
New-Item -ItemType Directory -Path $plugins -Force | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot\golivebypass.js" -Destination $plugins -Force
$installed = Join-Path $env:LOCALAPPDATA 'GoLiveBypass-Sunbird'
if ($PSScriptRoot -ne $installed) {
    New-Item -ItemType Directory -Path $installed -Force | Out-Null
    foreach ($file in 'Install-GoLivePhoenix.ps1','Start-GoLivePhoenix.ps1','golivebypass.js') {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $installed -Force
    }
}
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'GoLive Phoenix - Importar perfil.lnk'))
$shortcut.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$shortcut.Arguments = '-NoProfile -STA -ExecutionPolicy Bypass -File "{0}\Install-GoLivePhoenix.ps1" -ImportOnly' -f $installed
$shortcut.Save()
if ($InstallOnly) { return }
if (!$ImportOnly) {
    Start-Process 'https://account.protonvpn.com/downloads'
    Write-Host 'Entre na Proton no navegador. Em Downloads > WireGuard configuration, escolha Windows e baixe o arquivo .conf.'
    [void](Read-Host 'Depois do download, pressione Enter')
}
Add-Type -AssemblyName System.Windows.Forms
$dialog = New-Object Windows.Forms.OpenFileDialog
$dialog.Filter = 'Perfil WireGuard (*.conf)|*.conf'
try {
    if ($dialog.ShowDialog() -ne 'OK') { return }
    $lines = [IO.File]::ReadAllLines($dialog.FileName)
} finally { $dialog.Dispose() }
$section = ''
$fields = @{Interface=[ordered]@{};Peer=[ordered]@{}}
$keys = @{Interface=@('Address','PrivateKey','MTU');Peer=@('PublicKey','PresharedKey','Endpoint','AllowedIPs','PersistentKeepalive')}
$seen = @{}
foreach ($line in $lines) {
    $s=$line.Trim()
    if (!$s -or $s.StartsWith('#')) { continue }
    if ($s -match '^\[(Interface|Peer)\]$') {
        $section=$Matches[1]
        if ($seen[$section]) { throw 'Escolha um perfil Proton com um unico servidor.' }
        $seen[$section]=$true
        continue
    }
    if (!$section -or $s -notmatch '^([a-z]+)\s*=\s*(.+)$') { throw 'Perfil WireGuard invalido.' }
    $key=$Matches[1]
    $value=$Matches[2].Trim()
    if ($keys[$section] -notcontains $key) { continue }
    if ($value -notmatch '^[a-z0-9+/=.:, \[\]-]+$') { throw 'Valor invalido no perfil.' }
    $fields[$section][$key]=$value
}
foreach ($key in 'PrivateKey','Address') { if (!$fields.Interface[$key]) { throw "Campo ausente: $key" } }
foreach ($key in 'PublicKey','Endpoint','AllowedIPs') { if (!$fields.Peer[$key]) { throw "Campo ausente: $key" } }
$content=@(foreach ($name in 'Interface','Peer') {
    "[$name]"
    foreach ($key in $fields[$name].Keys) { "$key = $($fields[$name][$key])" }
})
if ($phoenix -match '[,;\r\n]') { throw 'Caminho do Phoenix incompativel com WireSock.' }
$apps=@('Discord.exe','DiscordDevelopment.exe','discord_media.exe') | ForEach-Object { Join-Path $phoenix $_ }
$legacyDir=Join-Path $env:LOCALAPPDATA 'GoLiveBypass\plugin-vpn'
$legacy=Join-Path $legacyDir 'wiresock-discord.conf'
$service=Get-CimInstance Win32_Service -Filter "Name='wiresock-client-service'"
$sdk=Join-Path $env:ProgramW6432 'WireSock Secure Connect\sdk\wiresock-client.exe'
$expected='"{0}" service -config "{1}" -log-level info -network-lock disabled' -f $sdk,$legacy
if ($service -and $service.PathName -eq $expected -and (Test-Path $legacy)) {
    Write-Host 'O perfil atual e compartilhado. A renovacao troca o servidor VPN para todos os aplicativos desse perfil.'
    if ((Read-Host 'Aplicar agora? Digite SIM') -ne 'SIM') { return }
    $match=[regex]::Match([IO.File]::ReadAllText($legacy),'(?im)^\s*#@ws:\s*AllowedApps\s*=\s*([^\r\n]+)')
    if (!$match.Success) { throw 'Perfil existente sem filtro de aplicativos.' }
    $apps=@($match.Groups[1].Value.Split(',') | ForEach-Object {$_.Trim()}) + $apps
    $content += '#@ws:AllowedApps = ' + (($apps | Select-Object -Unique) -join ', ')
    $tmp=Join-Path $legacyDir ([guid]::NewGuid().ToString()+'.tmp')
    $bak=$tmp+'.bak'
    $pending=Join-Path $legacyDir '.phoenix-reload-pending'
    try {
        [IO.File]::WriteAllLines($tmp,[string[]]$content,(New-Object Text.UTF8Encoding($false)))
        [IO.File]::WriteAllText($pending,'reload')
        [IO.File]::Replace($tmp,$legacy,$bak)
        try { & "$PSScriptRoot\Start-GoLivePhoenix.ps1" -ApplyOnly }
        catch { [IO.File]::Copy($bak,$legacy,$true); [IO.File]::WriteAllText($pending,'reload'); throw }
    } finally { [IO.File]::Delete($tmp); [IO.File]::Delete($bak) }
} else {
    if ($service -and $service.State -eq 'Running') { throw 'Ja existe outro tunel WireSock ativo. Desconecte-o antes de continuar.' }
    $root=Join-Path $env:ProgramW6432 'WireSock Secure Connect'
    function Find-Client { Get-ChildItem -LiteralPath $root -Filter wiresock-connect-cli.exe -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName }
    $cli=Find-Client
    if (!$cli) {
        & winget.exe install --id NTKERNEL.WireSockVPNClient --exact --source winget --accept-source-agreements --accept-package-agreements
        $cli=Find-Client
        if (!$cli) { throw 'WireSock Secure Connect nao foi localizado apos a instalacao.' }
    }
    $content += '#@ws:AllowedApps = ' + ($apps -join ', ')
    $name='Phoenix-'+[guid]::NewGuid().ToString('N').Substring(0,8)
    $tmp=Join-Path $env:TEMP ($name+'.conf')
    try {
        [IO.File]::WriteAllLines($tmp,[string[]]$content,(New-Object Text.UTF8Encoding($false)))
        & $cli import $tmp
        if ($LASTEXITCODE) { throw 'O WireSock recusou a importacao.' }
    } finally { [IO.File]::Delete($tmp) }
    & $cli connect $name -network-lock disabled -exit
    if ($LASTEXITCODE) { throw "Falha ao conectar. O perfil $name pode ser selecionado no WireSock." }
}
Write-Host 'Perfil aplicado. No Sunbird, abra Plugins > Reload All.'
