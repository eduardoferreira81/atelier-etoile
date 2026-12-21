# Atelier Étoile

Jogo de moda para Godot 4.8 e Android, com demonstração web independente.

A operação da nuvem, competição e critérios de lançamento estão em [docs/estrutura-v0.7.md](docs/estrutura-v0.7.md).

A estrutura, os fluxos disponíveis e os limites para produção estão em [docs/estrutura-v0.6.md](docs/estrutura-v0.6.md). A fonte de conteúdo é [content/game.json](content/game.json).

## Desenvolvimento

```sh
python3 tools/build_content.py --check
godot --headless --editor --import --quit
godot --headless --script res://tests/region_test.gd
godot --headless --script res://tests/save_store_test.gd
godot --headless --script res://tests/style_test.gd
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier.html
node tests/web_test.js /tmp/atelier.html
```

Para alterar o conteúdo, edite o JSON e execute `python3 tools/build_content.py`.

## Android e servidor

O workflow Android debug gera um APK de teste. O workflow de lançamento exige uma chave privada configurada no ambiente protegido do GitHub. Consulte [docs/economia.md](docs/economia.md) para a configuração de compras. O servidor de referência também oferece competição autenticada em rodadas semanais. Configure HTTPS no proxy e proteja o banco e as credenciais. Não publique o banco ou as chaves.
