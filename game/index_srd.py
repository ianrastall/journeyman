from pathlib import Path
import pymupdf, json, re, zipfile
src=Path('D:/homebrew/SRD_CC_v5.2.1.pdf')
pdf=pymupdf.open(src)
assert len(pdf)==364
pages=[]
with zipfile.ZipFile('srd.dat','w') as z:
    z.write(src,'SRD.pdf')
    for i,page in enumerate(pdf):
        raw=page.get_text()
        pages.append(' '.join(re.sub(r'-\s*\n','',raw).split()))
        pix=page.get_pixmap(matrix=pymupdf.Matrix(2,2))
        z.writestr(str(i),pix.tobytes('jpeg',jpg_quality=88))
    z.writestr('index',json.dumps([pdf.get_toc(),pages],ensure_ascii=False).encode('utf8'))
with zipfile.ZipFile('srd.dat') as z:
    assert z.testzip() is None and len(z.namelist())==366 and z.read('SRD.pdf')==src.read_bytes()
print('Verified all pages, original PDF and search index.')
