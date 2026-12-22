# Atelier Étoile 0.20 · composição e localização

## Entregas

- O provador recupera blusa e parte de baixo anteriores ao alternar com vestido. A prévia não modifica a memória. A memória local é validada por propriedade e posição, e migra com o save de versão 7. A memória online fica isolada por conta e é salva no servidor junto à revisão do visual.
- Oito acessórios equipáveis foram adicionados com arte original gerada para o Atelier, transparência, miniaturas e âncoras próprias. Incluem presilha, brincos, cinto, pulseiras independentes, asas, máscara e leque. Seus preços em moedas são testados no servidor.
- Inglês é o idioma padrão da interface localizada. Português brasileiro pode ser selecionado no mapa ou na página web. A preferência fica separada do progresso.
- O catálogo de nomes e as 16 cenas possuem tradução inglesa. O catálogo de interface cobre categorias, navegação e parte das mensagens. Ainda há textos dinâmicos e telas com português fixo. O inglês integral e a revisão editorial permanecem pendentes.
- A inspeção de camadas agora inclui todas as 21 posições.

## Evidências

[Composição com acessórios](visual/v0.20/accessories.webp) é uma reconstrução CPU do compositor. A imagem usa uma combinação de teste. Ainda é necessário revisar alinhamento em outras roupas, cabelos e dispositivos. A arte foi gerada para o projeto e recortada em peças independentes.

- Godot 4.8 headless · oito testes aprovados.
- Servidor Node · 24 testes aprovados, incluindo aquisição e isolamento dos acessórios.
- Pacote PCK Godot exportado e iniciado em modo headless. O APK Android requer SDK e templates de exportação.
- Web · testes de save, navegação, tradução e restauração de peças aprovados.
- Medição CPU do provador · mediana 25,3 ms, p95 41,8 ms, zero nós órfãos nesta execução. Os resultados variam com a carga e não medem GPU.

## Reprodução

```bash
python3 tools/build_content.py --check
python3 tools/check_localization.py
godot --headless --editor --import --quit
bash tools/test_godot.sh
node --test server/*.test.mjs
node tests/save_store_test.js
python3 web/build.py /tmp/atelier-review.html
node tests/web_test.js /tmp/atelier-review.html
```

## Pendências

Revisar as demais telas em inglês, formatos numéricos e mensagens do servidor. Migrar nomes e diálogos para consulta direta por IDs de conteúdo quando a camada legada de apresentação for removida. Testar a composição com renderizador gráfico e Android. Sem validação real de compras, publicação ou equivalência completa com Love Nikki.
