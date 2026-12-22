# Atelier Étoile 0.17 · desempenho do provador

## Entrega

Os controles reutilizam recursos de estilo imutáveis por cor e raio. Isso reduz a criação de recursos ao trocar categorias e prévias, mantendo as mesmas cores, bordas e dimensões. O cache pertence à instância da interface. Os dados de jogo, IDs, moedas e formato de save permanecem iguais.

## Medição

O teste headless constrói 30 telas de provador, alternando categorias e aguardando a liberação dos controles entre construções. A execução completa registrou mediana de 8,8 ms e p95 de 17,2 ms, com zero nós órfãos. A versão 0.16 registrou 19,0 ms e 63,5 ms em sua execução documentada. Os números são sensíveis à carga do ambiente e medem construção em CPU.

O teste também verifica reutilização, separação de estilos diferentes e limite de crescimento do cache nesse percurso. Uma execução isolada registrou 5,4 ms de mediana e 8,3 ms de p95.

## Validação

- Godot 4.8 · sete testes aprovados.
- Servidor · 21 testes aprovados.
- Web · build e testes de navegação, lógica e segurança de saves aprovados.
- Perfil Android atualizado para 0.17.0, código 17.

```bash
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier-review.html
node tests/web_test.js /tmp/atelier-review.html
```

## Limites

A medição não cobre GPU, latência de toque, memória ou quadros por segundo no Android. A aparência do provador permanece a da [revisão visual 0.16](validacao-v0.16.md), reconstruída em CPU. A equivalência com Love Nikki permanece sem comprovação. A validação gráfica real e em aparelho continua pendente. Nenhuma compra ou publicação foi realizada e nenhum APK foi gerado nesta etapa.
