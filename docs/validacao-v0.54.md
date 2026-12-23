# Validação 0.54

O provador ganhou uma disposição para toque em dispositivos móveis. A lateral alterna entre categorias e peças, mantém a personagem visível e oferece busca, ordenação e favoritos. O botão Voltar retorna às categorias antes de sair do provador. A disposição de desktop permanece disponível.

Os testes Godot cobrem a troca de categoria, busca e retorno. O roteiro `tools/validate_all.sh` passou integralmente, incluindo 16 suítes Godot, 38 testes de servidor, integração HTTP e web.

As prévias [categorias](visual/v0.54/wardrobe_touch_categories.webp) e [peças](visual/v0.54/wardrobe_touch_items.webp) foram reconstruídas em CPU a partir da geometria do Godot. Não são capturas de GPU nem validam toque em aparelho.

A exportação Android e a compra Google Play seguem sem validação em dispositivo. Os pré-requisitos locais estão descritos em [0.52](validacao-v0.52.md). A equivalência artística integral com Love Nikki permanece sem comprovação. Não houve publicação ou despesa.
