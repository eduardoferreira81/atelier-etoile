# Atelier Étoile

Jogo de moda para Godot 4.8 e Android, com demonstração web independente.

O plano completo de entrega está em [docs/roteiro-jogo-completo.md](docs/roteiro-jogo-completo.md).

A validação atual e as pendências estão em [docs/validacao-v0.54.md](docs/validacao-v0.54.md).

A operação da nuvem, competição e critérios de lançamento estão em [docs/estrutura-v0.7.md](docs/estrutura-v0.7.md).

A estrutura, os fluxos disponíveis e os limites para produção estão em [docs/estrutura-v0.6.md](docs/estrutura-v0.6.md). A fonte de conteúdo é [content/game.json](content/game.json).

## Desenvolvimento

```sh
python3 tools/build_content.py --check
node tools/test_http_integration.mjs
godot --headless --editor --import --quit
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier.html
node tests/web_test.js /tmp/atelier.html
```

Para alterar o conteúdo, edite o JSON e execute `python3 tools/build_content.py`.

## Android e servidor

O workflow Android debug gera um APK de teste. O workflow de lançamento exige uma chave privada configurada no ambiente protegido do GitHub. Consulte [docs/economia.md](docs/economia.md) para a configuração de compras. O servidor de referência também oferece competição autenticada em rodadas semanais. Configure HTTPS no proxy e proteja o banco e as credenciais. Não publique o banco ou as chaves.


## Exportação Android local

Execute `bash tools/android_preflight.sh` para verificar os pré-requisitos locais. O script consulta os caminhos sem alterar a instalação. Configure os caminhos do SDK, JDK e keystore nas configurações de exportação do Godot. O workflow Android debug também verifica a assinatura do APK de teste. A execução desse workflow exige autorização para eventual consumo de minutos do GitHub Actions.

A matriz atual está em [docs/matriz-qualidade-v0.53.md](docs/matriz-qualidade-v0.53.md). Para reproduzir os testes automatizados execute `bash tools/validate_all.sh`.
