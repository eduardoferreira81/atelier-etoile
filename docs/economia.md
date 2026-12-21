# Economia de Atelier Étoile · 0.4

## Pesquisa e decisões

Love Nikki combina recursos de uso recorrente com moedas restritas a modos de jogo. A documentação comunitária descreve stamina para fases, ouro, diamantes, Star Coins para projetos e materiais, moedas da associação e Crystal Roses para uma loja especial. A Arena de Estilo concede recompensas próprias. As regras e ofertas podem variar por versão e evento. A referência histórica é útil para entender o desenho, não para copiar tabelas de balanceamento.

Fontes consultadas

- [Guia histórico de moedas e usos](https://www.supercheats.com/love-nikki-dress-up-queen-walkthrough-guide/what-are-the-different-currencies-in-game-and-where-to-use-them)
- [Lista de compras do Love Nikki na App Store dos EUA](https://apps.apple.com/us/app/love-nikki-dress-up-queen/id1214763767) — consulta de preços publicados, sujeitos a mudança e região.
- [Google Play Billing](https://developer.android.com/google/play/billing)
- [Segurança de compras](https://developer.android.com/google/play/billing/security)
- [API de compras de produtos](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.products)
- [Plugin Godot Google Play Billing](https://github.com/godot-sdk-integrations/godot-google-play-billing)

Os nomes, itens, regras e valores abaixo são do Atelier. Não reproduzimos textos, personagens ou arte do Love Nikki.

## Recursos

| Recurso | Entrada | Saída |
| --- | --- | --- |
| Moedas | provas e presente diário | mercado comum, oficina e tinturaria |
| Energia | 1 a cada 5 minutos, até 30 | provas (3), arena (2), coleta (2) |
| Diamantes locais | missão diária e cada 3 primeiras vitórias de campanha | mercado premium local |
| Tecidos e flores | coleta e provas | receitas |
| Selos | vitória na arena | projetos desbloqueáveis |
| Fitas | vitória na arena | mercado de fitas |
| Pétalas | primeira vitória de cada prova | mercado de evento |
| Diamantes online | compra verificada no Google Play | itens exclusivos da loja online |

A arena permite 5 tentativas por dia UTC, com 3 selos e 2 fitas a partir de 60 pontos. A avaliação usa as peças do visual atual e o tema escolhido. A missão diária concede 5 diamantes locais após 2 vitórias na campanha. As recompensas diárias reiniciam à meia-noite UTC. A coleta é ilimitada enquanto houver energia. Os itens não são sorteados. A loja de pétalas representa uma coleção temática disponível nesta versão, sem calendário de eventos automatizado.

A progressão de campanha, selos e recompensas locais continua disponível sem compras. Os saldos locais e online são separados. Não há conversão automática entre eles. Essa separação limita o impacto de alterações em saves locais na carteira de compras.

## Preços propostos

| Pacote | Proposta Brasil | R$/diamante |
| --- | ---: | ---: |
| 100 | R$ 4,99 | 0,0499 |
| 300 | R$ 12,99 | 0,0433 |
| 700 | R$ 24,99 | 0,0357 |
| 1.500 | R$ 49,99 | 0,0333 |

São metas para cadastro no Play Console. A tela Android usa o preço localizado devolvido pelo Google Play. A App Store americana lista, entre outras ofertas, 100 diamantes por US$ 1,99 e 260 por US$ 4,99. Não foi possível verificar preços equivalentes brasileiros na mesma loja e momento. A competitividade precisa ser validada por região, considerando câmbio, tributos, taxas, custos e testes de mercado. As propostas não são preços ativos.

## Google Play

O plugin Android 3.3.0 está incluído com sua licença MIT. A loja verifica o recibo no servidor antes de creditar o saldo online. O servidor mantém uma carteira e inventário próprios em SQLite, vincula a compra à conta por identificador ofuscado, impede crédito duplicado e tenta consumir compras creditadas de forma assíncrona.

### Preparação

1. No Play Console, configure o app com pacote `org.atelieretoile.dressup` e cadastre os produtos de compra única `gems_100`, `gems_300`, `gems_700` e `gems_1500`. Configure preços locais e teste de licença.
2. Ative a API Android Publisher no projeto Google Cloud e conceda à conta de serviço acesso ao aplicativo no Play Console.
3. Execute o servidor Node 24 atrás de proxy HTTPS. Defina `ACCOUNT_SECRET` com pelo menos 32 caracteres aleatórios, `GOOGLE_SERVICE_EMAIL`, `GOOGLE_PRIVATE_KEY`, `GOOGLE_PACKAGE_NAME` e `ATELIER_DB` com caminho privado persistente. Guarde a chave em gerenciador de segredos.
4. Provisione uma conta no terminal protegido com `node server/index.mjs provision ID_DA_CONTA`. O comando devolve uma credencial de acesso. Use a mesma configuração de banco e segredo do servidor.
5. Instale a versão de teste pela faixa interna do Google Play. Em Economia → Loja online, conecte a URL HTTPS e a credencial. Os preços vêm do Google Play. Um APK instalado manualmente pode não ter acesso aos produtos.
6. Teste compra pendente, compra concluída, reconexão, reembolso e repetição de recibo em ambiente de testes antes de publicar.

O servidor escuta em 127.0.0.1 por padrão. O proxy deve terminar TLS e encaminhar para a porta `PORT` (padrão 8080). A credencial é mantida em memória no cliente. A criação de conta é administrativa para esta versão. Faça backup do banco e proteja seus arquivos, pois tokens pendentes de consumo são armazenados nele. O app não envia a chave privada Google ao dispositivo.

### Limitações de produção

O protótipo não inclui cadastro e recuperação de contas para o público, monitoramento, estorno automático por notificações de compras anuladas, conciliação de reembolsos, operação distribuída ou auditoria financeira completa. Implemente esses controles, políticas de privacidade, suporte e revisão de conformidade antes de vender. O inventário cosmético local é editável e não serve como prova de compra. O saldo online e o inventário do servidor são a fonte de verdade. O servidor e o Google Play foram testados apenas com verificador simulado nesta entrega. Compras reais exigem configuração e validação em dispositivo com conta de teste.


## Conciliação de estornos

Com credenciais Google configuradas, o servidor consulta a API de compras anuladas na inicialização e a cada hora. A consulta usa paginação, sobreposição de um dia e checkpoint somente após todas as páginas. Cada token é processado uma vez. O saldo disponível é debitado até zero e o restante fica registrado como dívida de diamantes. Créditos posteriores compensam a dívida. Os itens já adquiridos permanecem na conta. A interface informa a dívida e oculta novas compras enquanto ela existir. A política exige revisão de suporte e conformidade antes da produção.

A API oferece uma janela limitada. Após interrupção superior a 29 dias, o servidor registra alerta para auditoria manual. A primeira execução consulta os últimos 29 dias. Monitoramento externo e reconciliação histórica são necessários. Os testes locais simulam respostas Google e falhas de paginação. A validação real exige credenciais e faixa interna.
