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
        return;
    }

    canalPendente = dados.channel_id;
    primeiroCliqueEm = agora;
    // Discord updates its local voice UI optimistically before the gateway frame is sent.
    // Send a leave state instead of dropping the frame so that optimistic join is rolled back.
    return { ...dados, channel_id: null };
});
