# Atelier Étoile 0.36 · recuperação de tentativas

Provas e duelos online aceitam um identificador de solicitação por conta. A repetição com o mesmo conteúdo retorna o resultado sem gastar energia ou conceder recompensas novamente. Reutilizar o identificador com outro conteúdo é recusado.

O cliente salva a solicitação antes de enviá-la e mostra tentativas pendentes na campanha. O jogador pode retomá-las após reiniciar o aplicativo. Uma solicitação que nunca chegou ao servidor será executada ao ser retomada. Clientes antigos sem identificador mantêm compatibilidade e não têm essa proteção.

## Validação

- Godot 4.8 headless · 15 testes aprovados.
- Servidor · 32 testes aprovados, incluindo repetição, isolamento e HTTP.
- Web · build, navegação e save aprovados.
- Conteúdo · 118 itens e 16 provas.

A perda de conexão em Android físico permanece pendente de teste.
