# Validação 0.59

A migração preserva referências de conteúdo desconhecido em um arquivo interno do save. Peças desconhecidas não são equipadas nem concedidas. O arquivo retém escolhas, eventos, favoritos, visuais, receitas, decoração e personalizações para recuperação. Quando o catálogo passa a reconhecer os registros, a restauração tenta recuperar os dados elegíveis, respeitando a propriedade e os valores atuais.

O teste de save cobre duas gravações consecutivas, referências desconhecidas e recuperação de um favorito reconhecido. Também verifica que um item sem propriedade continua pendente. O visual da blusa está em [0.58](validacao-v0.58.md).

A matriz atualizada dos 13 itens está em [matriz-qualidade-v0.59.md](matriz-qualidade-v0.59.md).

O roteiro `tools/validate_all.sh` cobre Godot, servidor, HTTP, web e verificações de conteúdo. A validação Android em aparelho e a equivalência artística integral com Love Nikki permanecem pendentes. Não houve publicação, compra real ou despesa.
