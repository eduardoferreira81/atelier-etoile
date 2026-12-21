# Atelier Étoile 0.9 · experiência

## Escopo implementado

| Área | Entrega |
| --- | --- |
| Provador | Prévia antes de vestir, categorias, favoritos e visuais salvos. |
| Roupas | Dois vestidos originais com silhuetas distintas e IDs novos. Catálogo com 91 entradas, incluindo opções e variações. |
| Criação | Prévia no corpo, materiais disponíveis e necessários, projetos e receitas. |
| Arena | Seleção de tema com miniatura, comparação de visuais e pontuação. Arena local e online permanecem distintas. |
| Resultados | Nota e barras por critério. |
| Loja | Busca, filtro de categoria e miniaturas. |
| Maquiagem | Novos presets com cores aplicadas ao corpo, incluindo um prêmio de evento. |
| Competição pública | Fluxo existente de envio, votação, classificação e denúncia com servidor autoritativo. |
| História | Índice de capítulos com estados de progresso e leitura das cenas existentes. São 16 provas. |
| Eventos | Calendário UTC com dois eventos recorrentes e seus mercados. |
| Tinturaria | Cores aplicáveis a roupas, cabelo e calçados, com prévia e persistência. |
| Associação | Criação, convite, ingresso, saída, transferência de liderança e meta semanal por primeiras vitórias verificadas online. |
| Casa | Estúdio com três espaços, seis decorações, prévia, compra local e persistência. |

IDs e moedas existentes foram preservados. A casa usa moedas locais e não concede crédito online. A associação exige conta conectada e utiliza primeiras vitórias da campanha online. A versão web é offline e não oferece os serviços públicos do servidor.

## Verificações

- Godot 4.8 headless: sete testes passaram, incluindo migração, recuperação, nuvem, navegação, composição e decoração.
- Node 24: 15 testes passaram, incluindo associação, isolamento de contas, campanha, competição, compras simuladas e recuperação.
- Web: geração HTML e testes de lógica, renderização de marcação, saves, decoração e tintura passaram.
- CPU headless do provador na última execução: mediana 10,5 ms, p95 24,3 ms, zero nós órfãos antes e depois. Não mede GPU.
- As artes geradas foram inspecionadas em prévias rasterizadas. A composição final em aparelho ainda precisa de validação.

## Pendências

Não há SDK Android, aparelho, credenciais Google Play ou navegador Chromium funcional neste ambiente. A tentativa de abrir Chromium falhou porque o executável instalado é ausente. Não foi gerado APK. O perfil Android está preparado para 0.9.0, código 9. A validação visual em navegador real, GPU e Android, além de compras reais e sincronização entre aparelhos, permanece pendente. Não há evidências suficientes para afirmar equivalência visual ou funcional com Love Nikki. Nenhuma publicação em loja ou despesa foi realizada.
