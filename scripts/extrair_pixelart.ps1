param(
  [Parameter(Mandatory=$true)][string]$Imagem,
  [string]$Mapa  = "$env:TEMP\pixelart_mapa.txt",
  [string]$Recon = "$env:TEMP\pixelart_recon.png",
  # overrides manuais (deixe 0 para auto-detectar)
  [int]$N = 0, [double]$X0 = 0, [double]$Dx = 0, [double]$Y0 = 0, [double]$Dy = 0,
  # paleta opcional, ex: -Paleta "W=255,255,255|K=0,0,0|R=224,43,43|Y=255,212,0|O=255,158,18"
  [string]$Paleta = ""
)
# ---------------------------------------------------------------------------
# Extrai a malha de uma pixel art quadriculada (perler beads, "pixel art", etc.)
# 1) acha as linhas da grade pelo brilho, 2) amostra o centro de cada celula,
# 3) classifica pela cor mais proxima, 4) escreve o mapa ASCII e um PNG de conferencia.
# ---------------------------------------------------------------------------
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap([System.Drawing.Image]::FromFile($Imagem))
$W = $bmp.Width; $H = $bmp.Height

function Get-Linhas([int[]]$vals, [double]$thr) {
  $idx = New-Object System.Collections.Generic.List[int]
  for ($i = 2; $i -lt $vals.Count - 2; $i++) {
    if ($vals[$i] -lt $thr -and $vals[$i] -le $vals[$i-1] -and $vals[$i] -le $vals[$i+1]) {
      if ($idx.Count -eq 0 -or ($i - $idx[$idx.Count-1]) -gt 5) { $idx.Add($i) }
    }
  }
  return $idx
}
function Get-PerfilLinha([int]$y) {
  $v = New-Object int[] $W
  for ($x = 0; $x -lt $W; $x++) { $c = $bmp.GetPixel($x,$y); $v[$x] = [int](($c.R + $c.G + $c.B) / 3) }
  return $v
}
function Get-PerfilColuna([int]$x) {
  $v = New-Object int[] $H
  for ($y = 0; $y -lt $H; $y++) { $c = $bmp.GetPixel($x,$y); $v[$y] = [int](($c.R + $c.G + $c.B) / 3) }
  return $v
}
function Get-Passo([double[]]$v) {
  # minimos quadrados sobre as linhas detectadas: devolve @(passo, intercepto)
  $m = $v.Count; $mi = ($m - 1) / 2; $mv = 0
  for ($i = 0; $i -lt $m; $i++) { $mv += $v[$i] }
  $mv = $mv / $m
  $num = 0.0; $den = 0.0
  for ($i = 0; $i -lt $m; $i++) { $num += ($i - $mi) * ($v[$i] - $mv); $den += ($i - $mi) * ($i - $mi) }
  $passo = $num / $den
  $inter = $mv - $passo * $mi
  return @($passo, $inter)
}

if ($Dx -le 0) {
  $vlines = Get-Linhas (Get-PerfilLinha ([int]($H * 0.03))) 200
  $hlines = Get-Linhas (Get-PerfilColuna ([int]($W * 0.03))) 200
  if ($vlines.Count -lt 3 -or $hlines.Count -lt 3) { throw "Nao achei a grade. Informe -X0/-Dx/-Y0/-Dy/-N na mao." }
  $fx = Get-Passo ([double[]]$vlines); $Dx = $fx[0]; $lx = $fx[1]
  $fy = Get-Passo ([double[]]$hlines); $Dy = $fy[0]; $ly = $fy[1]
  $X0 = $lx - $Dx * [Math]::Round($lx / $Dx)
  $Y0 = $ly - $Dy * [Math]::Round($ly / $Dy)
  $N  = [Math]::Round(($W - $X0) / $Dx)
  Write-Host ("linhas detectadas: verticais=$($vlines.Count) horizontais=$($hlines.Count)")
}
Write-Host ("Grade: N={0}  X0={1:N2} Dx={2:N2}  Y0={3:N2} Dy={4:N2}" -f $N,$X0,$Dx,$Y0,$Dy)

