r"""Converte o ZPL da Shopee (etiqueta como imagem ~DG Z64) em arquivos TSPL para a Tomate MDK-007.
Uso: python -I zpl_para_tspl.py arquivo.txt pasta_saida   -> gera tspl_etiqueta1.bin, 2...
Depois: powershell -File usbsend.ps1 -File <bin>   (um por vez, ~6 s entre eles)"""
import re, base64, zlib, sys, os
t = open(sys.argv[1], encoding='latin-1').read(); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
for i, (tot, bpr, b64) in enumerate(re.findall(r'~DG\w:[\w.]+,(\d+),(\d+),:Z64:([A-Za-z0-9+/=]+):', t), 1):
    raw = zlib.decompress(base64.b64decode(b64)); bpr = int(bpr); h = len(raw) // bpr
    hdr = f"SIZE 100 mm,150 mm\r\nGAP 3 mm,0 mm\r\nDENSITY 10\r\nDIRECTION 1\r\nCLS\r\nBITMAP 0,0,{bpr},{h},0,".encode()
    open(os.path.join(out, f'tspl_etiqueta{i}.bin'), 'wb').write(hdr + bytes(255 - x for x in raw) + b"\r\nPRINT 1,1\r\n" + b"\r\n" * 512)
    print(i)
