# ZPL → TSPL: etiqueta de envio em impressora térmica barata

O marketplace entrega a etiqueta de envio em **ZPL** (linguagem das impressoras Zebra), com a etiqueta inteira como imagem comprimida (`~DG ... :Z64:`). Minha impressora térmica (Tomate MDK-007) só entende **TSPL**. Estes dois scripts fazem a ponte:

- `zpl_para_tspl.py`: acha cada imagem `~DG` no ZPL, faz base64 → zlib → bitmap, inverte os bits (no ZPL 1 = preto, no `BITMAP` do TSPL 0 = preto) e monta o comando TSPL (`SIZE 100 mm,150 mm`, `GAP`, `BITMAP`, `PRINT`). Gera um `.bin` por etiqueta.
- `usbsend.ps1`: manda os bytes direto para a impressora USB pela interface de dispositivo do Windows (`CreateFile`/`WriteFile` via P/Invoke), sem driver de impressão. Acha a porta pelo VID do fabricante (`-Vid`, padrão `0FE6`).

## Como usar

```bash
python zpl_para_tspl.py etiqueta_zpl.txt saida/
```
```powershell
powershell -File usbsend.ps1 -File saida\tspl_etiqueta1.bin
```

Com várias etiquetas, mande uma por vez com alguns segundos entre elas.

## O que aprendi

- Ler a especificação das duas linguagens e conferir o resultado byte a byte: a etiqueta saiu idêntica à original.
- Falar com um dispositivo USB "cru" no Windows pelo PowerShell, sem instalar driver.

Stack: Python (só biblioteca padrão) · PowerShell + P/Invoke (kernel32)
