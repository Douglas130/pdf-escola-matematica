"""Confere o PDF da atividade:
 - conta as paginas (por padrao 1: o material agora sai em DOIS arquivos,
   aluno e professor, com 1 pagina cada)
 - lista as cores de preenchimento realmente presentes no PDF (deve ter so
   cinzas/azuis do cabecalho, nada de cor no desenho, porque o professor
   imprime em preto e branco)
Uso: python conferir_pdf.py arquivo.pdf [paginas_esperadas]
"""
import re, sys, zlib

path = sys.argv[1]
esperado = int(sys.argv[2]) if len(sys.argv) > 2 else 1
data = open(path, "rb").read()

pages = len(re.findall(rb"/Type\s*/Page\b", data))
print("paginas:", pages, "(esperado: %d)" % esperado)
if pages != esperado:
    print("  ATENCAO: numero de paginas diferente do esperado. Ajuste o tamanho das celulas ou as caixas.")

# --- cores de preenchimento ---
streams = re.findall(rb"stream\r?\n(.*?)\r?\nendstream", data, re.S)
rgbs, grays = set(), set()
for s in streams:
    try:
        txt = zlib.decompress(s).decode("latin-1", "ignore")
    except Exception:
        continue
    for r, g, b in re.findall(r"([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+rg", txt):
        rgbs.add((round(float(r), 2), round(float(g), 2), round(float(b), 2)))
    for k in re.findall(r"([\d.]+)\s+g\b", txt):
        grays.add(round(float(k), 2))

print("fills 'g' (cinza, 0=preto 1=branco):", sorted(grays))
print("fills 'rg' (RGB):", sorted(rgbs))
