# GoLiveBypass para Discord Phoenix / Sunbird

Instalador para Windows que prepara o backend GoLiveBypass, instala o plugin Sunbird deste repositório e acrescenta o Phoenix à rota WireSock. A pessoa não precisa baixar WireSock nem GoLiveBypass Fácil manualmente.

## Requisitos

- Discord Phoenix instalado e aberto pelo Sunbird ao menos uma vez.
- Windows 10/11 x64 e conexão à internet.
- Conta ProtonVPN para configurar a VPN na primeira ativação. A senha e a sessão ficam no PC do usuário; nunca são incluídas no repositório.

## Instalação

1. Baixe **Code → Download ZIP** deste repositório e extraia a pasta.
2. Abra o PowerShell nessa pasta e rode:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-GoLivePhoenix.ps1
   ```

3. Se Discord Stable não estiver instalado, o instalador baixa o instalador oficial e verifica a assinatura antes de executá-lo. Discord Stable serve de host para a configuração Proton do GoLiveBypass Fácil.
4. O instalador baixa a versão publicada mais recente do GoLiveBypass Fácil, confere o SHA-256 do ZIP e instala o backend no Discord Stable. Na primeira configuração, abra as configurações do GoLiveBypass no Discord e conclua o login Proton; depois volte ao PowerShell e pressione Enter.
5. O script instala `golivebypass.js` na pasta do Sunbird e adiciona os executáveis do Phoenix ao filtro do WireSock.
6. No Sunbird, abra **Configurações → Sunbird → Plugins** e habilite **GoLiveBypass**. Reinicie o Phoenix se o plugin ainda não aparecer.

Nas próximas execuções, o script reutiliza o perfil WireSock já instalado e aplica a rota ao Phoenix sem refazer o login Proton.

## O que o plugin Sunbird faz

- Permite escolher a região preferida para a próxima transmissão; **Automática** continua sendo o padrão.
- Consulta a Cloudflare para mostrar o país de saída HTTPS do Phoenix.
- O backend GoLiveBypass/WireSock roteia os processos do Phoenix pelo perfil VPN. A consulta HTTPS não mede diretamente a rota UDP da transmissão.

O plugin pode ser instalado manualmente pelo link HTTPS em **Plugins → + URL**:

`https://raw.githubusercontent.com/maiki74/GoLiveBypass-Sunbird/main/golivebypass.js`

## Remoção

Desinstale o backend GoLiveBypass Fácil pelo instalador original. Apague `golivebypass.js` de `%LOCALAPPDATA%\DiscordPhoenix\sunbird\plugins` e reinicie o Sunbird. A remoção do backend pode também remover o WireSock que ele instalou.

Licença: GPL-3.0.
