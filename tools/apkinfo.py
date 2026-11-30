import zipfile,sys,struct
z=zipfile.ZipFile(sys.argv[1]); m=z.read('AndroidManifest.xml')
u16=lambda o:struct.unpack_from('<H',m,o)[0]; u32=lambda o:struct.unpack_from('<I',m,o)[0]
sp=8; n=u32(sp+8); flags=u32(sp+16); sstart=u32(sp+20); utf8=flags&0x100; strs=[]
for i in range(n):
    p=sp+sstart+u32(sp+28+4*i)
    if utf8:
        l=m[p]; p+=1+(1 if l&0x80 else 0); bl=m[p]; p+=1+(1 if bl&0x80 else 0); strs.append(m[p:p+bl].decode('utf8','replace'))
    else: l=u16(p); strs.append(m[p+2:p+2+2*l].decode('utf-16le','replace'))
o=8+u32(sp+4); res={}
while o<len(m):
    t=u16(o); size=u32(o+4)
    if t==0x0102:
        name=strs[u32(o+20)]; ac=u16(o+28); ast=o+16+u16(o+24)
        for i in range(ac):
            a=ast+20*i; an=strs[u32(a+4)]; raw=u32(a+8); dv=u32(a+16)
            if (name,an) in [('manifest','package'),('manifest','versionName'),('manifest','versionCode'),('uses-sdk','minSdkVersion'),('uses-sdk','targetSdkVersion')]: res[name+'.'+an]=strs[raw] if raw!=0xffffffff else dv
    o+=size
print(sys.argv[1], res)
