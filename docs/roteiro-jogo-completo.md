# Plano de entrega · Atelier Étoile

## Objetivo e definição de conclusão

Entregar um jogo de moda para Android com montagem livre, narrativa, desafios, progressão, economia e interação social integrados. Love Nikki é a referência de estrutura, legibilidade e acabamento. O Atelier terá identidade, personagens, textos e arte próprios. Um catálogo pequeno é suficiente para validar a estrutura. A equivalência de qualidade depende de avaliação visual e funcional documentada.

O idioma original será inglês (en). A arquitetura deve permitir outros idiomas sem alterar IDs, saves ou lógica. Português brasileiro (pt-BR) é a primeira tradução proposta. Outros idiomas dependem de revisão editorial e capacidade de teste.

O escopo termina em uma versão candidata testada e acompanhada de evidências. Publicação na loja, despesas e compras reais ficam fora desta execução. Testes de cobrança dependem de ambiente autorizado do Google Play.

## Ponto de partida

A revisão 0.19 inclui Godot, demonstração web e servidor Node com SQLite. Há 21 posições de montagem, 16 provas e sistemas locais e online. O JSON contém 102 entradas de catálogo, incluindo variações e entradas técnicas. Esse número não equivale à quantidade de cortes artísticos distintos. O [estudo de referência](estudo-love-nikki.md) e a [validação atual](validacao-v0.19.md) descrevem evidências e limites.

Existem fluxos de campanha, arena, competição, eventos, receitas, tintura, maquiagem, casa e recursos sociais em diferentes graus de implementação. A auditoria inicial deve verificar cada fluxo no código e em execução. Não considerar um menu ou um teste unitário isolado como prova de conclusão.

### Regras invariáveis

- Preservar IDs de itens, missões, contas e transações, moedas, progresso e assinatura do aplicativo. IDs removidos tornam-se registros históricos, nunca são reutilizados.
- Migrações versionadas, cópias recuperáveis e testes com saves antigos antes de mudar esquemas. Rejeitar versões futuras desconhecidas sem sobrescrever.
- Servidor autoritativo para compras, inventário online, saldos, recompensas e classificação. Dados locais não comprovam propriedade paga.
- Mudanças econômicas transacionais e idempotentes. Sem mesclar saldos de dispositivos por soma.
- Arte e textos originais ou licenciados. Registrar origem e licença. Não reproduzir recursos da referência.
- Cada etapa registra código, testes, capturas, limitações e instruções de reprodução. Sem alegar validação em aparelho com base em execução headless.

## Matriz de entregas

| Área | Entrega necessária | Evidência de aceitação |
| --- | --- | --- |
| Provador | Figura visível, categorias laterais claras, grade de peças, busca, filtros, favoritos, prévia, desfazer, visuais salvos e retorno ao modo de origem | Montar blusa + parte de baixo + meias + sapatos + brincos + colar, trocar por vestido, recuperar a combinação e salvar |
| Roupas | Cortes independentes, encaixes, camadas, regras de exclusão e arte de cada posição | Folhas de composição de combinações representativas sem cortes ou deslocamentos indevidos |
| Criação | Receitas com materiais, quantidades, desbloqueio e caminhos até a origem | Fabricar, consumir uma vez, receber o item e recuperar após interrupção |
| Arena | Temas, atributos, habilidades, adversários, limites e placar explicado | Mesmo estado e semente geram o mesmo resultado; tentativas e recompensas são controladas pelo servidor |
| Resultados | Personagem em destaque, nota por componente, recompensa e ações de continuar ou revisar | Texto legível, retorno correto e recompensa única mesmo após repetição da requisição |
| Loja | Prévia, origem, preço, saldo, confirmação e histórico | Compra sem saldo recusada; repetição e falha não duplicam débito ou item |
| Maquiagem | Rosto, olhos e boca independentes conforme o modelo artístico, tons e prévia | Alinhamento em cabelos e tons de pele suportados, save e restauração |
| Competição pública | Tema, inscrição, votação, classificação, desempate, denúncias e encerramento | Votos válidos e únicos, inscrições congeladas na fase prevista, recompensas únicas e auditoria |
| História | Capítulos, cenas, escolhas, requisitos, provas e retomada | Percurso do início ao fim, bloqueios explicados e progresso recuperado |
| Eventos | Calendário, metas, loja temática e resgate | Horário do servidor, limites de início/fim e resgate idempotente |
| Tinturaria | Cores com prévia, elegibilidade, custo e reversão definida | Custo mostrado antes da confirmação, saldo correto e cor persistente |
| Associação | Entrada, saída, papéis, tarefas coletivas e recompensas | Permissões testadas, contribuições concorrentes corretas e trilha de auditoria |
| Casa | Espaço personalizável, seleção, posição e remoção de decoração | Editar, salvar, fechar e recuperar a composição sem duplicação |

