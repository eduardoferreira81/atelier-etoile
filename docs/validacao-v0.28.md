# Atelier Étoile 0.28 · maquiagem

Lábios, olhos e blush possuem cores e intensidades independentes. Os presets antigos continuam válidos. O editor oferece prévia, restauração e aplicação. O servidor valida e preserva os parâmetros enviados à competição.

O esquema Godot 9 preserva os campos anteriores. A prévia CPU foi usada para suavizar o blush após revisão do rosto.

## Evidência visual

[Composição de maquiagem](visual/v0.28/makeup.webp) e [parâmetros usados](visual/v0.28/makeup.json).

```sh
python3 tools/render_contact_sheet.py /tmp/makeup.webp --look separates blouse_teal skirt_rose lilac goldshoes palace makeup_coral --makeup-json docs/visual/v0.28/makeup.json
```

## Validação

- Godot · dez testes aprovados, incluindo parâmetros do shader e restauração.
- Servidor · 29 testes aprovados, incluindo parâmetros inválidos e histórico da competição.
- Web · build e testes aprovados.
- A prévia CPU aproxima o shader. A aparência em GPU, diferentes tons de pele e Android ainda precisa de revisão.
