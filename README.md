# GoLiveBypass para Phoenix / Sunbird

## Instalação com um agente

Abra [`PROMPT-INSTALACAO.md`](PROMPT-INSTALACAO.md), copie o prompt e peça a um agente com acesso a este PC para seguir o procedimento usando os arquivos deste repositório. O agente deve verificar primeiro se já existe um perfil Proton/WireSock válido e reutilizá-lo. Se o acesso Proton precisar ser renovado, você autentica no site oficial da Proton. Senha e códigos nunca vão para o chat.

## Instalação manual

No Windows x64 com Phoenix e Sunbird instalados, baixe o ZIP, extraia e abra **Configurar Proton.cmd**. O assistente instala o WireSock se necessário, abre a Proton no navegador e seleciona o arquivo de perfil WireGuard que você baixou. O seletor roda localmente. A troca de um perfil WireSock compartilhado reinicia o túnel e pode interromper conexões. [Guia de perfil WireGuard da Proton](https://protonvpn.com/support/wireguard-configurations)

O plugin aparece em **Sunbird → Plugins → Reload All**. No painel GoLiveBypass, a região pode ser escolhida e o país de saída HTTPS consultado. O comando `/golive` também consulta HTTPS. A consulta não confirma a rota de mídia de uma transmissão.

GPL-3.0. Créditos ao projeto GoLiveBypass de bezumiya.

## Plugin de dois cliques para voz

Instale `doubleclick-voice.js` no Sunbird em **Configurações → Sunbird → Plugins → + URL**:

`https://raw.githubusercontent.com/maiki74/GoLiveBypass-Sunbird/main/doubleclick-voice.js`

O primeiro pacote de entrada é descartado. Um segundo clique no mesmo canal em até 650 ms permite entrar ou trocar de canal. Sair de uma chamada continua com um clique. Como Sunbird 0.8.1 intercepta o pacote depois da atualização otimista da interface, Phoenix ainda pode mostrar uma entrada provisória no primeiro clique. Eliminar também esse estado visual exige a API nativa `ui.on-voice-join`, que ainda não está incluída nessa versão do Sunbird.
