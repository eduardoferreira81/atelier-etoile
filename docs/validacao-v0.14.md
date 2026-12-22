# Atelier Étoile 0.14 · habilidades por etapa

## Entregas

- A arena apresenta preparação, apresentação e finalização. Cada etapa oferece habilidades específicas e permite avançar sem usar uma habilidade. O jogador escolhe até duas no total.
- A tela informa o bônus previsto para as características do visual. A pontuação final continua calculada pelo servidor nas disputas online.
- O servidor valida a etapa de cada habilidade e a ordem das escolhas antes de consumir energia. Clientes anteriores continuam usando o formato de habilidades sem etapas.
- A web reproduz a seleção por etapas. O perfil Android está em 0.14.0, código 14.

## Validação

Godot 4.8 headless passou nos sete testes, incluindo a seleção e a navegação por etapas. Node 24 passou nos 20 testes do servidor, incluindo rejeição de etapas inválidas sem débito. O build HTML e os testes web de navegação, habilidades e saves passaram.

A construção do provador em CPU registrou mediana de 4,6 ms, p95 de 9,9 ms e zero nós órfãos na última execução. Essa medida varia e não mede GPU.

## Limites

As etapas são por turnos e não incluem uma janela de reação em tempo real. A validação visual da interface em execução, dos gestos e da GPU depende de ambiente gráfico ou aparelho Android. O SDK Android e as credenciais Google Play não estão disponíveis. A equivalência com Love Nikki ainda não foi comprovada. Não houve compra ou publicação na loja.

A matriz das 13 áreas e a prévia rasterizada estão em [0.12](validacao-v0.12.md).
