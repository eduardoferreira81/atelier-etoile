# Atelier Étoile 0.15 · visuais online por conta

## Entregas

- O provador online usa somente o inventário confirmado pela conta. Equipar online não altera o inventário ou o visual local.
- O visual pode ser salvo na conta e recuperado em outro aparelho conectado à mesma conta.
- O servidor valida todos os IDs e a combinação de vestido ou peças separadas. A revisão impede que uma sessão sobrescreva silenciosamente outra.
- Em conflito, a interface compara os dois visuais e permite manter a prévia, usar o visual da conta ou cancelar.
- Compras Google Play permanecem vinculadas ao inventário do servidor. Saves locais antigos são preservados.

## Validação

Godot 4.8 headless passou nos sete testes. Node 24 passou nos 21 testes, incluindo isolamento de contas, validação de peças e rejeição de revisão antiga. Os testes web de lógica e saves da 0.14 continuam aplicáveis à demonstração offline.

A medição de construção do provador em CPU registrou mediana de 5,8 ms, p95 de 39,5 ms e zero nós órfãos na última execução. Os tempos variam e não medem GPU.

## Limites

O perfil Android está em 0.15.0, código 15. O servidor e o aplicativo precisam ser atualizados juntos para usar o novo endpoint. A validação com dois aparelhos e credenciais reais permanece pendente. O ambiente não dispõe de SDK Android nem de tela gráfica funcional. Não houve compra nem publicação na loja.

A equivalência com Love Nikki permanece sem comprovação. A matriz das 13 áreas e a prévia rasterizada estão em [0.12](validacao-v0.12.md).
