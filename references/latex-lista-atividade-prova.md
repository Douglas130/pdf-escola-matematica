# Referência — LaTeX `article`: lista, atividade, avaliação

Base: `template_lista_exercicios.tex` (lista) e `atividade_proporcoes.tex` (atividade adaptada) em `C:\Users\Douglas\Downloads\atividades`.

## Compilação

```powershell
pdflatex -aux-directory=arquivos_auxiliares_latex arquivo.tex
pdflatex -aux-directory=arquivos_auxiliares_latex arquivo.tex
```

Cabeçalho do `.tex`:
```latex
% <Título> — <série> (<contexto>)
% Autor: Prof. Douglas
% Compilação local: pdflatex <arquivo>.tex (executar 2 vezes)
```

## Preâmbulo base

```latex
\documentclass[12pt, a4paper]{article}
\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage[brazil]{babel}
\usepackage{amsmath,amsfonts,amssymb}
\usepackage{geometry}
\usepackage{enumitem}
\usepackage{tikz}
\usepackage{xcolor}
\usepackage{booktabs,tabularx,array}
\definecolor{azulescuro}{RGB}{12,45,86}
\definecolor{laranja}{RGB}{243,130,33}
\definecolor{azulclaro}{RGB}{225,235,248}
\definecolor{laranjaclaro}{RGB}{253,234,220}
```

Margens típicas: `2cm` (lista/atividade), `0.85cm` (paisagem 4 colunas), `1.0cm` (prova). `\geometry` sempre explícito. `\setlength{\parindent}{0pt}`.

## Macros reutilizáveis

### Lista de exercícios
```latex
\newcommand{\Escola}{ESCOLA ESTADUAL JOAQUIM NUNES ROCHA}
\newcommand{\DisciplinaAno}{Matemática — 7º Ano}
\newcommand{\TituloLista}{Lista de Exercícios — Título do Assunto}
\newcommand{\EspacoResposta}{\vspace{2.5cm}}
```
Cabeçalho/rodapé com `fancyhdr`: escola à esquerda, disciplina à direita; `Professor(a): ____` e `Data: ____` no rodapé; regras de 0.4pt.

### Atividade adaptada
```latex
\newcommand{\resposta}{...} % caixa laranja para escrever
\newcommand{\lacuna}{\underline{\hspace{1.8cm}}}
\newcommand{\opcoes}[2]{...}
\newcommand{\tituloatividade}[1]{...}
\newcommand{\frasedodia}[1]{...}
\newcommand{\folha}[2]{...}
% ambiente caixaazul: "Hoje eu vou aprender:"
```
Tipografia: `\renewcommand{\familydefault}{\sfdefault}`, `\onehalfspacing`, `\parindent=0pt`, `\parskip=6pt`.

### Avaliação/prova
`\usepackage{multicol}`, `\columnseprule`, `\pagestyle{empty}`, fonte `\large`, 2 colunas. `\ValorQuestao` com `\hfill\textbf{(1,0 ponto)}`. Alternativas A–D com `\Large$\bigcirc$`. Cartão-resposta em tabela ao fim; gabarito em página nova.

## Estruturas

### Lista de exercícios
- `\section*` por bloco.
- Itens curtos: `\begin{multicols}{3}` com `enumerate[label=(\alph*)]`.
- Enunciado longo: **sem colunas**, `enumerate[label=\arabic*.]` + `\EspacoResposta`.

### Atividade adaptada (uma folha por dia)
```
\folha{Dia N}{Título curto}
\begin{caixaazul}\textbf{Hoje eu vou aprender:} ...\end{caixaazul}
\textbf{Veja o exemplo:}
Atividade 1 / 2 / 3
\frasedodia{...}
\newpage
```
Falar em 1ª pessoa com o aluno. Frase do dia com ideia-chave em negrito.

### Avaliação
2 colunas com linha vertical. Cartão-resposta obrigatório (`\hline`, `\renewcommand{\arraystretch}{1.4}`). Gabarito: `\Large\textbf{Gabarito do Professor}` + tabela `1-B & 2-C ...`.

## Desenhos TikZ
Criar `\newcommand` por objeto no preâmbulo (ex.: `\caderno`, `\setassobe`); chamar no corpo. Geometria com `\coordinate` e `\node`. Tabelas/regra de três em TikZ com estilos `grade/cabec/seta`:

```latex
\tikzset{
  grade/.style={draw, rounded corners=2pt, minimum width=2.4cm, minimum height=0.8cm, font=\small},
  cabec/.style={grade, fill=azulescuro, text=white, font=\small\bfseries},
  seta/.style={-latex, laranja, very thick}
}
```

## Adaptação curricular / Needs
Recolorir e desdobrar enunciados até ficarem acessíveis: apoio visual constante (desenho+tabela+texto), `\opcoes` de dois itens, `\lacuna` curto, `\resposta` com 1.4cm, fonte `\large`, `\onehalfspacing`. Nunca adaptar só trocando palavras; reduzir a carga de leitura.

## Letramento matemático
7 atividades que partem de texto real, propaganda, tabela, lista de dados, gráfico a construir, estimativa e leitura crítica. Última pergunta: "Essa informação é suficiente para ser considerada verdadeira? Justifique."

## Evitar
- `\multicols` para enunciado longo.
- Gabarito só com letra na atividade adaptada (incluir objetivo pedagógico da folha).
- Aspas retas; usar `` ` `` e `'` do LaTeX.
- `---` em texto corrido (reservar para títulos/separadores de seção).
- Abrir PDF existente para conferir; ler o `.tex`.
- `\checkmark` sem justificativa ao lado da conta.
- Tabelas com linhas verticais no material didático (exceto cartão-resposta).
