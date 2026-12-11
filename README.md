# GoLiveBypass para Phoenix / Sunbird

Adaptação local do GoLiveBypass para Discord Phoenix com Sunbird 0.8.1 ou mais recente. O plugin permite escolher a região da próxima transmissão e consultar o país de saída da conexão HTTPS do Phoenix.

## Instalar

1. No Sunbird, abra **Configurações → Plugins**.
2. Clique em **+ URL** e cole `https://raw.githubusercontent.com/maiki74/GoLiveBypass-Sunbird/main/golivebypass.js`.
3. Confirme a permissão **hooks** solicitada para interceptar o evento de início de transmissão.
4. Reinicie o Phoenix para carregar um arquivo recém instalado.

O comando `/golive` consulta o país de saída HTTPS. A página do plugin também tem **Escolher região da transmissão** e **Verificar país de saída**.

## Rota WireSock

`Start-GoLivePhoenix.ps1` acrescenta os executáveis do Phoenix à lista de aplicativos do perfil WireSock criado pelo instalador GoLiveBypass Fácil. Ele verifica se o serviço aponta para o perfil esperado, pede elevação apenas para iniciar/reiniciar o serviço e oferece `-ApplyOnly` para aplicar a configuração sem abrir o Phoenix.

Para aplicar manualmente no Windows PowerShell:

```powershell
.\Start-GoLivePhoenix.ps1
```

Use `-ApplyOnly` quando quiser atualizar a lista sem abrir o Phoenix:

```powershell
.\Start-GoLivePhoenix.ps1 -ApplyOnly
```

O perfil WireSock e os dados de login da ProtonVPN precisam existir pelo GoLiveBypass Fácil. O script não configura nem armazena credenciais da VPN.

## Limites conhecidos

O plugin define `preferred_region` no evento `STREAM_CREATE` e preserva a escolha automática como padrão. Ele não remove limitações da conta impostas pelo Discord. A consulta à Cloudflare verifica a saída HTTPS, não confirma a rota UDP da transmissão. Teste uma transmissão no Phoenix depois da instalação.

Licença: GPL-3.0. O GoLiveBypass original é de bezumiya e Equicord/Sunbird são projetos independentes.