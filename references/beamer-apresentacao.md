# Referência — LaTeX Beamer: apresentação de aula

Base canônica: `unidade1_media_7ano.tex` (fonte Montserrat/xelatex), `aula_pg.tex` (pgfplots/quadro-resumo), `proporcoes_7ano.tex` (Madrid). Em `C:\Users\Douglas\Downloads\atividades\`.

## Compilação

```powershell
xelatex -aux-directory=arquivos_auxiliares_latex arquivo.tex
xelatex -aux-directory=arquivos_auxiliares_latex arquivo.tex
```

Usar **xelatex** (Montserrat via `fontspec`, sem `inputenc`/`fontenc`). Cabeçalho:
```latex
% <Título> — Apresentação em Beamer (<série>)
% Autor: Prof. Douglas
% Compilação local: xelatex <arquivo>.tex (executar 2 vezes)
```

## Preâmbulo padrão

```latex
\documentclass[aspectratio=169]{beamer}
\usepackage{fontspec}
\setmainfont{Montserrat}[
  Path = C:/Users/Douglas/Downloads/Montserrat/static/,
  Extension = .ttf,
  UprightFont = *-Regular, BoldFont = *-Bold,
  ItalicFont = *-Italic, BoldItalicFont = *-BoldItalic
]
\setsansfont{Montserrat}[
  Path = C:/Users/Douglas/Downloads/Montserrat/static/,
  Extension = .ttf,
  UprightFont = *-Regular, BoldFont = *-Bold,
  ItalicFont = *-Italic, BoldItalicFont = *-BoldItalic
]
\usepackage[brazil]{babel}
\usepackage{amsmath,amssymb}
\usepackage{tikz}
\usepackage{pgfplots}
\pgfplotsset{compat=1.18}
\usepackage{booktabs}
\usepackage{array}
\definecolor{azulescuro}{RGB}{12,45,86}
\definecolor{laranja}{RGB}{243,130,33}
\definecolor{azulclaro}{RGB}{225,235,248}
\definecolor{laranjaclaro}{RGB}{253,234,220}
\usetheme{Madrid}
\setbeamercolor{structure}{fg=azulescuro}
\setbeamercolor{palette primary}{bg=azulescuro,fg=white}
\setbeamercolor{palette secondary}{bg=laranja,fg=white}
\setbeamercolor{palette tertiary}{bg=azulescuro!85!black,fg=white}
\setbeamercolor{frametitle}{bg=azulescuro,fg=white}
\setbeamercolor{title}{bg=azulescuro,fg=white}
\setbeamercolor{block title}{bg=azulescuro,fg=white}
\setbeamercolor{block body}{bg=azulescuro!8}
\setbeamercolor{block title example}{bg=laranja!90!black,fg=white}
\setbeamercolor{block body example}{bg=laranja!12}
\setbeamercolor{block title alerted}{bg=laranja,fg=white}
\setbeamercolor{block body alerted}{bg=laranja!10}
\setbeamertemplate{navigation symbols}{}

\newcommand{\resultado}[1]{\textbf{\alert{#1}}}
\newcommand{\fixacao}{\par\vskip0.4em\alert{\textbf{Resolva no caderno! Gabarito no próximo slide.}}\par\vskip0.4em}
\newcommand{\fazedia}[1]{\begin{exampleblock}{Frase do dia}#1\end{exampleblock}}

\title[<curto>]{<Título>}
\subtitle{<Disciplina — série>}
\author{Prof.\ Douglas}
\date{}
```

Se a fonte Montserrat mudar de pasta, ajustar `Path` nos dois `\set...font`. Não instalar no sistema; o `Path` aponta para os `.ttf`.

## Estrutura do deck

Uma `\section` por **aula**. Sequência invariável:

```
\begin{frame}\titlepage\end{frame}
\section{Aula N --- <título>}
frame "Objetivos da aula"  -> block BNCC (código + texto oficial) + exampleblock "O que vamos fazer"
frames de conteúdo         -> Definição -> Exemplo resolvido -> 2º exemplo
                              -> alertblock "Atenção!" (erro do aluno)
frame "Aula N --- Questões de fixação"  (alertblock por questão + \fixacao)
frame "Aula N --- Gabarito resolvido"   (exampleblock por questão, \resultado, \checkmark na conferência)
...
\section{Encerramento}
frame "Encerramento" -> \fazedia{...} + block "Para casa"
```

Tamanho: ~17 slides para aula dupla. Tabelas até 4 colunas/6 linhas; senão dividir. 2 colunas (`columns`) para gráfico + texto.

## BNCC no slide de objetivos

Sempre código completo + texto oficial entre aspas, em `block{Habilidade da BNCC}`. Confirmar via MCP `bncc` antes de citar (ver SKILL.md).

## Gráficos pgfplots

- Comparações: reta laranja tracejada × curva azul espessa, `legend pos=north west`, `grid=major`, `tick label style={font=\scriptsize}`.
- Tamanho típico em coluna: `width=7.0cm, height=5.6cm`.
- Eixos em português: `xlabel={$t$ (meses)}`, `ylabel={Montante (R\$)}`.
- Decimal com `{,}`, multiplicação `\cdot`, milhar `\,`: `R\$ 1\,000,00`.

## Conferência visual

Log limpo não garante ausência de overflow. Renderizar e inspecionar:

```powershell
xelatex -interaction=nonstopmode -halt-on-error arquivo.tex  # 2x
Select-String -Path arquivo.log -Pattern "^!|Overfull|Undefined control"
pdftoppm -png -r 90 arquivo.pdf "$env:TEMP\opencode\p"
```

Ler PNGs do título, tabela, gráfico e slides densos; ajustar o que transbordar.

## Evitar
- `multicols` no Beamer.
- `\checkmark` sem conta de conferência ao lado.
- Aspas retas; `---` no meio de texto corrido.
- Slide só com texto — sempre ter block/exampleblock/alertblock.
- Trocar paleta, tema `Madrid` ou fonte Montserrat.
- Compilar com `pdflatex`.
- Abrir PDF para conferir; ler o `.tex`.
