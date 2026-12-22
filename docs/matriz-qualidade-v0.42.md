# Matriz de qualidade · 0.42

A referência estrutural é Love Nikki. A identidade visual e os recursos do Atelier são próprios. A equivalência artística e a qualidade em Android físico ainda não foram demonstradas.

| Área | Evidência verificável | Pendência |
| --- | --- | --- |
| Provador | `wardrobe_test`, `gallery_test`, prévias CPU 0.40 | Toque, legibilidade e GPU em Android |
| Roupas | Composição de blusa, parte de baixo, meias, sapatos e acessórios em Godot, servidor e web | Revisão de mais combinações e recortes |
| Criação | Simulação de progressão sem concessões e coleta online idempotente | Avaliação editorial do fluxo completo |
| Arena | Testes de fases, pontuação e repetição HTTP | Inspeção visual em aparelho |
| Resultados | `experience_test`, `http_integration_test` | Leitura em telas físicas |
| Loja | Prévia, confirmação e testes de propriedade | Google Play em faixa de teste autorizada |
| Maquiagem | `style_test`, composição web e shader | Tons de pele e inspeção GPU |
| Competição pública | `competition.test.mjs` e testes de API | Avaliação com jogadores reais |
| História | 16 provas na simulação local e online | Revisão narrativa e de ritmo |
| Eventos | Testes de calendário e resgate no servidor | Acompanhamento em operação prolongada |
| Tinturaria | Testes de cor, persistência e propriedade | Inspeção de cores em telas físicas |
| Associação | `association.test.mjs` | Avaliação social com contas independentes em uso real |
| Casa | Testes de posição, save e restauração | Toque e arraste em Android |

## Dados e contas

A integração HTTP Godot usa SQLite temporário e verifica tentativas recuperadas, migração de um save legado, conflito entre revisões e preservação da geração local anterior. Os dois aparelhos são representados por arquivos independentes. A recuperação em aparelhos distintos continua pendente.

Os IDs de catálogo e progresso são preservados. A carteira online e o inventário verificado são controlados pelo servidor. O progresso local continua separado.

## Limites

As prévias visuais são reconstruções CPU. Não há evidência de desempenho GPU, atualização de APK assinado ou cobrança nativa Google Play neste ambiente. Não foi feita publicação nem despesa.
