# Matriz de qualidade · 0.59

A referência é a estrutura de Love Nikki. A equivalência artística integral continua sem comprovação. A validação automatizada cobre os fluxos implementados. A versão 0.59 acrescenta preservação de referências desconhecidas em saves.

| Área | Evidência atual | Aceitação ainda pendente |
| --- | --- | --- |
| Provador | Testes Godot e web de categorias, prévia, busca, favoritos e navegação lateral por toque em 0.54 e 0.57 | Toque e legibilidade em Android |
| Roupas | Blusa, colete, calça, saia, saia-short, meias, calçados e casaco independentes. Prévia CPU 0.58 e ordem de mãos e asas testada | Revisão gráfica de combinações e recortes |
| Criação | Simulação de 16 provas sem compras e testes de materiais e coleta | Avaliação de ritmo por jogadores |
| Arena | Testes de fases, pontuação e repetição HTTP | Avaliação visual e interação em aparelho |
| Resultados | Pontuação por critério, dados autoritativos e recuperação HTTP | Legibilidade em telas físicas |
| Loja | Testes de saldo, propriedade, verificação e estorno simulado | Compra de teste Google Play autorizada |
| Maquiagem | Testes de cor, intensidade e persistência | Inspeção de shader e tons em GPU |
| Competição pública | Votação, moderação, apuração, resgate único e classificação paginada | Uso simultâneo por jogadores reais |
| História | 16 provas, escolhas e progressão simulada | Revisão narrativa com jogadores |
| Eventos | Calendário UTC, objetivos e resgate no servidor | Operação prolongada |
| Tinturaria | Testes de custo, cor e persistência | Inspeção visual em telas físicas |
| Associação | Testes de permissões, contribuição e recompensas | Cooperação real entre contas |
| Casa | Testes de posicionamento e restauração | Arraste e toque em Android |

## Dados e recuperação

Testes cobrem migração de saves, cópias anteriores, conflitos entre duas simulações de aparelho, repetição de tentativas e acesso opcional cifrado. A carteira e o inventário online são autoritativos no servidor. O progresso local usa cópias de nuvem com revisão explícita.

## Reproduzir

Execute `bash tools/validate_all.sh` com Godot 4.8, Node 24, Python, Pillow e ImageMagick disponíveis. O roteiro grava os logs em um diretório temporário ou em `ATELIER_VALIDATION_DIR`. Para o diagnóstico Android execute `bash tools/android_preflight.sh`.

Os testes de migração incluem retenção de referências desconhecidas e recuperação de favoritos elegíveis. A exportação local falhou por ausência de template Android, SDK, JDK completo e keystore configurado. O workflow de debug está preparado, sem execução nesta revisão. Nenhuma compra, publicação ou despesa foi realizada.
