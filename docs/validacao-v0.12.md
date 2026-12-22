# Atelier Étoile 0.12 · validação visual e conflitos

## Entregas

- Comparação de saves antes da transferência mostra diferenças de moedas e recursos, peças e provas exclusivas de cada versão, além de alterações em visuais, tinturas, maquiagem, casa e escolhas. A comparação não altera o save. O usuário continua escolhendo qual geração preservar.
- Resultados da arena no Godot e na web mostram a pontuação base, a meta do oponente e as habilidades ativadas. O servidor devolve a decomposição calculada por ele. O visual apresentado no resultado é uma cópia do visual disputado.
- Prévia rasterizada dos dez conjuntos em [conjuntos-v0.12.webp](visual/conjuntos-v0.12.webp). A ferramenta usa a geometria, ordem das camadas e uma aproximação dos shaders do Godot.

## Reproduzir

```sh
python3 tools/build_content.py --check
godot --headless --editor --import --quit
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier.html
node tests/web_test.js /tmp/atelier.html
python3 tools/render_contact_sheet.py /tmp/conjuntos.png --columns 3
```

A última etapa requer Pillow. As imagens são originais do projeto. A prévia em CPU não reproduz toda a renderização da GPU e não contém a interface do jogo.

## Evidências e limites

Godot 4.8 headless com sete testes aprovados. Node 24 com 20 testes aprovados. Build HTML e testes de lógica, saves e marcação aprovados. A última medição de construção do provador em CPU registrou mediana de 5,6 ms, p95 de 11,7 ms e zero nós órfãos. Os tempos variam conforme o ambiente.

A referência pública de [Love Nikki](https://play.google.com/store/apps/details?id=com.elex.nikkigp) descreve composição livre, receitas, tintura, narrativa e ampla variedade de roupas. O Atelier possui esses fluxos em escala menor. Esta revisão inspecionou a composição dos conjuntos do Atelier e consultou a descrição pública da referência. Não houve comparação lado a lado de telas executadas dos dois jogos.

O ambiente bloqueou sockets necessários ao servidor gráfico virtual e não dispõe de navegador Chromium executável. A validação visual da interface em execução, GPU, gestos Android e desempenho em aparelho continuam pendentes. O perfil Android foi atualizado para 0.12.0, código 12. SDK Android, dispositivos e credenciais de compra não foram disponibilizados. Nenhuma compra ou publicação foi realizada.

## Situação dos critérios

| Área | Evidência nesta versão | Pendência |
| --- | --- | --- |
| Provador | Testes de navegação, camadas e zoom | Gestos e GPU em aparelho |
| Roupas | Dez conjuntos inspecionados em prévia raster | Revisão das combinações livres |
| Criação | Fluxo de montagem existente e testes de lógica | Revisão visual da tela em execução |
| Arena | Decomposição de bônus testada em três plataformas | Interação visual durante a disputa |
| Resultados | Visual disputado e barras de pontuação | Inspeção da interface renderizada |
| Loja | Galeria existente e testes de economia | Inspeção visual em aparelho |
| Maquiagem | Testes de personalização e persistência | Fidelidade dos shaders em GPU |
| Competição pública | Testes de envio, votação e classificação | Operação com contas reais |
| História | 16 provas e testes de navegação | Revisão visual das cenas |
| Eventos | Testes de ciclos e resgate | Operação em servidor implantado |
| Tinturaria | Testes de cobrança única e isolamento | Inspeção visual em GPU |
| Associação | Testes de metas e resgate | Validação com múltiplas contas em serviço implantado |
| Casa | Testes de persistência e decoração | Inspeção visual em aparelho |

A equivalência visual e funcional com Love Nikki permanece sem comprovação.
