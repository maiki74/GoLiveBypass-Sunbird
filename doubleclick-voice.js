// @description Exige dois cliques rápidos para entrar ou trocar de canal de voz.
// @version 1.1.0
// @author maiki74
// @platform windows
// @min-sunbird 0.8.1
// @permissions hooks

const intervaloDuploMs = 650;
let canalPendente = null;
let primeiroCliqueEm = 0;

phoenix.gateway.onSend(4, dados => {
    if (!dados) return;
    if (dados.channel_id === null) {
        canalPendente = null;
        primeiroCliqueEm = 0;
        return;
    }
    if (typeof dados.channel_id !== "string") return;

    const agora = Date.now();
    const tempoDesdePrimeiroClique = agora - primeiroCliqueEm;
    const cliqueConfirmado = dados.channel_id === canalPendente
        && tempoDesdePrimeiroClique >= 0
        && tempoDesdePrimeiroClique <= intervaloDuploMs;

    if (cliqueConfirmado) {
        canalPendente = null;
        primeiroCliqueEm = 0;
        return;
    }

    canalPendente = dados.channel_id;
    primeiroCliqueEm = agora;
    // Drop the join frame; channel_id:null would send a real leave request.
    return false;
});
