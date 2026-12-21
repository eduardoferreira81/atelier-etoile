# Preservação de progresso

## Dispositivo

Desde a versão 0.5, o jogo usa uma chave estável e um formato de armazenamento versionado. Na primeira abertura, lê o save antigo sem alterá-lo. A próxima gravação cria o novo arquivo. O formato contém o estado de jogo completo e um checksum SHA-256 no Godot. A gravação prepara e verifica um arquivo temporário, preserva a geração anterior em `.bak` e só então substitui o principal.

Se o principal estiver corrompido ou ausente, o jogo tenta a cópia anterior. Uma versão futura desconhecida ou duas gerações inválidas bloqueiam a gravação. Arquivos danificados são preservados durante a recuperação. Uma cópia anterior pode perder as alterações realizadas depois dela. O checksum detecta corrupção acidental e não impede edição maliciosa.

O navegador usa a mesma estratégia com duas entradas no armazenamento local e checksum simples. A chave antiga permanece intacta. O navegador pode apagar seus dados conforme suas configurações, e arquivos HTML abertos em caminhos diferentes podem receber armazenamentos distintos.

As moedas locais, energia, materiais, peças, equipamentos, projetos, favoritos, visuais, tinturas, vitórias e controles diários são migrados. Os IDs de missões são estáveis. IDs desconhecidos de peças e missões e campos adicionais do jogo Godot são preservados para futuras versões. O mapeamento legado de índices deve permanecer congelado.

## Regras para futuras versões

- Nunca reutilizar IDs de itens ou missões. Manter a ordem de `LEGACY_MISSION_IDS` e alinhar `MISSION_IDS` com a lista atual de missões.
- Ao mudar a estrutura, incrementar a versão do esquema, adicionar migração e testar saves de todas as versões suportadas. Atualizar `GAME_VERSION` no leitor e testar a recusa de versões futuras.
- Manter o mesmo identificador Android `org.atelieretoile.dressup`, a mesma identidade de assinatura e aumentar `version/code` a cada publicação. Atualizações normais preservam os dados privados do aplicativo. Desinstalar ou limpar dados pode apagá-los.
- Testar atualização sobre instalação anterior em dispositivo, com a mesma assinatura. Os APKs de depuração da CI usam chaves temporárias e não servem para validar uma atualização de produção.

## Assinatura de produção

O workflow manual **Signed Android release bundle** prepara um AAB. Configure o ambiente protegido `production` e os segredos `ANDROID_RELEASE_KEYSTORE_B64`, `ANDROID_RELEASE_ALIAS` e `ANDROID_RELEASE_PASSWORD`. Guarde a chave de upload em cofre e configure o Play App Signing. O workflow não publica na loja. O número da versão em `export_presets.cfg` deve aumentar antes de cada release.

## Compras e recuperação

A carteira online e os itens comprados são registrados no servidor e podem ser consultados novamente ao conectar a mesma conta. O saldo local é separado. Para produção, implemente autenticação pública, recuperação de conta, backup automatizado do banco SQLite com restauração testada, conciliação de estornos e monitoramento. Sincronização completa de progresso entre dispositivos ainda não está implementada. Antes de prometer recuperação após desinstalação ou troca de aparelho, implemente snapshots de progresso autenticados com controle de versão e resolução de conflitos. Nunca aceite saldo pago enviado pelo cliente como autoridade.

## Testes

```bash
godot --headless --script res://tests/save_store_test.gd
node tests/save_store_test.js
```

Os testes cobrem migração, saldos, backup, corrupção, bloqueio de versões futuras e preservação de dados desconhecidos.
