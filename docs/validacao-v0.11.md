# Atelier Étoile 0.11 · composição e competição

## Entregas

- Provador com ampliação, foco em rosto, cintura e calçados, arraste e controles de zoom.
- Inspeção de camadas com visibilidade temporária. As peças equipadas permanecem intactas.
- Tinturaria online com inventário, saldo e desbloqueios verificados pelo servidor. Reaplicar uma cor já liberada não cobra novamente.
- Competição preserva a maquiagem personalizada validada e as cores online das peças no envio, votação e resultados históricos. Os envios antigos continuam usando os padrões.
- A prévia da competição usa os dados online para tintura e evita misturar cores locais com o visual público.

## Validação

- Godot 4.8 headless, 7 testes aprovados. Última medição do provador em CPU com mediana de 4,4 ms, p95 de 9,5 ms e zero nós órfãos. Os tempos variam e não medem GPU.
- Node 24, 20 testes incluindo isolamento de tinturas, cobrança única, snapshots de competição e validação de maquiagem.
- A web continua offline. Build HTML e testes de lógica, saves, renderização e zoom aprovados.
- Android 0.11.0, código 11, preparado para exportação. SDK, dispositivos e credenciais Google Play não estão disponíveis neste ambiente.

## Pendências

A inspeção visual em GPU, o teste de gestos em aparelho e a comparação visual documentada com Love Nikki continuam pendentes. A qualidade equivalente ainda não foi comprovada. Nenhuma compra real ou publicação na loja foi realizada.
