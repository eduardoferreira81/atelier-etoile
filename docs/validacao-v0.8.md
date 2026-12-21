# Validação do Atelier Étoile · 21/12/2026

## Resultado

O catálogo contém 85 itens e 16 provas, com 10 conjuntos. A campanha online possui inventário, recursos e pontuação calculados pelo servidor. Os IDs existentes, a carteira paga e os saves locais foram preservados. A versão de exportação Android está preparada como 0.8.0, código 8.

A equivalência de qualidade com Love Nikki permanece sem comprovação. A versão ainda exige validação em aparelhos e serviços reais.

## Evidências locais

| Área | Resultado |
| --- | --- |
| Godot 4.8 | Seis testes passaram com `bash tools/test_godot.sh`, incluindo migração, recuperação, estilo, navegação e nós órfãos. O script também detecta erros de execução do Godot. |
| Servidor Node 24 | 14 testes passaram. Incluem HTTP com SQLite temporário, isolamento de contas, revisão de saves, campanha, votação, moderação, compras simuladas e estornos. |
| Web | Build HTML e testes de lógica, saves, renderização de HTML e navegação de histórias passaram. |
| Arte | Prévia rasterizada dos conjuntos Rosas e Safira e do Colar de Rosas revisada. A sobreposição na cintura e o encaixe do colar foram examinados. |
| CPU | Em 30 reconstruções headless do provador, a última execução mediu 14,8 ms de mediana e 36,2 ms no percentil 95, sem aumento de nós órfãos. Os tempos variam com a máquina e não medem GPU. |

## Critérios pendentes

| Prioridade | Validação necessária |
| --- | --- |
| Crítica | Instalar atualização assinada sobre versão anterior e restaurar entre dois Android reais, incluindo conflito e arquivos danificados. |
| Crítica | Configurar credenciais e faixa interna Google Play para validar preços, compra pendente, consumo, reconexão e estorno real. |
| Alta | Revisar composição de cabelo, casacos, joias e calçados em renderização Android e em telas pequenas. Medir memória, GPU, quadros e aquecimento. |
| Alta | Validar TalkBack, foco e navegação por gestos em aparelho. Testar a versão web em navegador real. |
| Alta | Operar HTTPS, backups externos restauráveis, privacidade, retenção, suporte e proteção contra abuso em ambiente de produção. |

O ambiente local não dispõe de SDK Android, aparelho, credenciais Google Play ou navegador conectado. Nenhum APK 0.8 foi exportado. O workflow de depuração está preparado para exportação quando houver ambiente apropriado. Nenhuma publicação na loja foi feita.
