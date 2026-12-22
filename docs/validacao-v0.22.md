# Atelier Étoile 0.22 · localização e composição

## Entregas

O inglês continua como idioma original de apresentação. A tradução inclui 412 entradas de interface, mensagens com parâmetros, nomes de regiões, eventos, conjuntos, decoração e habilidades. O seletor mantém português brasileiro disponível. Os IDs de conteúdo e do progresso permanecem estáveis.

As provas de convite e de rosas aceitam blusa e parte de baixo compatíveis com o tema no lugar do vestido exigido. Duas peças com atributos correspondentes recebem a pontuação integral do conjunto. Uma peça recebe bônus parcial. As demais exigências preservam seus IDs originais. A regra é compartilhada entre Godot, web e servidor.

## Validação

- Conteúdo · 114 entradas e 16 provas.
- Localização · 412 entradas de interface e referências de conteúdo validadas.
- Godot 4.8 · oito testes aprovados. Construção do provador em CPU com mediana de 11,1 ms e p95 de 25,1 ms nesta execução, sem nós órfãos.
- Servidor · 27 testes aprovados.
- Web · build, navegação, composição, pontuação, migração e resultados aprovados.
- Armazenamento local · testes aprovados.

```sh
python3 tools/build_content.py --check
python3 tools/check_localization.py
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier.html
node tests/web_test.js /tmp/atelier.html
```

## Pendências

Ainda existem textos dinâmicos e telas secundárias que precisam de revisão em inglês. A validação de desempenho usa CPU neste ambiente. A inspeção em GPU e Android permanece pendente. A equivalência visual com Love Nikki ainda não foi demonstrada.
