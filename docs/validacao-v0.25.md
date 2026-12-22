# Atelier Étoile 0.25 · busca de inventário

O provador usa um índice por idioma e categoria. Nomes, termos e ordenação são preparados uma vez por idioma. A propriedade e os favoritos são consultados a cada busca para refletir mudanças imediatas. A web aplica a mesma estratégia.

## Validação

- Godot · nove testes aprovados. O teste sintético de 5.000 itens registrou 360 ms de construção e 233 ms para 30 consultas nesta execução.
- Servidor · 27 testes aprovados.
- Web · build e testes de navegação, busca, idiomas e composição aprovados.
- Construção do provador em CPU · mediana de 14,9 ms, p95 de 22,9 ms e zero nós órfãos nesta execução.

Os tempos dependem da máquina. A criação inicial do índice ainda ocorre de forma síncrona. Inventários grandes em Android exigem medição de memória, tempo de abertura e resposta ao toque. A validação gráfica em aparelho permanece pendente.
