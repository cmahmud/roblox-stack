"""Repack the original generated RGBA bytes, adding a declared Zstd frame size.
No resizing, redraw, external dependency installation or image upload.
"""
import base64,ctypes as c,glob,hashlib,json
from pathlib import Path
p=Path(__file__).resolve().parent
d=base64.b64decode((p/'../../art/Rebirth-R1-Tix.rgba.zstd.b64').read_text().strip(),validate=True)
libraries=glob.glob('/opt/homebrew/opt/zstd/lib/libzstd.*.dylib')
assert libraries,"Audited local libzstd required"
z=c.CDLL(libraries[0])
z.ZSTD_getFrameContentSize.argtypes=[c.c_char_p,c.c_size_t]
z.ZSTD_getFrameContentSize.restype=c.c_ulonglong
z.ZSTD_decompress.argtypes=[c.c_void_p,c.c_size_t,c.c_char_p,c.c_size_t]
z.ZSTD_decompress.restype=c.c_size_t
z.ZSTD_compressBound.argtypes=[c.c_size_t]
z.ZSTD_compressBound.restype=c.c_size_t
z.ZSTD_compress.argtypes=[c.c_void_p,c.c_size_t,c.c_char_p,c.c_size_t,c.c_int]
z.ZSTD_compress.restype=c.c_size_t
before=z.ZSTD_getFrameContentSize(d,len(d))
assert before==2**64-1
buf=c.create_string_buffer(65536)
n=z.ZSTD_decompress(buf,len(buf),d,len(d))
assert n==65536
raw=buf.raw
digest=hashlib.sha256(raw).hexdigest()
assert digest=='f59068c232c7f2561c8e8d822b73b0b3577357258f76611d60799d290b57cf75'
out=c.create_string_buffer(z.ZSTD_compressBound(n))
m=z.ZSTD_compress(out,len(out),raw,n,19)
packed=out.raw[:m]
assert z.ZSTD_getFrameContentSize(packed,len(packed))==n
assert z.ZSTD_decompress(buf,len(buf),packed,len(packed))==n and buf.raw==raw
payload=base64.b64encode(packed).decode()
(p/'Rebirth-R1-Tix.sized.rgba.zstd.b64').write_text(payload+'\n')
template=(p/'RebirthTixArt.template.luau').read_text()
assert template.count('__TIX_RGBA_ZSTD_BASE64__')==1
(p/'RebirthTixArt.luau').write_text(template.replace('__TIX_RGBA_ZSTD_BASE64__',payload))
proof=dict(prior_content_size='unknown',new_content_size=n,prior_encoded_bytes=len(d),new_encoded_bytes=len(packed),rgba_sha256=digest,byte_exact=True)
print(json.dumps(proof))
(p/'ArtPacking.json').write_text(json.dumps(proof,indent=2)+'\n')
