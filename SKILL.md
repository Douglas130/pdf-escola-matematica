---
name: pdf-escola-matematica
description: Use when o professor pedir para gerar PDF de material escolar de Matemática — lista de exercícios, atividade, avaliação/prova, apresentação de slides Beamer, ou atividade de pixel art para pintar por número — para turmas do Ensino Fundamental ou Médio, inclusive com adaptação curricular, letramento matemático, ou contexto de escola pública de Mato Grosso.
---

# PDF de Matemática para Escola — Prof. Douglas

Skill unificada para gerar materiais didáticos de Matemática em PDF, no estilo do Prof. Douglas (escola pública de MT). Cobre três formatos; escolha o formato pelo pedido e leia **apenas** a referência correspondente.

## Roteamento de formato

| Pedido | Formato | Referência | Compilação/geração |
|---|---|---|---|
| Lista de exercícios, atividade, avaliação/prova, adaptação curricular, letramento matemático | LaTeX `article` (A4) | [references/latex-lista-atividade-prova.md](references/latex-lista-atividade-prova.md) | `pdflatex` **2x** |
| Apresentação de slides, aula expositiva em Beamer | LaTeX `beamer` (16:9) | [references/beamer-apresentacao.md](references/beamer-apresentacao.md) | `xelatex` **2x** (Montserrat) |
| Pixel art, pintar por número, malha quadriculada com questões por cor | HTML/CSS + Chrome headless | [references/pixelart-html.md](references/pixelart-html.md) | `gerar_pdf.ps1` / `dividir_aluno_professor.ps1` |

Se o pedido misturar formatos (ex.: "lista e slides"), produza cada artefato no seu formato, compartilhando dados, gabarito e BNCC.

## Convenções compartilhadas (todos os formatos)

### Onde salvar e nomes
- Salvar em `C:\Users\Douglas\Downloads\atividades\` (raiz) ou na pasta do bimestre indicada. PDF ao lado do fonte, mesmo nome.
- Nome: minúsculas, sem acento, `_` separa palavras: `atividade_proporcoes.tex`, `aula_pg.tex`, `pixelart_media_amplitude_aluno.pdf`.
- Auxiliares LaTeX (`.aux`, `.log`, `.toc`, `.nav`, `.snm`, `.out`, `.synctex.gz`) **nunca soltos**: subpasta `arquivos_auxiliares_latex`. Usar `-aux-directory=arquivos_auxiliares_latex`. Não apagar.

### Paleta fixa — azul escuro + laranja
Nunca inventar outra paleta.

```latex
\definecolor{azulescuro}{RGB}{12,45,86}
\definecolor{laranja}{RGB}{243,130,33}
\definecolor{azulclaro}{RGB}{225,235,248}
\definecolor{laranjaclaro}{RGB}{253,234,220}
```

Semântica: **azul** = estrutura/definição/conteúdo; **laranja** = destaque/alerta/incógnita/resposta. Em HTML, usar os mesmos hex: `#0C2D56`, `#F38221`, `#E1EBF8`, `#FDEADC`.

### BNCC — verificação obrigatória (MCP `bncc`)
Nunca invente código ou texto de habilidade; nunca cite de memória. O MCP `bncc` (dados verificados, `dados-2026.08`) está exposto no Code Mode como `tools.bncc.*`.

- Confirmar código/texto/fonte: `tools.bncc.bncc_lookup({codigo:"EF07MA35"})`.
- Encontrar por tema: `tools.bncc.bncc_buscar({texto:"média estatística", componente:"MA", ano:7})`.
- Cobertura: `tools.bncc.bncc_listar({etapa:"EF", componente:"MA", ano:7})`.
- Anatomia: `tools.bncc.bncc_decodificar({codigo:"EM13MAT304"})`.

Citar código completo e texto oficial entre aspas no objetivo/slide de objetivos. Incluir fonte/página quando relevante.

### Gabarito é obrigatório
Todo material com pergunta tem resposta.
- Beamer: slide "Gabarito resolvido" logo após a fixação, passo a passo em `exampleblock`, resultado em `\resultado{...}`.
- Atividade/lista: seção final "Gabarito do professor"; na atividade adaptada, incluir `\item \textit{Objetivo:} ...` por folha.
- Prova: gabarito em página nova, tabela com letras.
- Pixel art: arquivo separado do professor (`*_professor.pdf`) com figura pintada, correspondência número→cor e resolução.

### Conteúdo e didática
- **Progressão**: definição/retomada → exemplo resolvido → 2º exemplo/contraexemplo → fixação → gabarito. Não entregar fórmula antes do exemplo.
- **Contexto MT/cotidiano**: feira, lanche, obra, lavoura, trator, transporte escolar rural, agronegócio, Chapada dos Guimarães, Cuiabá/Várzea Grande/Rondonópolis/Sinop. Nada de "livraria X".
- **Dados reais quando agregarem**: informar data e fonte no enunciado; conferir a conta antes do gabarito. Fontes úteis (sem chave): `https://economia.awesomeapi.com.br/json/last/USD-BRL` (câmbio), `https://servicodados.ibge.gov.br/api/v1/localidades/estados/MT/municipios`, `https://api.mathjs.org/v4/?expr=...` (conferência). Catálogos locais: `C:\Users\Douglas\Downloads\APIs_publicas_sem_chave_CORS.xlsx`, `C:\Users\Douglas\Downloads\public-apis_link_e_resumo.md`.
- **Erro típico do aluno**: destacar em `alertblock`/`Atenção!`.
- **Tabelas didáticas**: `booktabs` (`\toprule/\midrule/\bottomrule`), sem linhas verticais; exceção: cartão-resposta de prova.

### Auditoria de qualidade e naturalidade (obrigatória antes de entregar)

1. **Coerência comando × expressão.** Não pedir "reduza/organize/forma padrão" se a expressão já está pronta; se pedir, fornecer forma desorganizada. Ex.: $7 - 3x + 5x^2 = 0$, não $5x^2 - 3x + 7 = 0$.
2. **Rigor matemático/físico (zero rascunho).** Resolver cada exemplo/questão/gabarito passo a passo antes do código final. Sem anotações mentais, sem inconsistência (mesma gravidade, etc.). Números exatos nos exemplos iniciais. Não cobrar conceito antes de ensinar.
3. **Voz natural de docente.** Direta, clara, objetiva. Sem clichês/enchimento de IA, sem introduções mecânicas, sem conectores repetidos ("além disso", "por outro lado", "em suma"). Contexto local sem soar promocional.

### Conferência antes de entregar
- Não abrir PDF existente para "conferir"; ler o fonte.
- LaTeX: compilar 2x; checar log por `^!|Overfull|Undefined control`. Para Beamer, renderizar com `pdftoppm` e inspecionar slides densos.
- Pixel art: conferir nº de páginas e cores com `scripts/conferir_pdf.py`; abrir PNG de conferência.
- Entregar com caminhos claros; no pixel art, entregar os dois PDFs (aluno e professor).
