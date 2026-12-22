# Atelier Étoile 0.19 · navegação e estudo visual

A navegação lateral passou a usar botões claros com ícones ilustrados e nomes, agrupados em roupas, cabelo e rosto e acessórios. Godot e web usam o mesmo conjunto de ícones originais. As posições e IDs existentes foram preservados.

O [estudo de referência](estudo-love-nikki.md) reúne fontes, limites da pesquisa e critérios de validação dos 13 itens. A pesquisa não comprova equivalência com Love Nikki.

## Evidências

[Reconstrução visual do provador](visual/v0.19/wardrobe.webp). A imagem foi renderizada em CPU a partir da geometria exportada do Godot. Não é captura da GPU nem de aparelho Android.

- Godot · oito testes aprovados em modo headless.
- Servidor · 22 testes aprovados.
- Web · build e testes de lógica, composição e navegação aprovados.
- Medição CPU isolada do provador · mediana 16,0 ms, p95 48,9 ms, zero nós órfãos antes e depois. Há variação conforme a carga. A mediana e a cauda ficaram acima da revisão 0.18 nesta medição e exigem acompanhamento.

## Reprodução

```bash
python3 tools/build_content.py --check
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier-review.html
node tests/web_test.js /tmp/atelier-review.html
```

## Limites

Ainda faltam validação gráfica com GPU e aparelho, arte própria para posições sem peças, testes de sobreposição e memória das peças separadas. Não houve compra, publicação na loja ou teste de pagamento real. O perfil Android está em 0.19.0.
