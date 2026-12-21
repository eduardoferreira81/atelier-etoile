# Estrutura do Atelier Étoile 0.6

## Objetivo

O catálogo é conteúdo. O provador, a progressão, a economia e a persistência são sistemas reutilizáveis. O critério de avanço é completar o ciclo com poucas peças antes de ampliar o acervo.

## Conteúdo

A fonte é `content/game.json`. Cada peça tem ID permanente, categoria, arquivo, origem, preço e etiquetas. Receitas, provas, requisitos, regiões, conjuntos e ordem das camadas ficam no mesmo arquivo. Os seis primeiros slots mantêm compatibilidade com saves anteriores. Os sete adicionais permitem peças separadas, casaco, maquiagem, acessórios de cabeça, meias e mãos.

1. Adicione a arte em `art/layers/` com fundo transparente e dimensões alinhadas à base.
2. Cadastre um ID novo em `CATALOG`. Use `slice` apenas quando a arte for compartilhada e `anchor` para acessórios posicionados. As etiquetas são usadas na avaliação por estilo.
3. Acrescente receitas e condições de acesso quando necessárias. Use IDs existentes para as dependências de missões.
4. Execute `python3 tools/build_content.py` para gerar as constantes do Godot. Execute novamente com `--check` na validação.
5. Gere a versão web com `python3 web/build.py caminho.html`. O comando requer ImageMagick.
6. Teste no provador, na ficha, na disputa e no resultado. Confira encaixe e legibilidade em telas reais.

Nunca reutilize um ID para outra peça. Ao retirar conteúdo, mantenha os IDs reconhecíveis ou forneça uma migração explícita. As camadas são ordenadas pelo campo `layer`. O modelo atual mantém os 13 slots e as regras de exclusão entre vestido e peças separadas como contrato de compatibilidade.

## Fluxos disponíveis

| Fluxo | Estado |
| --- | --- |
| Provador e composição | Camadas, alternativas, favoritos e até dez visuais salvos |
| Mercado e oficina | Prévia antes de adquirir, receitas, projetos, recursos e moedas |
| Exploração | Regiões, bloqueios, coleta, provas e recompensas |
| Provas | Pontuação por correspondência ou etiquetas ponderadas; resultado visual |
| Arena local | Adversário de treino, limites e recompensas locais |
| Competição online | Rodadas semanais, envio e voto autenticados no servidor de referência |
| Persistência | Save local versionado, checksum, cópia anterior, migração e bloqueio de versões futuras |
| Compras | Integração Google Play e registro de compras no servidor de referência |

## Limites e critérios de produção

- As novas blusas e partes de baixo de demonstração usam recortes da mesma arte. Substitua por ilustrações próprias e valide todos os encaixes, especialmente cabelo, casacos, calçados e maquiagem.
- A competição aceita peças iniciais ou de compra online verificadas pelo servidor. O progresso local ainda não é uma prova de propriedade online. Para liberar peças obtidas jogando, implemente inventário autoritativo e sincronização autenticada.
- O servidor usa contas provisionadas manualmente. Faltam cadastro, recuperação de conta, moderação, classificação pública e operação de eventos com resultados e recompensas persistentes. A votação usa o horário do servidor e impede voto próprio ou duplicado por conta. Contas múltiplas ainda exigem controles de abuso.
- O save local tem migração e recuperação, mas ainda não oferece sincronização em nuvem ou resolução de conflitos entre aparelhos. Valide uma atualização Android assinada com a mesma chave em aparelho físico.
- As compras reais exigem produtos e credenciais Google Play, servidor HTTPS e validação em faixa de testes. O pacote de depuração não comprova a cobrança real.
- Para lançamento, conclua a revisão visual em dispositivos, acessibilidade, testes de desempenho, telemetria consentida, suporte, privacidade e testes de restauração.

## Verificação local

```sh
python3 tools/build_content.py --check
godot --headless --editor --import --quit
godot --headless --script res://tests/region_test.gd
godot --headless --script res://tests/save_store_test.gd
godot --headless --script res://tests/style_test.gd
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier.html
node tests/web_test.js /tmp/atelier.html
```

A versão web é uma demonstração local independente. O Android oferece a conexão com o servidor. Os saves das duas versões não são compartilhados.
