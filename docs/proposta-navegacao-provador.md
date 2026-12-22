# Proposta · navegação e composição do provador

## Diagnóstico

A versão 0.17 oferece 13 posições de estilo. Blusa, parte de baixo, casaco e meias já existem. O catálogo contém 3 blusas, 3 partes de baixo, 3 casacos e 1 meia. A interface distribui as categorias em grupos de quatro abaixo do palco. Joia, Cabeça, Mãos e Objeto concentram tipos diferentes. A composição utiliza uma posição por categoria. Assim, duas joias de posições corporais diferentes podem se substituir.

O provador prioriza o vestido e dificulta descobrir peças separadas. A função de composição também preenche blusa e parte de baixo padrão ao trocar um vestido por uma peça separada. Isso precisa ser revisto para não impor peças escolhidas pelo sistema.

## Referência estudada

- [Página oficial de Love Nikki](https://lovenikki.elexapp.com/) apresenta roupas, calçados, bolsas, cabelos, acessórios e criação com materiais.
- [Google Play](https://play.google.com/store/apps/details?id=com.elex.nikkigp) descreve a montagem livre de roupas, cabelos, maquiagem, acessórios e fundos.
- [Base de peças de terceiros](https://loadoutgg.com/love-nikki/wardrobe/) distingue cabelo, vestido, casaco, parte de cima, parte de baixo, meias, sapatos, maquiagem, acessórios e espírito. A base é uma referência de classificação, sem vínculo com o Atelier.
- [Estudo de interface de uma jogadora](https://luujenny.wixsite.com/website/post/love-nikki-ui-ux-improvements) documenta a dificuldade de percorrer inventários grandes e sugere filtros e subcategorias. Suas propostas são sugestões da autora.
- [Guia da interface](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/interface) descreve acesso pelo menu principal a história, arena, competição, associação e loja. É um guia de 2019 e pode divergir da versão atual.

A referência visual consultada anteriormente está registrada na [revisão 0.16](validacao-v0.16.md). A pesquisa pública não substitui uma sessão completa no jogo de referência. A organização abaixo é uma proposta própria.

## Disposição proposta

![Esboço da navegação](visual/proposta-provador.svg)

O palco permanece à esquerda, com figura inteira e fundo. À direita, uma faixa vertical fixa de categorias com ícone e nome. Ao lado, uma grade rolável de duas colunas de peças com miniaturas grandes. Selecionar uma categoria mantém a personagem visível e preserva a posição da lista ao retornar. A barra inferior reúne desfazer, camadas, zoom, visuais salvos e limpar. Salvar visual permanece acessível. Em telas estreitas, a grade passa para uma coluna ou abre como painel expansível com retorno imediato ao palco.

No topo da grade, oferecer busca, favoritos e ordenação. Filtros de cor, origem e conjunto ficam em painel recolhível. A seleção destaca a miniatura e atualiza a personagem imediatamente. Tocar na peça equipada a remove quando a posição permite. Uma prévia de item ainda não adquirido aparece identificada e não altera inventário, pontuação ou saldo.

## Categorias e posições

| Grupo visível | Posições propostas |
| --- | --- |
| Cabelo e rosto | Cabelo, maquiagem, acessórios de cabelo, cabeça, rosto e orelhas |
| Roupas | Vestidos, blusas, partes de baixo, casacos e meias |
| Pés | Sapatos |
| Acessórios | Pescoço, brincos, braços esquerdo e direito, luvas, cintura e broches |
| Objetos | Bolsa ou objeto de mão esquerdo e direito |
| Cenário | Fundo, elementos de frente e de trás, quando houver arte adequada |

Os grupos podem abrir subcategorias no próprio trilho. Um atalho de conjunto equipa peças compatíveis e permite editar cada uma depois. Vestido ocupa a área de blusa e parte de baixo. Ao escolher uma peça separada, o vestido é retirado e a outra posição conserva a escolha anterior quando disponível. Exibir a consequência antes de uma troca incompatível. Casacos ficam sobre blusas ou vestidos. Meias ficam sob sapatos. Acessórios de posições independentes podem coexistir. Limites de sobreposição devem ser definidos por peça e testados com a arte.

## Navegação geral

| Destino | Acesso proposto |
| --- | --- |
| Mapa e história | Tela inicial com capítulo atual, próxima prova e retorno ao local |
| Provador | Atalho persistente que retorna à origem e mantém o rascunho |
| Loja e oficina | Acesso a partir de uma peça indisponível, com retorno ao visual |
| Arena e competição | Entrada pelo tema, provador contextual e confirmação antes de enviar |
| Eventos e associação | Cartões próprios no mapa, com progresso e recompensas |
| Casa e visuais | Áreas separadas para decoração e looks salvos |

## Implementação em etapas

1. Substituir a paginação inferior pelo trilho e grade rolável no Godot e na web. Validar toque, foco, rolagem e retorno.
2. Separar acessórios em posições independentes. Criar esquema versionado e migrar IDs antigos por regra explícita, sem duplicar itens, alterar saldos ou perder progresso. Atualizar validação do servidor e resolução de conflitos junto com o cliente.
3. Produzir um catálogo pequeno de peças visualmente distintas, incluindo blusas, saias ou calças, meias, sapatos e acessórios. Evitar contar recolorações como novos cortes. Verificar alinhamento em combinações livres.
4. Comparar capturas reais com a referência pública e testar tarefas de montar blusa e calça, adicionar brincos e colar, trocar vestido e recuperar o visual. Medir tempo, toques, legibilidade e desempenho no Android.

## Critério de aceitação

A personagem deve permanecer visível durante a seleção. Todas as posições devem ser encontráveis sem percorrer páginas ocultas. Uma combinação de blusa, parte de baixo, meias, sapatos, brincos e colar deve funcionar simultaneamente. Saves antigos e inventário online devem continuar recuperáveis. A superioridade de usabilidade depende de testes comparativos com usuários e ainda não foi demonstrada.

Esta proposta não altera a implementação da versão 0.17.
