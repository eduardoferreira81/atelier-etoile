# Atelier Étoile 0.41 · integração Godot e servidor

O teste inicia um servidor Node com SQLite temporário e cria uma conta exclusiva de teste. O Godot consulta a carteira, recupera provas e duelos cuja resposta foi perdida, verifica energia e recompensas e repete uma coleta. Nenhuma compra real é executada.

O teste revelou uma tentativa de interpretar um registro vazio como JSON. O cliente agora verifica a presença do registro antes de interpretá-lo.

## Reprodução

```bash
node tools/test_http_integration.mjs
```

A variável `GODOT` pode indicar o executável Godot. O teste exige Node 24 e Godot 4.8.

## Validação

- Integração HTTP Godot e servidor · aprovada.
- Godot headless · 15 testes aprovados.
- Servidor · 32 testes aprovados.
- Web · build, navegação, composição e save aprovados.
- Conteúdo · 121 itens e 16 provas.

A integração usa loopback e uma base temporária. Rede móvel, Android físico e Google Play continuam pendentes.
