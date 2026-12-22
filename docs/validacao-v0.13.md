# Atelier Étoile 0.13 · catálogo do provador

## Entregas

- O provador mostra até seis peças por página em duas linhas, com os indicadores de peça equipada e prévia separados.
- A demonstração web usa a mesma paginação de seis peças e identifica o estado dos cartões.
- IDs, moedas, inventário e formato de save permanecem inalterados. O perfil Android usa a versão 0.13.0, código 13.

## Validação

Godot 4.8 headless passou nos sete testes, incluindo abertura do provador na segunda página. Node 24 passou nos 20 testes do servidor. O build HTML e os testes web de lógica, paginação e saves passaram.

A medição de construção do provador em CPU registrou mediana de 6,5 ms, p95 de 11,3 ms e zero nós órfãos na última execução. Os tempos variam e não medem GPU.

A referência visual e a matriz de 13 áreas estão em [0.12](validacao-v0.12.md). A folha de conjuntos pode ser regenerada com `python3 tools/render_contact_sheet.py /tmp/conjuntos.png`, usando Pillow.

## Limites

O ambiente bloqueia sockets gráficos e o Chromium instalado não possui executável funcional. A interface em execução, gestos, GPU e desempenho Android ainda precisam de validação visual em um ambiente com tela. SDK e aparelho Android não estão disponíveis. A equivalência com Love Nikki continua sem comprovação. Nenhuma compra ou publicação foi realizada.
