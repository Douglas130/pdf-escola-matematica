# Referência — Pixel art HTML + Chrome: pintar por número

Gera atividade A4 em preto e branco onde o aluno resolve uma questão por cor e pinta a malha. O **número escrito em cada quadradinho é a resposta** da questão daquela cor.

Scripts em `scripts/` (desta skill): `extrair_pixelart.ps1`, `gerar_pdf.ps1`, `dividir_aluno_professor.ps1`, `conferir_pdf.py`.

## Regras de ouro (obrigatórias)

1. **Sem nome de escola.** Cabeçalho: título, série, nome/turma/data.
2. **Preto e branco na impressão.** Sem cor pré-impressa no desenho.
3. **Nada pré-pintado, nem preto.** Todos os quadradinhos a pintar ficam em branco.
4. **Número na célula = resposta da questão daquela cor.** Mesma cor → mesmo número. Vale também para branco/fundo. Não usar legenda 1-2-3.
5. **Grade e números em tom normal, escuro, sem negrito.** Linhas: `gap:1px` com `background:#444` no `.grid` (1px uniforme). Números: `#222`, `font-weight:400`, ~8px. Cinza claro/0.5px não saem na impressora.
6. **Não entregar resposta na caixa "Como fazer".** Explicar processo sem exemplo numérico.
7. **Uma questão por cor, inclusive preto e branco**, cada uma com quadradinho de resultado.
8. **Gabarito em folha separada** para o professor.
9. **Sem "Legenda para pintar" numerada.**
10. **Dois arquivos separados:** `..._aluno.pdf` e `..._professor.pdf` (1 página cada).
11. **Professor vê figura pintada com os mesmos números do aluno.** Miniatura pintada (`#figprof`) com cores reais e número em cada quadradinho; correspondência número→cor.
12. **Cada questão traz os dados na própria frase.** Na malha B&W o aluno não localiza cor sem a resposta — não pedir "procure os quadradinhos azuis". Formato:

> *3) Azul (amplitude). Os quadradinhos azuis aparecem nas colunas (x): 9, 13, 8, 11, 14, 10 e 12. Procure a menor e a maior coluna e calcule a amplitude.* → 14 − 8 = **6**

- Listar valores em **ordem embaralhada** (ordem de aparição), nunca crescente.
- Para preto/branco com muitos pontos, listar só as **colunas/linhas distintas**.

## Pipeline

### 0) Imagem
Salvar a pixel art em `C:\Users\Douglas\Downloads`. Ideal: grade visível, quadrados grandes (~1080×1080).

### 1) Extrair malha
```powershell
& "<skill>/scripts/extrair_pixelart.ps1" `
  -Imagem "C:\Users\Douglas\Downloads\NOME.jpg" `
  -Mapa   "$env:TEMP\opencode\pixart\mapa.txt" `
  -Recon  "$env:TEMP\opencode\pixart\recon.png"
```
- Detecta grade (mínimos quadrados), amostra centro, classifica cor mais próxima, gera mapa ASCII + PNG de conferência.
- **Sempre abrir/comparar o PNG reconstruído com o original.** Magenta (`?`) = cor fora da paleta.
- Ajustes: `-X0 -Dx -Y0 -Dy -N` manual; `-Paleta "Y=255,212,0|O=255,158,18"` para cores próximas (comum no amarelo/dourado JPEG).
- Eixos: origem no canto inferior esquerdo, `x`=coluna, `y`=linha, 1..N.

### 2) Montar HTML
Arquivo A4 com CSS de impressão. Marcar `<body class="__MODO__">` e partes `so-aluno`/`so-professor`. O script de divisão troca `__MODO__` por `aluno`/`professor`.

Pontos críticos do template:
- `ART`: array de strings, uma por linha, **de cima para baixo** (`ART[0]` = `y=N`). Gerar do mapa ASCII.
- `ANS = {R:16,...}` mapeia letra→resposta. Mesma resposta em toda célula daquela cor.
- Grid: `grid-template-columns: 15px repeat(N, CELLpx); gap:1px; background:#444;` (linha 1px uniforme). `CELL=17` costuma caber 23×23 + 8 questões em 1 página.
- Rótulos: `y` à esquerda (`N-j`), `x` embaixo, canto sup. esq. vazio.
- Figura pintada do professor (`#figprof`): mesma malha, fundo = cor real (`PAL`), número com contraste (`COR`), tamanho menor (ex.: `C2=13`).

Paleta padrão do HTML (ajustar conforme imagem): `W #ffffff, K #141414, R #e02b2b, G #22b14c, B #0f6fd6, P #f7c9a3, Y #ffd400, O #ff9e12`.

### 3) Gerar os dois PDFs
```powershell
& "<skill>/scripts/dividir_aluno_professor.ps1" `
  -Html "$env:TEMP\opencode\pixart\pixelart.html" `
  -PastaSaida "C:\Users\Douglas\Downloads\atividades" `
  -Nome "pixelart_media_amplitude"
```
Gera `*_aluno.pdf` e `*_professor.pdf`. Usa Chrome headless com `--user-data-dir` próprio (evita conflito com Chrome aberto), `--no-pdf-header-footer`, `--virtual-time-budget`.

### 4) Conferir
```powershell
python "<skill>/scripts/conferir_pdf.py" "..._aluno.pdf"      # 1 página
python "<skill>/scripts/conferir_pdf.py" "..._professor.pdf"  # 1 página
```
Verificar: 1 página cada; sem cores de preenchimento no desenho. Inspecionar PNGs de conferência: grade visível, números escuros, 8 questões com quadradinho, gabarito só no professor. Entregar com `browser.preview`.

## Escolha dos dados (resultado inteiro)

- **Média**: usar linhas (y) ou colunas (x) das células da cor. Só quando a divisão dá **inteiro**.
- **Amplitude**: `maior − menor` no eixo escolhido. Sempre inteiro.
- Evitar mesma resposta para cores diferentes. Branco/fundo costuma dar amplitude máxima (N−1).

## BNCC típica
- **EF07MA35** (7º ano): média estatística e amplitude. Confirmar via `tools.bncc.bncc_lookup({codigo:"EF07MA35"})`.
- **EF06MA16** (6º ano, plano cartesiano): confirmar via `bncc_lookup` antes de usar.

## Armadilhas
- **Página estourada**: 23×23 com CELL=17 + 8 questões é o limite A4 útil (~1009px). Conferir nº de páginas.
- **Chrome silenciosamente falha** se já houver sessão aberta: o script usa `--user-data-dir` próprio — não remover.
- **Questão circular** ("procure os azuis") — dados devem estar na frase (regra 12).
- **Traço/cinza claro some na impressora**: 1px e `#222`, sem negrito.
- **Cores próximas fundidas** no JPEG: conferir PNG e fixar `-Paleta`.
- **Preto pré-impresso** ou legenda 1..7: rejeitado.
- **Resposta na caixa "Como fazer"**: rejeitado.
