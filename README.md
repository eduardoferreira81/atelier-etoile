# Atelier Étoile 0.3

Jogo de moda 2D para Godot 4.8 e navegador, com foco em Android.

## Mundo

O mapa conecta Lúmen, Rosália e Vale de Jade. Rosália é liberada após a segunda prova de Lúmen e Vale de Jade após a quarta. Cada região nova oferece três provas, personagens narrativos, coleta e uma coleção com duas roupas.

As quatro roupas novas usam variações de cor das silhuetas existentes. Os cenários e o mapa são ilustrações novas. O catálogo contém 59 entradas, incluindo opções básicas e cenários.

## Android

O preset Android está incluído. Para gerar um APK de depuração no GitHub, abra Actions → Android debug APK → Run workflow. A rotina instala Godot, templates, Java e Android SDK, executa os testes e disponibiliza o APK como artefato se concluir. A rotina ainda precisa ser executada no GitHub para validar a exportação.

Para exportação local, consulte https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html e configure os templates da mesma versão do editor, SDK, JDK e keystore. Execute:

```sh
godot --headless --export-debug Android build/Atelier-Etoile-debug.apk
```

O APK de depuração usa uma chave de teste. Para distribuição, configure uma chave de lançamento privada fora do Git e gere um AAB assinado. Testes em aparelho físico permanecem necessários.

## Testes

```sh
godot --headless --editor --import --quit
godot --headless --script res://tests/region_test.gd
python3 web/build.py Atelier-Etoile-Jogar-v0.3.html
node tests/web_test.js Atelier-Etoile-Jogar-v0.3.html
```

O gerador web requer Python 3 e ImageMagick. Os saves web e Godot são independentes. O save Godot aceita o progresso da versão 0.2.

## Recursos

A energia recupera 1 ponto a cada 5 minutos até 30. Provas consomem 3 pontos e coleta consome 2. O presente diário concede 20 moedas por dia UTC. A nota combina pesos por categoria e correspondência de etiquetas de estilo. Recursos e progresso são salvos localmente.

## Testes

```sh
godot --headless --editor --import --quit
godot --headless --script res://tests/region_test.gd
```

Os testes cobrem catálogo, dez provas, aquisição, criação, salvamento e telas. A recuperação de energia é simulada.

## Android

O preset Android está incluído. A exportação foi tentada e requer templates do Godot 4.8, Android SDK com platform-tools, configuração Java e keystore de depuração. O ambiente de produção deste pacote não possui esses componentes. Nenhum APK foi gerado. Configure-os em Editor Settings > Export > Android e exporte em Project > Export.

## Demonstração web

O arquivo Atelier-Etoile-Jogar.html entregue separadamente funciona sem servidor e contém seus próprios recursos visuais. Abra-o em um navegador com JavaScript. O armazenamento local depende das permissões do navegador para arquivos locais. A versão web tem progresso independente do Godot.

Os arquivos em web/ contêm a lógica e o modelo HTML. A versão web usa os mesmos dados do catálogo e artes, com diferenças de renderização de cor entre CSS e Godot.

## Limitações

As artes são originais para o projeto. Encaixes de cabelo, joias e objetos ainda precisam de revisão visual em todas as combinações. O teste em aparelho Android e a exportação APK continuam pendentes. Não há multiplayer ou compras reais.


## Coleção e tinturaria

No provador, marque a peça equipada na categoria atual como favorita e filtre a lista por favoritos. Salve até 10 visuais e use Visuais para equipá-los ou excluí-los. Na Oficina, abra a Tinturaria para liberar cores de cabelo e calçado por 15 moedas cada. As cores desbloqueadas podem ser reutilizadas sem custo.

O save Godot versão 2 aceita arquivos da versão 1. A demonstração web preserva a chave de armazenamento anterior e adiciona os novos campos ao carregar. Os saves de Godot e navegador são independentes.

## Verificação

Após importar o projeto no Godot, execute os testes indicados acima. Para regenerar a demonstração web, instale Python 3 e ImageMagick (comando convert) e execute `python3 web/build.py caminho/Atelier-Etoile-Jogar-v2.html`. Depois rode `node tests/web_test.js caminho/Atelier-Etoile-Jogar-v2.html`.

O projeto é Godot/GDScript com preset Android. Ainda não inclui aplicativo Kotlin nativo nem APK validado em aparelho. A interface e os encaixes visuais precisam de revisão em dispositivos reais.

## Economia 0.4

O mapa oferece Economia, com arena, mercados especiais, recompensas diárias e loja online. A oficina inclui projetos liberados com selos. Consulte [economia e configuração de compras](docs/economia.md) para a pesquisa, preços propostos, instruções e limitações.

Testes do servidor com Node 24

```bash
node --test server/store.test.mjs
```

O navegador executa a economia local. As compras Google Play estão disponíveis apenas no Android configurado e exigem servidor e produtos cadastrados.

## Progresso e atualizações

A versão 0.5 inclui migração de saves, cópia de segurança e proteção contra sobrescrita de versões desconhecidas. Consulte [preservação de progresso](docs/progresso.md) para limites, assinatura Android e testes de atualização.