## Sequência de execução

### 1. Auditoria e contratos

Inventariar telas, estados, serviços, catálogo, arte, fluxos e testes existentes. Classificar cada critério como verificado, parcial, ausente ou bloqueado. Vincular evidências a commits. Definir contratos de conteúdo, esquemas de save, APIs e critérios de qualidade. Capturar a linha de base no Godot e web.

Concluir com matriz rastreável dos 13 sistemas, testes reproduzíveis e lista de riscos. Não reimplementar recursos existentes sem verificar suas lacunas.

### 2. Dados, contas e segurança

Testar migração de todas as versões suportadas, corrupção, gravação interrompida, versão futura, backup e restauração. Exercitar duas sessões simultâneas, revisão desatualizada e escolha explícita entre cópias. Proteger credenciais, revogação e recuperação de conta. Separar progresso local de direitos e saldos online.

Concluir com testes de integração de conflito e repetição, recuperação de banco em ambiente isolado e verificação de que IDs e saldos permanecem íntegros. Validar HTTPS e dois aparelhos quando disponíveis. Definir política de retenção e acesso administrativo.

### 3. Provador e composição

Padronizar âncoras, ordem de desenho, máscaras, exclusões e compatibilidades. Implementar memória das peças separadas ao alternar vestidos, com possibilidade de desfazer. Permitir acessórios simultâneos em posições diferentes. Diferenciar peça equipada, prévia e propriedade. Preservar rascunho e rolagem ao navegar.

Validar no Godot e web com matriz de combinações e captura de figura inteira e detalhes. Incluir cabelos, mangas, cintura, meias e sapatos. Revisar o toque, foco, texto e navegação com inventário simulado grande. Medir custo de CPU, memória e renderização.

### 4. Direção artística e catálogo piloto

Definir proporções da personagem, paleta, traço, iluminação, resolução e formatos de arte. Produzir poucos conjuntos originais com silhuetas distintas, peças separadas e acessórios. Criar miniaturas consistentes e cenários próprios. Registrar origem e licença de cada recurso.

Aprovar uma folha de contato com combinações variadas e verificar transparência, recorte, alinhamento e contraste em telas pequenas. Variações de cor não substituem cortes distintos. Só ampliar o acervo após validar a estrutura.

### 5. História, avaliação e resultados

Revisar os 16 desafios existentes, diálogos, escolhas e requisitos. Integrar acesso ao provador contextual e retorno ao capítulo. Definir atributos, pesos e regras explicáveis para história e arena. Implementar tela visual de resultados e transição para a próxima ação. Garantir que o servidor valide a campanha online.

Concluir com percurso completo para jogador novo e save antigo, testes determinísticos de pontuação e falhas de energia ou propriedade. Verificar recompensa única após reconexão.

### 6. Oficina, tinturaria e economia

Conectar receitas a materiais, origem, prévia, custo e confirmação. Validar tintas por peça e persistência. Modelar entradas e saídas de moedas, energia e materiais. Simular sessões sem pagamento e verificar ausência de bloqueios de progressão. Usar transações e identificadores idempotentes.

Concluir com testes de recursos insuficientes, repetição, falha no meio da operação e saldo após sincronização. Registrar hipóteses de balanceamento e ajustar com testes de uso.

### 7. Loja e Google Play

Separar catálogo e preços localizados fornecidos pela loja de saldo e direitos verificados pelo servidor. Validar recibos, vínculo com conta, compras pendentes, consumíveis, repetição, estornos e reconciliação. Proteger segredos e registrar operações sem expor tokens.

