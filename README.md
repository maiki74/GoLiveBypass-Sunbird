# GoLiveBypass para Phoenix / Sunbird

No Windows x64 com Phoenix e Sunbird instalados, [baixe o ZIP](https://github.com/maiki74/GoLiveBypass-Sunbird/archive/refs/heads/main.zip), extraia e abra **Configurar Proton.cmd**. Use esse mesmo arquivo para recuperar o acesso ou trocar de servidor.

O assistente abre a página oficial da Proton no navegador. Em **Downloads → WireGuard configuration**, escolha Windows, gere um perfil e baixe o arquivo .conf. Volte ao assistente e selecione esse arquivo. [Guia da Proton](https://protonvpn.com/support/wireguard-configurations)

Em uma instalação nova, o assistente instala o WireSock pelo WinGet, importa um perfil para os executáveis do Phoenix e conecta. Se encontrar o perfil compartilhado de versões anteriores, oferece renová-lo mantendo os aplicativos existentes. A troca reinicia esse túnel e pode interromper uma chamada. A conta e o servidor desse perfil passam a valer para os aplicativos que o compartilham.

O plugin aparece em **Sunbird → Plugins → Reload All**. Em **Abrir painel GoLiveBypass**, clique em **Abrir Proton no navegador**. Para importar o arquivo baixado, abra **GoLive Phoenix - Importar perfil** no menu Iniciar. O instalador do pacote cria esse atalho. O comando /golive consulta o país de saída HTTPS. Uma transmissão real é necessária para confirmar a rota de mídia.

GPL-3.0. Créditos ao projeto GoLiveBypass de bezumiya.
