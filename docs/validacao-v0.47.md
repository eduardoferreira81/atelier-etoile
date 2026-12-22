# Validação 0.47

Cinco texturas de roupas usam recortes com posição explícita no quadro original de 1024 × 1536. Godot, web e a ferramenta de prévia recompõem a posição. IDs, cores e dados de progresso permanecem iguais.

## Evidências

- `python3 tools/check_sprite_frames.py` verifica a imagem recomposta sobre preto e branco por hashes dos originais.
- A soma teórica de texturas RGBA diminuiu 22,99 MiB para os cinco arquivos. Algumas peças são mutuamente exclusivas, portanto a economia de uma montagem depende das peças carregadas.
- A suíte Godot completa, 34 testes do servidor, integração HTTP e testes web passaram.
- A posição foi conferida em Godot, web e prévia CPU.

A memória real da GPU, o desempenho e a qualidade em Android físico continuam pendentes. Nenhuma compra real ou publicação foi realizada.
