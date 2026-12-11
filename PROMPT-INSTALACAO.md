# Prompt para instalar GoLiveBypass no Phoenix / Sunbird

Copie o prompt abaixo para o agente que pode operar este PC. Anexe ou indique a pasta que contém os auxiliares deste repositório.

```text
Instale e configure o GoLiveBypass para meu Discord Phoenix com Sunbird neste PC, usando os arquivos auxiliares da pasta GoLiveBypass-Sunbird.

Trabalhe até concluir e verificar. Primeiro inspecione o Windows, Phoenix, Sunbird, o plugin e os perfis WireSock existentes. Preserve configurações e plugins que não sejam deste projeto. Não instale Discord Stable nem Equicord. Não substitua um túnel ativo sem explicar o impacto e obter minha confirmação.

Use Install-GoLivePhoenix.ps1 para instalar o plugin, configurar o atalho de recuperação e importar o perfil quando necessário. O script precisa rodar no Windows PowerShell em modo STA para abrir o seletor de arquivo. Se o perfil WireSock do Phoenix já estiver válido, mantenha-o e não peça um perfil novo.

Se o login Proton ou o perfil VPN estiver ausente ou inválido, abra account.protonvpn.com no navegador padrão. Deixe que eu faça o login diretamente no site oficial. Ajude a navegar até Downloads > WireGuard configuration e baixe um perfil Windows quando eu autorizar o download. Não peça minha senha, código de autenticação ou arquivo .conf no chat. Depois do download, execute o assistente local e selecione o arquivo no seletor do Windows. Confirme antes de reiniciar qualquer túnel que também roteie outros aplicativos.

Verifique que o plugin golivebypass.js está em %LOCALAPPDATA%\DiscordPhoenix\sunbird\plugins, que Sunbird o lista como ativo, e que o serviço WireSock usa o perfil que inclui os executáveis Phoenix. Confirme a rota HTTPS. Não declare Go Live funcionando só por isso: peça para eu iniciar uma transmissão e verifique o resultado comigo.

Se um passo pedir interação minha, explique qual janela está aberta e espere. Não contorne prompts de login ou do Windows. No fim, informe o que instalou, o que verificou e o que ainda depende de uma transmissão real.
```

## Arquivos auxiliares

- `Install-GoLivePhoenix.ps1` instala o plugin no Sunbird, cria o atalho **GoLive Phoenix - Importar perfil** e configura/importa o túnel.
- `Start-GoLivePhoenix.ps1` aplica o filtro de processos Phoenix ao perfil GoLiveBypass existente.
- `golivebypass.js` fornece painel, preferência de região e consulta HTTPS no Sunbird.
- `Configurar Proton.cmd` inicia o assistente com um clique.

Autenticação exige a ação do titular da conta no site da Proton. O agente pode conduzir a navegação, mas credenciais e códigos devem ser digitados somente na página oficial.
