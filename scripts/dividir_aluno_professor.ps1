param(
  [Parameter(Mandatory=$true)][string]$Html,        # HTML base, com a marca __MODO__ (ex.: <body class="__MODO__">)
  [Parameter(Mandatory=$true)][string]$PastaSaida,  # pasta onde salvar os PDFs (ex.: Downloads\atividades)
  [string]$Nome = "atividade",                      # prefixo dos arquivos
  [string]$PastaTemp = "$env:TEMP\opencode\pixart"  # onde ficam os HTMLs intermediarios
)
# Gera DOIS PDFs a partir de um HTML so: um do ALUNO e um do PROFESSOR (gabarito).
# O HTML base marca as partes com class="so-aluno" / class="so-professor" e o
# <body> tem class="__MODO__" (esta marca e substituida por aluno/professor).
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = Get-Content $Html -Raw -Encoding UTF8
if ($base -notmatch '__MODO__') { throw "O HTML nao tem a marca __MODO__. Veja o SKILL.md." }
if (-not (Test-Path $PastaSaida)) { New-Item -ItemType Directory -Path $PastaSaida -Force | Out-Null }
if (-not (Test-Path $PastaTemp))  { New-Item -ItemType Directory -Path $PastaTemp  -Force | Out-Null }

foreach ($modo in @('aluno','professor')) {
  $html = Join-Path $PastaTemp ("{0}_{1}.html" -f $Nome, $modo)
  ($base -replace '__MODO__', $modo) | Set-Content -Encoding UTF8 $html
  $pdf = Join-Path $PastaSaida ("{0}_{1}.pdf" -f $Nome, $modo)
  & (Join-Path $scriptDir 'gerar_pdf.ps1') -Html $html -Pdf $pdf
}
Write-Host "Pronto: $Nome`_aluno.pdf e $Nome`_professor.pdf em $PastaSaida"
