# Atelier Étoile 0.18 · estrutura do provador

## Navegação

O provador mantém a personagem à esquerda, o trilho vertical de categorias no centro e as peças em grade rolável à direita. A busca filtra nome e etiquetas na categoria atual, sem distinguir acentos. Há ordenação por nome ou padrão, filtro de favoritos e indicação de prévia e peça em uso. A lista do Godot acrescenta lotes de 48 controles ao rolar. A web também carrega por lotes e oferece um botão para carregar mais. A posição de rolagem é preservada por categoria.

O trilho do Godot é reutilizado entre telas do provador para reduzir reconstruções. A seleção mantém a prévia separada da confirmação de vestir.

## Composição

O modelo passou de 13 para 21 posições. Foram acrescentadas posições independentes para acessório de cabelo, brincos, colar, rosto, cintura, mão esquerda, mão direita e costas. As posições antigas permanecem com os mesmos índices e IDs. Cada posição nova tem um valor vazio e pode receber peças com âncora e ordem de camada. A categoria antiga de joias continua disponível para seus itens existentes.

Godot e web expandem visuais antigos de 13 posições com valores vazios. O servidor expande visuais antigos e valida posição, propriedade e compatibilidade. A revisão de sincronização permanece ativa. O esquema de save Godot passou para a versão 6. Nenhuma moeda ou progresso é alterado pela expansão.

As novas posições ainda não possuem peças artísticas próprias no catálogo de produção. Os testes de brincos e colar usam itens sintéticos. A troca entre vestido e peças separadas ainda preenche a outra peça com o padrão existente. Memorizar as últimas escolhas separadas e exibir avisos de incompatibilidade é trabalho pendente.

## Evidência visual

[Provador com catálogo simulado](visual/v0.18/wardrobe.webp) · [Blusa e saia equipadas](visual/v0.18/wardrobe-separates.webp)

As imagens são reconstruções em CPU da geometria e dos controles extraídos do Godot. Não são capturas da GPU. A arte, a legibilidade e o toque precisam de validação gráfica e em Android. O catálogo expandido para a primeira imagem foi simulado apenas em memória.

## Testes

- Godot · oito testes, incluindo navegação, busca, lotes, composição independente e migração.
- Servidor · 22 testes, incluindo expansão de visual antigo e rejeição de posição inválida.
- Web · build, lógica, navegação, composição sintética e migração aprovados.
- Construção do provador em CPU após reutilizar o trilho · mediana de 10,6 ms e p95 de 19,6 ms na execução isolada. Os tempos variam com a carga e não medem GPU ou toque.

```bash
python3 tools/build_content.py --check
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier-review.html
node tests/web_test.js /tmp/atelier-review.html
```

## Pendências

Adicionar arte original distinta às novas posições, validar combinações visuais em GPU e aparelho, implementar memória de peças separadas e medir navegação com inventários grandes reais. A equivalência com Love Nikki não foi demonstrada. O perfil Android está em 0.18.0. Não foi gerado APK nem realizada compra ou publicação.
