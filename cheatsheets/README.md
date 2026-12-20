# Quick-reference materials / Guias de referência rápida

API index updated against `NAMESPACE` in the 0.4.0 consolidation (157/157 exports; the 12 functions new in 0.4.0 have no guide page yet -- see below). / Índice da API atualizado contra o `NAMESPACE` na consolidação 0.4.0 (157/157 exports; as 12 funções novas da 0.4.0 ainda não têm página nos guias -- ver abaixo).

## Current / Atual

- [English PDF](current/agriFormFlow_guide_en.pdf) and [English HTML](current/agriFormFlow_guide_en.html).
- [Português brasileiro PDF](current/agriFormFlow_guia_pt-BR.pdf) e [HTML](current/agriFormFlow_guia_pt-BR.html).
- [Bilingual API index / Índice bilíngue](current/api_index_11B.csv): 157 exports (145 from 0.3.0 with page references, plus the 12 new in 0.4.0 with blank page pending guide regeneration).
- `current/infographics/en/` and `current/infographics/pt/`: 20 vector SVG and 20 PNG at 300 dpi per language, corresponding to the guide pages. The selection page is also supplied separately at 600 dpi in both languages.
- `current/guide_content_11B.json`: curated bilingual content, R examples, workflows and mathematical expressions. `../tools/generate_guides_11B.py`: reproducible generator (Python, ReportLab, Matplotlib, svglib, PyMuPDF and locally installed DejaVu fonts). Fonts are not distributed separately.

**Declared gap (0.4.0):** the PDF/HTML guides and infographics below still cover the 145 exports of 0.3.0; they were not regenerated in the 0.4.0 consolidation to avoid unreviewed churn in curated bilingual content. The 12 new functions are documented in their Rd pages, vignette `v15-design-quality-nonresponse` and the API index above. / **Lacuna declarada (0.4.0):** os guias PDF/HTML e infográficos abaixo ainda cobrem os 145 exports da 0.3.0; não foram regenerados na consolidação 0.4.0 para evitar churn não revisado no conteúdo bilíngue curado. As 12 funções novas estão documentadas nas Rd, na vinheta `v15-design-quality-nonresponse` e no índice acima.

All examples use existing package interfaces and synthetic examples. The documentation is not a substitute for the function help or full vignettes. Package examples and vignettes are executed in the Phase 2/3 validation environment (see `validation/`).

Os exemplos usam as interfaces existentes e bases sintéticas do pacote. Os guias não substituem a ajuda das funções ou as vinhetas completas. Exemplos e vinhetas do pacote são executados no ambiente de validação das Fases 2/3 (ver `validation/`).

## Historical / Histórico

The following two 10-page PDFs are retained byte-for-byte for provenance; they do not describe the full current API. Use the guides above for the development version.

Os dois PDFs de 10 páginas abaixo foram mantidos integralmente para preservar a documentação histórica. Eles não abrangem a API atual. Utilize os guias acima para a versão de desenvolvimento.

- `agriFormFlow_Cheatsheet.pdf`
- `agriFormFlow_0.2.0_New_Functions_Infosheets.pdf`

## Rebuild / Regeneração

From the source repository root / Na raiz do repositório:

```sh
python tools/generate_guides_11B.py
python validation/verify_static_11B.py /path/to/11A_source.zip
```

Set `AFF_GUIDE_FONTS` to a directory containing the locally installed DejaVu font files if the default Linux path is unavailable. Set `AFF_GUIDE_PNG_DPI=300` for the distributed page PNGs; the selection PNGs are always rendered at 600 dpi.
