# Atelier Étoile 0.16 · revisão visual do provador

## Resultado

O provador agora usa um palco vertical para a composição e seis cartões laterais por página. A figura respeita os limites do palco também em outras telas. A prévia continua separada da ação de vestir e os IDs, moedas e saves existentes permanecem intactos.

## Evidências

![Painel de prévias](visual/v0.16/painel.webp)

[Provador com inventário inicial](visual/v0.16/wardrobe.webp) · [Provador com catálogo simulado](visual/v0.16/wardrobe_catalog.webp) · [Loja](visual/v0.16/shop.webp) · [Oficina](visual/v0.16/workshop.webp) · [Arena](visual/v0.16/arena.webp) · [Resultado](visual/v0.16/arena_result.webp) · [Mapa](visual/v0.16/world.webp)

As imagens são reconstruções em CPU das posições e dos controles extraídos das cenas reais pelo Godot 4.8. Usam os recursos visuais do projeto. Fontes, sombras, shaders e desenhos personalizados são aproximados. O renderizador headless disponível retornou textura nula para a viewport. Portanto, estas imagens não são capturas do renderizador gráfico do Godot. O catálogo expandido foi simulado somente na memória do processo de revisão, sem modificar saves.

## Comparação visual

Referência consultada em 22/12/2026 · [Love Nikki na Google Play](https://play.google.com/store/apps/details?id=com.elex.nikkigp), imagens promocionais do provador. A comparação visual se limita ao material público exibido.

| Área | Observação e resultado |
| --- | --- |
| Figura | A referência destaca a personagem em um palco vertical. O Atelier passou a usar essa proporção e preserva a composição por camadas. |
| Peças | A referência mostra miniaturas em lista lateral. O Atelier agora apresenta seis cartões com nome, prévia e indicação de uso. |
| Categorias | A referência usa ícones compactos. O Atelier mantém navegação paginada abaixo do palco, com menos acesso simultâneo às categorias. |
| Acabamento | A referência promocional usa interface clara e detalhes finos. O Atelier mantém identidade roxa escura. Legibilidade, contraste e acabamento precisam de inspeção no renderizador gráfico. |
| Loja e oficina | As prévias mostram a hierarquia atual. A navegação e a apresentação ainda exigem revisão visual interativa. |
| Arena e resultado | As imagens mostram estados do fluxo local. A competição pública e a disputa entre aparelhos exigem validação com contas e servidor reais. |

A comparação não comprova equivalência visual ou funcional com Love Nikki.

## Reprodução

Na raiz do projeto, com Godot 4.8, Python e Pillow instalados:

```bash
XDG_DATA_HOME=/tmp/atelier-review-user godot --headless --script res://tools/export_visual_layout.gd -- /tmp/atelier-review-layout
python3 tools/render_visual_layout.py /tmp/atelier-review-layout /tmp/atelier-review-images
bash tools/test_godot.sh
node --test server/*.test.mjs
python3 web/build.py /tmp/atelier-review.html
node tests/web_test.js /tmp/atelier-review.html
node tests/save_store_test.js
```

## Verificações

- Godot 4.8 headless · sete testes aprovados, incluindo navegação, saves, nuvem, composição e limites da figura.
- Servidor · 21 testes aprovados.
- Web · testes de lógica, renderização textual, navegação e segurança de saves aprovados.
- Construção do provador em CPU · mediana de 19,0 ms, p95 de 63,5 ms e zero nós órfãos na execução registrada. Os tempos variam e não representam desempenho de GPU ou Android.
- Perfil Android atualizado para 0.16.0, código 16. Não foi gerado APK nesta etapa.

## Pendências

Validar a interface com renderizador gráfico real, especialmente shaders, escala de texto, recortes e fluidez ao trocar categorias. Medir quadros e memória no Android. Testar sincronização em dois aparelhos e compras em ambiente de testes Google Play com credenciais autorizadas. Nenhuma compra ou publicação foi realizada.
