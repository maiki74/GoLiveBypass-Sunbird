param()

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$repo = 'maiki74/GoLiveBypass-Facil'
$userAgent = 'GoLiveBypass-Sunbird-Installer'
$sunbird = Join-Path $env:LOCALAPPDATA 'Sunbird\sunbird.exe'
$phoenixDir = Join-Path $env:LOCALAPPDATA 'DiscordPhoenix\app'
$pluginDir = Join-Path $env:LOCALAPPDATA 'DiscordPhoenix\sunbird\plugins'
$pluginSource = Join-Path $PSScriptRoot 'golivebypass.js'
$routeHelper = Join-Path $PSScriptRoot 'Start-GoLivePhoenix.ps1'
$vpnDir = Join-Path $env:LOCALAPPDATA 'GoLiveBypass\plugin-vpn'
$profile = Join-Path $vpnDir 'wiresock-discord.conf'
$discordRoot = Join-Path $env:LOCALAPPDATA 'Discord'

function Write-Step([string]$message) {
    Write-Host "`n==> $message" -ForegroundColor Cyan
}

function Get-LatestBaseInstaller {
    $headers = @{ 'User-Agent' = $userAgent; 'Accept' = 'application/vnd.github+json' }
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers $headers
    $name = "GoLiveBypass-Facil-$($release.tag_name).zip"
    $assets = @($release.assets | Where-Object { $_.name -eq $name })
    if ($assets.Count -ne 1 -or $assets[0].digest -notmatch '^sha256:[a-f0-9]{64}$') {
        throw "A release $($release.tag_name) nao tem o ZIP com SHA-256 publicado."
    }

    $tempRoot = (Get-Item -LiteralPath ([IO.Path]::GetTempPath())).FullName.TrimEnd('\')
    $tempDir = Join-Path $tempRoot ('GoLivePhoenix-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempDir | Out-Null
    $zip = Join-Path $tempDir $name
    try {
        Write-Step "Baixando GoLiveBypass Facil $($release.tag_name)"
        Invoke-WebRequest -Uri $assets[0].browser_download_url -Headers @{ 'User-Agent' = $userAgent } -OutFile $zip -UseBasicParsing
        $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        $expected = $assets[0].digest.Substring(7).ToLowerInvariant()
        if ($actual -ne $expected) { throw 'SHA-256 do GoLiveBypass Facil nao confere.' }

        $extract = Join-Path $tempDir 'package'
        Expand-Archive -LiteralPath $zip -DestinationPath $extract
        $base = Join-Path $extract 'GoLiveBypass-Facil'
        if (-not (Test-Path -LiteralPath (Join-Path $base 'scripts\install.ps1'))) { $base = $extract }
        $installer = Join-Path $base 'scripts\install.ps1'
        $patcher = Join-Path $base 'scripts\patch.mjs'
        if (-not (Test-Path -LiteralPath $installer) -or -not (Test-Path -LiteralPath $patcher)) {
            throw 'O ZIP baixado nao contem os arquivos esperados do instalador.'
        }
        return @{ Temp = $tempDir; Installer = $installer }
    } catch {
        if (Test-Path -LiteralPath $tempDir) { Remove-Item -LiteralPath $tempDir -Recurse -Force }
        throw
    }
}

if (-not (Test-Path -LiteralPath $sunbird -PathType Leaf)) { throw 'Sunbird nao encontrado em %LOCALAPPDATA%\Sunbird. Instale Sunbird primeiro.' }
if (-not (Test-Path -LiteralPath (Join-Path $phoenixDir 'Discord.exe') -PathType Leaf)) { throw 'Discord Phoenix nao encontrado. Abra o Phoenix pelo Sunbird uma vez e tente novamente.' }
if (-not (Test-Path -LiteralPath $pluginSource -PathType Leaf)) { throw 'golivebypass.js precisa estar na mesma pasta do instalador.' }
if (-not (Test-Path -LiteralPath $routeHelper -PathType Leaf)) { throw 'Start-GoLivePhoenix.ps1 precisa estar na mesma pasta do instalador.' }

$service = Get-CimInstance Win32_Service -Filter "Name='wiresock-client-service'" -ErrorAction SilentlyContinue
$serviceReady = $false
if ($service -and (Test-Path -LiteralPath $profile -PathType Leaf)) {
    $serviceReady = $true
}

$tempPackage = $null
try {
    if (-not $serviceReady) {
        $discordExe = Join-Path $discordRoot 'Update.exe'
        if (-not (Test-Path -LiteralPath $discordExe -PathType Leaf)) {
            Write-Step 'Instalando Discord Stable, usado pelo assistente Proton do GoLiveBypass'
            $download = Join-Path $env:TEMP ('DiscordSetup-' + [guid]::NewGuid().ToString('N') + '.exe')
            try {
                Invoke-WebRequest -Uri 'https://discord.com/api/download?platform=win' -OutFile $download -UseBasicParsing
                $signature = Get-AuthenticodeSignature -LiteralPath $download
                if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Discord') {
                    throw 'O instalador baixado nao passou na verificacao de assinatura da Discord.'
                }
                Start-Process -FilePath $download -Wait
            } finally {
                if (Test-Path -LiteralPath $download) { Remove-Item -LiteralPath $download -Force }
            }
            $until = (Get-Date).AddMinutes(5)
            while (-not (Test-Path -LiteralPath $discordExe -PathType Leaf) -and (Get-Date) -lt $until) { Start-Sleep -Seconds 2 }
            if (-not (Test-Path -LiteralPath $discordExe -PathType Leaf)) { throw 'O instalador do Discord terminou sem instalar Discord Stable.' }
        }

        $tempPackage = Get-LatestBaseInstaller
        Write-Step 'Instalando o backend GoLiveBypass, que baixa WireSock ao ser ativado'
        $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $installArgs = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Clients Discord' -f $tempPackage.Installer
        $proc = Start-Process -FilePath $powershell -ArgumentList $installArgs -Wait -PassThru
        if ($proc.ExitCode -ne 0) { throw "O instalador GoLiveBypass terminou com codigo $($proc.ExitCode)." }

        Write-Host 'No Discord Stable, conclua o assistente GoLiveBypass e autentique sua conta Proton uma vez.' -ForegroundColor Yellow
        [void](Read-Host 'Quando o perfil VPN estiver ativo no GoLiveBypass, pressione Enter')
        $service = Get-CimInstance Win32_Service -Filter "Name='wiresock-client-service'" -ErrorAction SilentlyContinue
        if (-not $service -or -not (Test-Path -LiteralPath $profile -PathType Leaf)) {
            throw 'O perfil WireSock ainda nao apareceu. Ative a VPN no assistente GoLiveBypass e rode este instalador novamente.'
        }
    }

    Write-Step 'Instalando o plugin Sunbird'
    New-Item -ItemType Directory -Path $pluginDir -Force | Out-Null
    $pluginTarget = Join-Path $pluginDir 'golivebypass.js'
    $stage = Join-Path $pluginDir ([guid]::NewGuid().ToString('N') + '.tmp')
    try {
        Copy-Item -LiteralPath $pluginSource -Destination $stage -Force
        if (Test-Path -LiteralPath $pluginTarget -PathType Leaf) {
            $oldHash = (Get-FileHash -LiteralPath $pluginTarget -Algorithm SHA256).Hash
            $newHash = (Get-FileHash -LiteralPath $stage -Algorithm SHA256).Hash
            if ($oldHash -ne $newHash) {
                Copy-Item -LiteralPath $pluginTarget -Destination ($pluginTarget + '.bak') -Force
                Move-Item -LiteralPath $stage -Destination $pluginTarget -Force
            }
        } else {
            Move-Item -LiteralPath $stage -Destination $pluginTarget
        }
    } finally {
        if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Force }
    }

    Write-Step 'Aplicando a rota Phoenix no WireSock'
    & $routeHelper -ApplyOnly

    Write-Host "`nConcluido. Abra o Sunbird e habilite GoLiveBypass em Configuracoes > Sunbird > Plugins." -ForegroundColor Green
    Write-Host "Plugin instalado em: $pluginTarget"
} finally {
    if ($tempPackage -and (Test-Path -LiteralPath $tempPackage.Temp)) {
        Remove-Item -LiteralPath $tempPackage.Temp -Recurse -Force
    }
}
