# Atelier Étoile 0.26 · sessões e carteira

A troca de conta invalida respostas pendentes da sessão anterior. A carteira aceita apenas respostas da conta atual e ignora revisões anteriores. O servidor mantém uma revisão crescente para alterações de saldo, inventário e dívida. Repetir uma compra verificada não incrementa a revisão.

A migração instala o controle de revisão em bancos existentes e preserva saldos e IDs. O número de revisão é opaco e pode avançar mais de uma vez na mesma transação.

## Validação

- Godot · dez testes aprovados, incluindo respostas fora de ordem e troca de conta durante aquisição.
- Servidor · 29 testes aprovados, incluindo migração de carteira, repetição e estornos simulados.
- Web · testes de save aprovados. O navegador não utiliza a carteira Google Play.
- Conteúdo e localização · 115 itens, 16 provas e 481 entradas.
- CPU do provador · mediana de 20,6 ms, p95 de 41,8 ms e zero nós órfãos nesta execução.

A integração com Google Play em aparelho, a conciliação com credenciais reais e a medição Android permanecem pendentes.
