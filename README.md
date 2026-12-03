# pdf-escola-matematica

Skill unificada para gerar **PDFs de materiais de Matemática para escola** no estilo do Prof. Douglas (escola pública de Mato Grosso). Consolida três fluxos que antes viviam em skills separadas:

| Formato | Uso | Geração |
|---|---|---|
| **LaTeX `article`** | Listas de exercícios, atividades, avaliações/provas, adaptação curricular, letramento matemático | `pdflatex` (2x) |
| **LaTeX `beamer`** | Apresentações de aula (slides 16:9) com Montserrat, tema Madrid e paleta azul/laranja | `xelatex` (2x) |
| **Pixel art HTML** | Atividade "pintar por número" com malha quadriculada, questões por cor e gabarito separado | Chrome headless (`scripts/`) |

## Estrutura

```text
pdf-escola-matematica/
  SKILL.md                              # entrada da skill: roteamento + convenções compartilhadas
  references/
    latex-lista-atividade-prova.md      # article: lista/atividade/prova/adaptação
    beamer-apresentacao.md              # beamer: slides, Montserrat, pgfplots
    pixelart-html.md                    # HTML+Chrome: malha, regras de ouro, pipeline
  scripts/
    extrair_pixelart.ps1                # extrai malha da imagem e gera mapa/PNG de conferência
    gerar_pdf.ps1                       # HTML -> PDF A4 via Chrome headless
    dividir_aluno_professor.ps1         # gera *_aluno.pdf e *_professor.pdf a partir de um HTML
    conferir_pdf.py                     # confere nº de páginas e cores de preenchimento no PDF
```

## Instalação (OpenCode)

Copie a pasta para o diretório de skills do OpenCode:

```powershell
Copy-Item -Recurse . "$env:USERPROFILE\.config\opencode\skills\pdf-escola-matematica"
```

A skill passa a ser carregada quando o pedido envolver geração de PDF/material escolar de Matemática (listas, provas, atividades, slides Beamer, pixel art).

## Convenções compartilhadas

- **Paleta fixa**: azul escuro `#0C2D56`, laranja `#F38221`, azul claro `#E1EBF8`, laranja claro `#FDEADC`.
- **BNCC verificada**: confirmar código/texto pelo MCP `bncc` (`bncc_lookup`, `bncc_buscar`, `bncc_listar`) antes de citar. Nunca inventar código.
- **Gabarito obrigatório** em todo material com pergunta.
- **Contexto MT/cotidiano**: feira, lavoura, transporte escolar rural, Cuiabá/Sinop/Rondonópolis/Chapada etc.
- **Auditoria antes de entregar**: coerência comando×expressão, rigor matemático (zero rascunho), voz natural de docente.

## Origem

Unificação das skills locais:
- `atividades-matematica-latex`
- `apresentacoes-beamer-matematica`
- `pixelart-atividade-matematica`
