# Atelier Étoile 0.10 · experiência e critérios

## Referência

A descrição oficial de Love Nikki na [Google Play](https://play.google.com/store/apps/details?id=com.elex.nikkigp) destaca composição livre, narrativa, criação com ingredientes, tintura e batalhas com habilidades. Essa referência orientou os fluxos abaixo. A descrição pública não permite medir fidelidade gráfica ou desempenho em aparelho.

## Entregas

| Área | Evolução verificável |
| --- | --- |
| Provador | Comparação lado a lado e confirmação explícita da prévia. |
| Roupas | Vestido Plissado Ameixa, Capa Esmeralda e Leque Estelar. 94 entradas totais, incluindo variações. |
| Criação | Etapa de montagem com prévia e barras de materiais antes do consumo. |
| Arena | Oponente com pontuação e até duas habilidades condicionadas às características das peças. Validação online no servidor. |
| Resultados | Comparação visual com a referência e critérios de pontuação. |
| Loja | Busca e filtros mantidos, novos itens com miniaturas. |
| Maquiagem | Cores independentes de olhos e lábios, intensidade, prévia e save local. A competição usa as cores do preset. |
| Competição pública | Grade visual paginada, votação e classificação existentes. |
| História | Escolhas narrativas persistentes em quatro capítulos. |
| Eventos | Desafios de duas provas distintas por ciclo, recompensa única. Servidor usa horário próprio. |
| Tinturaria | Seleção de peça e comparação entre cor base e prévia. |
| Associação | Meta semanal com participação de dois membros e resgate único por conta. Repetições contam uma vez por prova e semana. |
| Casa | Três espaços, seis objetos e persistência local. |

## Validação

- Godot 4.8 headless: 7 testes aprovados. CPU do provador: mediana 10,9 ms, p95 27,8 ms e zero nós órfãos na última execução. Os tempos variam conforme o ambiente e não medem GPU.
- Node 24: 18 testes aprovados. Incluem desafios, associação, habilidades e os testes anteriores de conta, compras e nuvem.
- Web: build HTML, lógica, renderização de marcação, saves, escolhas, maquiagem e habilidades aprovados.
- Artes originais verificadas em prévias rasterizadas. A composição final em GPU ainda precisa de inspeção em aparelho.
- O perfil Android está em 0.10.0, código 10. O ambiente não dispõe de SDK Android ou aparelho para gerar e validar o APK.
- A validação de compras reais exige credenciais Google Play. A validação entre aparelhos exige dois dispositivos e servidor configurado.
- A versão web é offline. A personalização de maquiagem e a casa são locais. O servidor não recebe as cores personalizadas nas submissões de competição.

## Limites

A qualidade visual equivalente a Love Nikki permanece sem comprovação. Ainda faltam inspeção de sobreposição de roupas e acessórios em aparelho, avaliação de navegação e acessibilidade com usuários, validação de GPU, operação do servidor em produção e comparação visual documentada de telas. Nenhum gasto ou publicação na loja foi realizado.