# paleta padrao do acervo (ajuste com -Paleta quando a imagem tiver outros tons)
$PAL = @()
if ($Paleta -ne "") {
  foreach ($item in $Paleta.Split('|')) {
    $kv = $item.Split('=')
    $rgb = $kv[1].Split(',') | ForEach-Object { [int]$_ }
    $PAL += @{ L = $kv[0]; C = @($rgb[0], $rgb[1], $rgb[2]) }
  }
} else {
  $PAL = @(
    @{L='W'; C=@(255,255,255)}, @{L='K'; C=@(0,0,0)},
    @{L='R'; C=@(224,43,43)},   @{L='G'; C=@(34,177,76)},
    @{L='B'; C=@(15,111,214)},  @{L='Y'; C=@(255,212,0)},
    @{L='O'; C=@(255,158,18)},  @{L='P'; C=@(247,201,163)}
  )
}
function Classify([int]$r,[int]$g,[int]$b) {
  $best = '?'; $bd = [double]::MaxValue
  foreach ($p in $PAL) {
    $d = [Math]::Pow($r-$p.C[0],2) + [Math]::Pow($g-$p.C[1],2) + [Math]::Pow($b-$p.C[2],2)
    if ($d -lt $bd) { $bd = $d; $best = $p.L }
  }
  return $best
}

$rows  = New-Object System.Collections.Generic.List[string]
$cells = New-Object System.Collections.Generic.List[object]
$hist  = @{}
for ($j = 0; $j -lt $N; $j++) {
  $line = ""
  for ($i = 0; $i -lt $N; $i++) {
    $cx = [int]($X0 + ($i + 0.5) * $Dx); $cy = [int]($Y0 + ($j + 0.5) * $Dy)
    $c = $bmp.GetPixel($cx, $cy)
    $cl = Classify $c.R $c.G $c.B
    $line += $cl
    $cells.Add([pscustomobject]@{ x = $i + 1; y = $N - $j; c = $cl })
    $rk = "$($c.R),$($c.G),$($c.B)"
    if ($hist.ContainsKey($rk)) { $hist[$rk]++ } else { $hist[$rk] = 1 }
  }
  $rows.Add($line)
}
Write-Host "cores reais mais frequentes nas celulas (use para ajustar -Paleta):"
$hist.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 12 | ForEach-Object {
  Write-Host ("   {0,-16} {1}" -f $_.Key, $_.Value)
}
$header = "     " + ((1..$N | ForEach-Object { $_ % 10 }) -join '')
$out = @($header)
for ($j = 0; $j -lt $N; $j++) { $out += ("y=" + ($N - $j).ToString().PadLeft(2) + " " + $rows[$j]) }
$out += ""
foreach ($l in 'R','G','B','Y','O','P','K','W') {
  $pts = $cells | Where-Object { $_.c -eq $l } | ForEach-Object { "($($_.x),$($_.y))" }
  $out += ("$l (n=$($pts.Count)): " + ($pts -join ' '))
}
$out | Set-Content -Encoding UTF8 $Mapa
Write-Host "Mapa salvo em $Mapa"

# PNG de conferencia
$cell = 26; $size = $N * $cell
$img = New-Object System.Drawing.Bitmap($size, $size)
$gr  = [System.Drawing.Graphics]::FromImage($img)
$gr.Clear([System.Drawing.Color]::White)
foreach ($p in $PAL) {
  ${pbr} = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($p.C[0], $p.C[1], $p.C[2]))
  Set-Variable -Name ("br" + $p.L) -Value ${pbr}
}
$brQ = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Magenta)
for ($j = 0; $j -lt $N; $j++) {
  for ($i = 0; $i -lt $N; $i++) {
    $L = $rows[$j][$i]
    $b = if ($L -eq '?') { $brQ } else { Get-Variable -Name ("br" + $L) -ValueOnly }
    $gr.FillRectangle($b, $i * $cell, $j * $cell, $cell, $cell)
  }
}
$img.Save($Recon, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Host "Conferencia salva em $Recon  (ABRA e compare com o original)"
$bmp.Dispose()
