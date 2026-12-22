# Atelier Étoile 0.21 · roupas separadas

## Entregas

Quatro peças originais foram adicionadas ao catálogo com IDs novos, miniaturas e preços em moedas. A blusa de seda tem mangas e botões, as calças têm pernas largas, os shorts têm corte curto e as meias têm bordado. Todas usam camadas independentes e a mesma tela de composição no Godot e na web.

O catálogo contém 114 entradas, incluindo itens técnicos e variações. Os novos recursos são imagens geradas para o Atelier e ajustadas à geometria da personagem. A aparência precisa ser revisada em combinações adicionais.

## Evidência visual

- [Blusa e calças](visual/v0.21/tailored.webp)
- [Blusa, shorts e meias](visual/v0.21/shorts.webp)

São reconstruções CPU do compositor. Não substituem capturas do Godot com GPU ou de Android. A imagem de shorts permite examinar a sobreposição das meias. O renderizador de prévia aproxima os shaders.

```bash
python3 tools/render_contact_sheet.py /tmp/tailored.webp --look separates lilac goldshoes palace blouse_teal trousers_ivory
python3 tools/render_contact_sheet.py /tmp/shorts.webp --look separates lilac blueshoes palace blouse_teal shorts_sapphire stockings_sapphire
```

## Validação

- Conteúdo e localização · 114 itens e 16 provas validados.
- Godot · oito testes aprovados, incluindo compra e composição. CPU do provador nesta execução · mediana 20,7 ms, p95 36,8 ms, zero nós órfãos.
- Servidor · 25 testes aprovados, incluindo propriedade e posições.
- Web · build, save, composição e navegação aprovados.

A [revisão anterior](validacao-v0.20.md) descreve os comandos de validação integrada.

## Limites

A arte ainda exige revisão em outras combinações, especialmente mangas com acessórios de mão e meias com calçados. A equivalência artística com Love Nikki não foi demonstrada. O idioma inglês ainda tem pendências em textos dinâmicos e telas secundárias.
