# Atelier Étoile 0.27 · posição da decoração

A casa permite mover a decoração selecionada por arraste ou setas e centralizá-la. A prévia só é gravada ao colocar a peça. Cada posição tem limites próprios para manter a decoração dentro do estúdio. Remover uma peça também remove sua posição.

O esquema Godot 8 preserva os IDs e saldos de saves anteriores. A posição participa da comparação e recuperação na nuvem. A web usa os mesmos limites normalizados.

## Validação

- Godot · dez testes aprovados, incluindo arraste simulado, limites, persistência e recuperação na nuvem.
- Servidor · 29 testes aprovados.
- Web · build e testes de posição, save e navegação aprovados.
- Conteúdo · 115 itens e 16 provas.

O arraste em toque real e a aparência final em GPU permanecem pendentes de validação em aparelho.