Concluir primeiro com simuladores e testes de falha. A validação real requer produtos configurados, credenciais, faixa de teste e aparelho. Usar somente compras de teste autorizadas sem despesas. Registrar qualquer bloqueio e prosseguir com trabalho independente.

### 8. Competição, eventos e associação

Distinguir arena por atributos de competição por votos. Revisar etapas de inscrição, votação, fechamento, empates e histórico. Aplicar regras contra votos repetidos e abuso, moderação e apelação. Definir calendário de eventos e tarefas da associação com papéis e limites. Usar relógio do servidor para prazos online.

Concluir com testes de concorrência, virada de período, permissões, denúncia e resgate único. Exercitar duas contas isoladas e documentar operação de suporte.

### 9. Casa e navegação geral

Completar edição da casa com seleção, posicionamento, remoção e persistência. Definir mapa de navegação entre história, provador, arena, oficina, loja, competição, eventos, associação e casa. Preservar contexto e comportamento de Voltar. Dar indicação clara de ação indisponível e recuperação de erros.

Concluir com percurso de ponta a ponta e testes de ida e volta em cada destino. Verificar que fechar e reabrir preserva a casa e o visual.

### 10. Inglês e localização

Manter texto original em inglês com chaves estáveis. Separar textos da lógica e dos IDs, inclusive erros, acessibilidade, receitas, nomes e diálogos. Adotar catálogos de tradução no Godot, web e mensagens do servidor. Definir idioma padrão, seleção persistente e fallback para inglês. Prever pluralização, números, moedas e expansão de texto.

Revisar os textos existentes em português, criar a versão inglesa editorialmente e preparar pt-BR. Testar chaves ausentes, caracteres acentuados, texto longo e troca de idioma durante navegação. Idioma não altera regras, preços da loja ou dados salvos.

### 11. Acabamento e acessibilidade

Uniformizar hierarquia visual, ícones, espaçamento, estados selecionados, feedback, animações discretas e transições. Revisar telas em diferentes proporções, áreas de toque, contraste, foco, navegação por teclado e leitor de tela. Testar redução de movimento e mensagens de erro.

Comparar tarefas equivalentes com referências públicas e registrar diferenças. Revisão gráfica com renderizador real e teste Android são necessários para aprovar toque e acabamento. Capturas CPU servem para geometria preliminar.

### 12. Validação e candidata

Executar testes Godot, servidor, conteúdo e web em ambiente limpo. Fazer teste integrado de jogador novo, conta existente, falha de rede, save antigo, disputa, compra simulada e recuperação. Medir inicialização, memória, tempo de quadro e navegação em dispositivos representativos. Definir metas de desempenho a partir da linha de base e registrar aparelho e condições.

Gerar APK de teste quando o ambiente permitir. Validar atualização com mesmo pacote e assinatura apropriada, sem desinstalar dados existentes. Registrar limitações de assinatura de debug. Entregar relatório de resultados, hashes dos artefatos, versão, pendências e plano de rollback. Não publicar automaticamente.

## Critérios de encerramento

- Todos os itens críticos e altos da matriz têm evidência de aceitação ou bloqueio específico registrado. Bloqueios impedem declarar a entrega integral concluída.
- Testes automatizados passam e fluxos integrados são exercitados em Godot, servidor e web.
- Revisão visual cobre combinações, telas e idiomas com capturas reais quando disponíveis.
- Migração, recuperação e conflitos preservam IDs, moedas e progresso conforme os contratos.
- Segurança, cobrança em teste e operação têm evidências compatíveis com o ambiente disponível.
- A avaliação compara tarefas, composição e acabamento com referências documentadas. Qualquer diferença restante fica explícita.

## Riscos e dependências externas

Acesso a aparelhos, assinatura estável, conta de teste Google Play, credenciais do servidor e revisão humana de arte exigem preparação específica. Sem esses recursos, registrar o bloqueio e avançar nos testes independentes. A qualidade artística depende de produção e revisão de arte original. A referência pública não substitui uma sessão no jogo nem fornece licença para seus recursos.

Não há prazo fechado. Estimar esforço após auditoria de lacunas e revisão do catálogo piloto. Reavaliar o caminho crítico a cada etapa, mantendo commits pequenos e evidências por entrega.
