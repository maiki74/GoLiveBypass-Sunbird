// @description GoLiveBypass Fácil para Phoenix. Escolha a região da transmissão e confira o país de saída HTTPS.
// @version 1.2.0
// @author GoLiveBypass Fácil (adaptação local)
// @platform windows
// @min-sunbird 0.8.1
// @permissions hooks

const chaveRegiao = "regiaoDeTransmissao";

function regiaoEscolhida() {
    const valor = phoenix.storage.get(chaveRegiao);
    return typeof valor === "string" && /^[a-z0-9-]{1,64}$/.test(valor) ? valor : null;
}

async function escolherRegiao() {
    let aviso = "";
    let regioes = [];
    try {
        const resposta = await phoenix.discord.get("/voice/regions");
        if (!resposta.ok) throw new Error();
        regioes = resposta.json().filter(regiao => regiao && !regiao.deprecated && !regiao.custom
            && typeof regiao.id === "string" && /^[a-z0-9-]{1,64}$/.test(regiao.id)
            && typeof regiao.name === "string");
    } catch {
        aviso = " O Discord não retornou a lista de regiões. Tente de novo após conectar.";
    }
    const atual = regiaoEscolhida();
    const botoes = [{ label: "Automática", id: null }, ...regioes.map(r => ({ label: r.name, id: r.id }))];
    const pagina = phoenix.ui.openPage({
        title: "Região da transmissão",
        sections: [
            { type: "text", text: "Preferência atual: " + (atual || "automática") + "." + aviso },
            ...botoes.map(opcao => ({
                type: "buttons",
                buttons: [{
                    label: opcao.label,
                    onPress() {
                        if (opcao.id) phoenix.storage.set(chaveRegiao, opcao.id);
                        else phoenix.storage.delete(chaveRegiao);
                        pagina.close();
                        phoenix.ui.toast("Região para a próxima transmissão: " + opcao.label + ".");
                    }
                }]
            }))
        ]
    });
}

// STREAM_CREATE já é enviado pelo Phoenix ao iniciar uma transmissão.
phoenix.gateway.onSend(18, dados => {
    const regiao = regiaoEscolhida();
    if (regiao && dados && typeof dados.channel_id === "string") {
        dados.preferred_region = regiao;
    }
});

async function consultarSaida() {
    try {
        const resposta = await phoenix.fetch("https://www.cloudflare.com/cdn-cgi/trace", {
            headers: { "Cache-Control": "no-cache" }
        });
        if (!resposta.ok) return "A consulta à Cloudflare falhou (HTTP " + resposta.status + ").";
        const local = /^loc=([A-Z]{2})\r?$/m.exec(resposta.text());
        if (!local || local[1] === "XX") return "A Cloudflare não identificou o país de saída.";
        return "País de saída da conexão HTTPS do Phoenix: " + local[1] + ".";
    } catch {
        return "Falha ao consultar a rota. Confira a conexão e tente novamente.";
    }
}

phoenix.settings.define({
    proton: {
        type: "button",
        title: "Configurar ou recuperar acesso à Proton",
        description: "Entrar na Proton pelo navegador e renovar o perfil do Phoenix.",
        onPress() {
            phoenix.ui.openPage({ title: "Recuperar acesso à Proton", sections: [
                { type: "text", text: "Abra Configurar Proton.cmd na pasta do pacote GoLiveBypass-Sunbird. O assistente abre o site da Proton, importa seu arquivo WireGuard e aplica a rota ao Phoenix." }
            ] });
        }
    },
    regiao: {
        type: "button",
        title: "Escolher região da transmissão",
        description: "Na opção automática, o Discord escolhe a região ao iniciar a transmissão.",
        onPress: escolherRegiao
    },
    verificarRota: {
        type: "button",
        title: "Verificar país de saída",
        description: "Consulta a Cloudflare pelo Phoenix e mostra o país aqui.",
        async onPress() {
            phoenix.ui.toast(await consultarSaida());
        }
    }
});

phoenix.commands.register({
    name: "golive",
    description: "Mostrar o país de saída HTTPS do Phoenix só para você.",
    async execute() {
        phoenix.ui.toast(await consultarSaida());
    }
});
