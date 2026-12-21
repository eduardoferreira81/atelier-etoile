# Qualidade e operação 0.7

## Progresso

Em Economia → Progresso na nuvem, conecte uma conta provisionada e consulte a revisão online. Envio e restauração exigem confirmação. O servidor guarda a revisão anterior e rejeita gravações com revisão desatualizada. A restauração valida o checksum e a versão do save, migra uma cópia em separado e preserva o save local anterior. Se o progresso mudar durante a consulta, a restauração é recusada. O serviço exige HTTPS e banco privado com backup externo.

A cópia local pode ser modificada pelo dispositivo. Ela não comprova compras nem concede saldo online. O inventário pago e a carteira são mantidos pelo servidor. Para recuperar acesso, um administrador deve verificar a identidade do titular antes de executar `node server/index.mjs rotate ID_DA_CONTA`. A credencial anterior deixa de funcionar. Guarde a nova credencial em canal seguro.

## Competições e eventos

A competição semanal usa horário UTC do servidor. Os primeiros quatro dias recebem visuais e os três seguintes recebem votos. Resultados fechados e classificação acumulam pontos de pódio. Empates compartilham a colocação. Os pontos são classificatórios e não são moeda paga. As peças elegíveis são as iniciais, as adquiridas na campanha online e as compras verificadas pelo servidor.

O Festival das Pétalas abre por cinco dias a cada semana, conforme a configuração em `content/game.json`. O calendário local usa o relógio do dispositivo. Eventos que envolvam valores reais exigem horário autoritativo no servidor.

## Critérios de lançamento

| Área | Verificação pendente |
| --- | --- |
| Dados | Testar migração e restauração entre dois aparelhos reais com a mesma assinatura |
| Contas | Validar cadastro e recuperação em HTTPS, privacidade e proteção contra abuso |
| Compras | Google Play em faixa interna, validação real de estornos e suporte |
| Visual | Revisão de encaixes, acessibilidade, telas pequenas e desempenho em aparelhos |
| Competição | Validar operação de moderação e prevenção de contas múltiplas |
| Operação | HTTPS, backups externos testados, observabilidade e política de retenção |

## Testes

Execute os testes Godot de região, save, estilo e `tests/cloud_test.gd`, além de `node --test server/*.test.mjs`. Os testes de nuvem usam SQLite local e arquivos temporários. Uma instalação de depuração assinada com outra chave pode exigir desinstalação para instalar o APK seguinte, o que pode apagar o save local. Faça backup antes de trocar a instalação.


## Recuperação de geração online

Se o checksum do servidor falhar, a interface bloqueia o envio e oferece recuperação quando existe uma geração anterior válida. A operação exige confirmação e a revisão atual, preserva a geração danificada em quarentena e cria uma revisão crescente. O save do aparelho permanece intacto até uma restauração local explícita. Sem cópia válida, a recuperação depende de backup externo administrado. O checksum não autentica o conteúdo produzido pelo cliente.


A votação apresenta páginas de até 100 visuais, ordenadas por ID. O cursor é limitado à rodada em votação e permite acessar também inscrições posteriores às primeiras 100. Os envios ficam imutáveis durante a votação.


## Campanha online

Economia → Campanha online abre uma progressão independente da campanha local. O servidor calcula pontuação, verifica requisitos e propriedade, debita energia e concede moedas e materiais em transação. As compras comuns e as receitas disponíveis usam recursos online. O inventário elegível à competição inclui essas peças. A arena online concede selos e fitas, e o calendário do servidor controla a loja de pétalas. Projetos, receitas, presentes diários e compras com recursos de campanha usam o mesmo inventário verificado.

O provador pode exibir peças sincronizadas no dispositivo. A propriedade local nunca autoriza uma inscrição. O servidor revalida cada visual na conta conectada. O progresso local anterior permanece preservado e não é convertido automaticamente em saldo online.

Os testes do servidor verificam bloqueios, recursos, isolamento entre contas e elegibilidade na competição. Valide o fluxo completo em dois dispositivos conectados antes do lançamento.


A arena usa limites diários UTC e energia do servidor. A campanha concede pétalas na primeira vitória e diamantes gratuitos a cada três primeiras vitórias. Esses diamantes são separados da carteira Google Play. Os projetos são desbloqueados com selos antes da fabricação. A disponibilidade dos eventos é calculada no servidor.


