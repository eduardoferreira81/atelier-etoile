# Estudo de referência · Love Nikki

Revisão de 22/12/2026. Objetivo do Atelier Étoile: oferecer montagem livre e um ciclo de jogo completo com acervo inicial pequeno. As decisões abaixo são propostas para o Atelier. Não há comprovação de equivalência visual ou funcional.

## Material consultado

| Fonte | Evidência e alcance |
| --- | --- |
| [Elex](https://lovenikki.elexapp.com/) | Página oficial, roupas, acessórios e criação. |
| [Google Play](https://play.google.com/store/apps/details?id=com.elex.nikkigp) | Descrição oficial de montagem, maquiagem, criação, tingimento e disputas. |
| [Imagem enviada pelo usuário](https://lovenikki.miraheze.org/wiki/Love_Nikki-Dress_UP_Queen!_Wiki) | A imagem enviada na conversa mostra categorias em botões claros com ícone e nome. O endereço da wiki retornou página não encontrada na consulta. |
| [Fandom](https://lovenikki.fandom.com/wiki/Love_Nikki-Dress_UP_Queen) | Acesso direto bloqueado na ferramenta de pesquisa. Não foi possível verificar o conteúdo integral. |
| [Pinterest](https://br.pinterest.com/soul_wade/love-nikki/) | Prancha aberta visualmente. Ilustrações de conjuntos, peças e temas; curadoria de terceiros, sem garantia de representar telas atuais. |
| [Estudo com capturas](https://www.journalijdr.com/sites/default/files/issue-pdf/24863.pdf) | Capturas de mapa e montagem, categorias e coleção. Documento histórico, com limites para a versão atual. |
| [Estudo acadêmico](https://www.arts.cuhk.edu.hk/~ant/hka/documents/2022/HKA12_WOOHiuKi.pdf) | Contexto de disputas, associação e expressão social. Distinguir Love Nikki de Shining Nikki. |
| [Guia da interface](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/interface) | Mapa de acesso aos modos, guia de 2019. |
| [Arena](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/stylists-arena) e [competição](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/competition) | Guia histórico sobre atributos e habilidades, e sobre julgamento por jogadores. |
| [Moedas](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/what-are-the-different-currencies-in-game-and-where-to-use-them) | Exemplos históricos de moedas e fontes de obtenção. |
| [Estudo de UX de uma jogadora](https://luujenny.wixsite.com/website/post/love-nikki-ui-ux-improvements) | Dificuldades de navegação e sugestões da autora. As sugestões são propostas, sem confirmação de implementação. |

Não houve sessão autenticada no jogo de referência, teste de compras ou medição direta de seus controles. Capturas históricas e relatos não demonstram o comportamento da versão atual.

## Como as partes se conectam

O mapa concentra acessos à história, arena, competição, loja e associação. A montagem serve tanto ao uso livre quanto aos desafios. A história apresenta um tema, recebe um visual e devolve avaliação e recompensas. Materiais e peças obtidos alimentam receitas e melhorias. Na arena, atributos e habilidades influenciam a avaliação. Na competição pública, outros jogadores julgam propostas. São formas distintas de avaliação e exigem fluxos próprios.

## Estrutura visual do provador

- Figura inteira como foco principal, com espaço para perceber cabelo, roupa e acessórios.
- Categorias com ícones legíveis, nomes curtos e superfícies claras. A imagem enviada mostra uma apresentação simples com contornos suaves.
- Peças separadas para cabelo, vestido, casaco, blusa, parte de baixo, meias e sapatos. Acessórios de cabeça, orelha, pescoço, cintura e mãos precisam coexistir quando ocupam posições independentes.
- Maquiagem e efeitos de cenário precisam de controles próprios. Uma peça pode ocultar outra por compatibilidade e ordem de desenho.
- Para inventários grandes, o Atelier propõe busca por nome e etiqueta, favoritos, ordenação, posição de rolagem preservada e carregamento por lotes. Pastas personalizadas e filtros de cor e origem são etapas futuras a validar com usuários.
- A seleção deve atualizar a personagem imediatamente. Confirmar, desfazer e voltar à origem precisam preservar o rascunho. A troca de vestido por peças separadas deve recuperar escolhas anteriores quando válidas e informar incompatibilidades.

## Matriz de trabalho do Atelier

| Área | Referência e critério proposto | Situação a verificar |
| --- | --- | --- |
| Provador | Figura e navegação simultâneas, prévia e confirmação | Categorias e busca implementadas. Teste gráfico e toque pendentes. |
| Roupas | Cortes distintos e camadas independentes | 21 posições no modelo. Novas posições ainda precisam de arte própria e teste de sobreposição. |
| Criação | Receita mostra materiais, quantidade e origem | Validar fluxo de obtenção e consumo transacional. |
| Arena | Tema, atributos, habilidades e explicação do placar | Validar resultados reproduzíveis e sincronização. |
| Resultados | Personagem, decomposição da nota e recompensas | Validar leitura em telas pequenas e histórico. |
| Loja | Prévia, preço e confirmação de compra | Validar inventário autoritativo e conciliação Google Play. |
| Maquiagem | Seleção independente e prévia no rosto | Validar alinhamento com cabelo e tom de pele. |
| Competição pública | Tema, envio, votação e classificação | Validar votos, abuso, expiração e recompensa no servidor. |
| História | Capítulos, provas e retorno à próxima ação | Validar progressão, recompensas e recuperação. |
| Eventos | Calendário, requisitos e recompensas | Validar horários e encerramento no servidor. |
| Tinturaria | Prévia de cor e custo por peça | Validar persistência e limites de recoloração. |
| Associação | Metas e atividades coletivas | Validar permissões, contribuição e recompensas. |
| Casa | Decoração posicionável e persistente | Validar edição e recuperação do ambiente. |

A coluna de critérios é uma orientação de validação, não uma declaração de que todos os fluxos passaram. Os IDs existentes, moedas e progresso devem permanecer intactos. Toda arte do Atelier deve ser original ou devidamente licenciada.

## Próximas verificações

1. Montar blusa e parte de baixo, adicionar brincos e colar, trocar por vestido e recuperar a combinação.
2. Testar cenários de recorte de cabelo, mangas, calçados e acessórios em renderização real.
3. Medir seleção e rolagem em inventário grande e Android. A medição CPU em modo headless não mede GPU ou toque.
4. Exercitar disputa, salvamento, sincronização concorrente e recuperação sem duplicar recompensas.
