// @description Exige dois cliques rápidos para entrar ou trocar de canal de voz.
// @version 1.0.0
// @author maiki74
// @platform windows
// @min-sunbird 0.8.1
// @permissions hooks

const intervaloDuploMs = 650;
let canalPendente = null;
let primeiroCliqueEm = 0;

phoenix.gateway.onSend(4, dados => {
    if (!dados || typeof dados.channel_id !== "string") return;

    const agora = Date.now();
    const cliqueConfirmado = dados.channel_id === canalPendente
        && agora - primeiroCliqueEm <= intervaloDuploMs;

    if (cliqueConfirmado) {
        canalPendente = null;
        primeiroCliqueEm = 0;
        phoenix.ui.toast("Entrando no canal de voz.");
        return;
    }

    canalPendente = dados.channel_id;
    primeiroCliqueEm = agora;
    phoenix.ui.toast("Clique de novo no mesmo canal em até 0,65 s para entrar.");
    return false;
});