## Contas e recuperação

O servidor habilita cadastro e recuperação por código somente com `ATELIER_PUBLIC_ACCOUNTS=1`. A conta recebe um identificador aleatório e um código de recuperação exibido uma vez. O jogador deve guardá-lo em local seguro. A recuperação invalida a credencial e o código anteriores e emite novos, preservando saldos e inventário. O servidor armazena apenas hashes das credenciais e códigos.

O proxy HTTPS deve aplicar limites por cliente e proteção contra criação abusiva de contas. O limite interno usa o endereço da conexão, que pode ser o mesmo para todos os clientes atrás do proxy. Para uma conta administrada sem código, um operador que verificou a identidade pode usar `node server/index.mjs recovery-code ID_DA_CONTA` em ambiente protegido. O código é secreto. O cadastro público permanece desativado por padrão.


## Recuperação local e navegação

A restauração online explícita pode recuperar um aparelho com as duas gerações locais corrompidas. Os arquivos danificados são arquivados antes da substituição. Versões futuras continuam bloqueadas. A restauração é recusada se o estado em memória ou os arquivos mudarem durante a consulta.

O comando Voltar do Android e a tecla Escape retornam à tela anterior prevista para cada fluxo. A saída na tela inicial exige confirmação. `tests/navigation_test.gd` cobre os principais caminhos locais.

## Composição visual

Os corpete e saia de Rosas e Safira usam quatro ilustrações independentes com transparência. Os IDs anteriores foram mantidos. A composição sobre a base foi revisada em prévias rasterizadas a 512 × 768, incluindo os dois conjuntos e a sobreposição na cintura. A revisão local não substitui a inspeção no renderizador Android. Outras categorias ainda exigem revisão de encaixe e arte dedicada.

O Colar de Rosas usa coordenadas normalizadas de encaixe. A prévia rasterizada confirma sua posição sobre o corpete. O renderizador web respeita as mesmas coordenadas.

A tela de nuvem compara moedas, peças e provas locais e online antes da escolha. Se outro aparelho gravar uma revisão durante o envio, o jogo informa o conflito e solicita nova escolha. Não há mesclagem automática de moedas.


## Desempenho do provador

Os cartões usam miniaturas quando disponíveis. Em 30 reconstruções headless do provador, o tempo de montagem observado caiu de aproximadamente 17,1 para 4,9 ms na mediana e de 137,8 para 11,1 ms no percentil 95. Não houve aumento de nós órfãos. Os valores dependem da máquina e medem CPU, sem GPU. O teste `tests/performance_test.gd` registra os resultados e verifica nós órfãos. A medição Android permanece pendente.

As 16 provas incluem diálogos próprios de Lina com Celeste, Amélia, Mei e Tao. Godot e web exibem a história em páginas. A validação de conteúdo verifica falantes, texto e âncoras de acessórios.

## Validação integrada

`node --test server/*.test.mjs` inclui um servidor HTTP temporário com SQLite isolado, cadastro, campanha, conflito de revisão, recuperação de conta e isolamento entre contas. A gravação na nuvem verifica o checksum interno do ConfigFile Godot e rejeita versões inferiores à cópia atual. A verificação de integridade não torna o progresso local autoritativo.


## Moderação

Durante a votação, um jogador pode denunciar um visual de outra conta por motivo predefinido. Denúncias não ocultam automaticamente inscrições. Em ambiente administrativo protegido, `node server/index.mjs moderation-list` mostra contagens por motivo. `node server/index.mjs moderate-entry ID hide abuse` oculta uma inscrição. Use `show appeal` para restaurá-la. As decisões ficam no registro de auditoria. Inscrições ocultas não aparecem na votação nem na classificação. A revisão pode alterar resultados anteriores e exige uma política de suporte antes do lançamento.


A participação em envios e votos exige duas provas concluídas na campanha online. Esse requisito aumenta o custo de contas descartáveis e ainda requer monitoramento de abuso em produção.

## Acessibilidade

Botões do provador, categorias, ações de listas e prévias recebem nomes acessíveis no Godot. A web descreve os visuais, mantém o foco de ações quando possível e respeita preferências de contraste e movimento. Testes com TalkBack e leitores de tela reais permanecem pendentes. A versão Android de teste passa a usar código 8 e nome 0.8.0, preservando o identificador do pacote.
