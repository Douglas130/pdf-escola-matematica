param(
  [Parameter(Mandatory=$true)][string]$Html,
  [Parameter(Mandatory=$true)][string]$Pdf,
  [int]$WaitMs = 6000,
  [string]$PngSaida = "",
  [string]$Chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
)
# Converte o HTML da atividade em PDF A4 (margens 1cm via CSS @page).
# IMPORTANTE: usar um --user-data-dir proprio. Sem isso, se ja existe um Chrome
# aberto, o novo processo e encaminhado para a sessao existente ("Abrindo em uma
# sessao de navegador existente.") e NENHUM PDF e gerado.
# --no-pdf-header-footer tira cabecalho/rodape do navegador.
# --virtual-time-budget deixa o JS que monta a malha terminar antes de imprimir.
if (-not (Test-Path $Chrome)) { throw "Chrome nao encontrado em $Chrome" }
$HtmlFull = (Resolve-Path $Html).Path
$PdfFull  = [System.IO.Path]::GetFullPath($Pdf)
$dirTemp  = "$env:TEMP\opencode\pixart"
if (-not (Test-Path $dirTemp)) { New-Item -ItemType Directory -Path $dirTemp -Force | Out-Null }
$perfil = Join-Path $dirTemp "chrome_perfil"
$url = "file:///" + ($HtmlFull -replace '\\','/')

function Invoke-Chrome([string[]]$argv) {
  $p = Start-Process -FilePath $Chrome -ArgumentList $argv -PassThru -Wait -NoNewWindow
  return $p.ExitCode
}

if (Test-Path $PdfFull) { Remove-Item $PdfFull -Force }
Invoke-Chrome @("--headless=new","--disable-gpu","--no-sandbox","--user-data-dir=$perfil",
                "--virtual-time-budget=$WaitMs","--no-pdf-header-footer",
                "--print-to-pdf=$PdfFull", $url) | Out-Null
if (-not (Test-Path $PdfFull)) {
  Start-Sleep -Seconds 2
  Invoke-Chrome @("--headless=new","--disable-gpu","--no-sandbox","--user-data-dir=$perfil",
                  "--virtual-time-budget=$WaitMs","--no-pdf-header-footer",
                  "--print-to-pdf=$PdfFull", $url) | Out-Null
}
if (-not (Test-Path $PdfFull)) { throw "O Chrome nao gerou o PDF: $PdfFull" }
Write-Host "PDF gerado: $PdfFull"

# screenshot da tela para conferir o layout (fica na pasta temporaria, nao junto do PDF)
if ($PngSaida -eq "") {
  $PngSaida = Join-Path $dirTemp ([System.IO.Path]::GetFileNameWithoutExtension($PdfFull) + ".png")
}
$png = [System.IO.Path]::GetFullPath($PngSaida)
Invoke-Chrome @("--headless=new","--disable-gpu","--no-sandbox","--user-data-dir=$perfil",
                "--virtual-time-budget=$WaitMs","--window-size=718,1250",
                "--screenshot=$png", $url) | Out-Null
if (Test-Path $png) { Write-Host "Screenshot de conferencia: $png" }
