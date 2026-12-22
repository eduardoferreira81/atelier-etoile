# Atelier Étoile 0.40 · seleção legível no provador

Os cartões do provador usam uma coluna com miniatura, nome e estado maiores. As categorias têm botões mais altos. As miniaturas recortam a área transparente conforme limites calculados durante o desenvolvimento. O cache de regiões mantém até 128 entradas.

## Evidência visual

- [Seleção de blusas](visual/v0.40/wardrobe-variety.webp)
- [Categorias e peças separadas](visual/v0.40/wardrobe-separates.webp)

As imagens são reconstruções CPU da geometria Godot. A legibilidade em aparelho e o toque ainda precisam de inspeção física.

## Validação

- Godot 4.8 headless · 15 testes aprovados.
- Servidor · 32 testes aprovados.
- Web · build, navegação e save aprovados.
- CPU do provador · mediana 10,88 ms, p95 16,03 ms e zero nós órfãos nesta execução.
- Limites das miniaturas reproduzidos com `python3 tools/build_thumbnail_bounds.py --check`.
