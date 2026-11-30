import struct,zipfile,hashlib,base64,io,datetime,sys
from cryptography import x509
from cryptography.x509.oid import NameOID
from cryptography.hazmat.primitives import hashes,serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.primitives.serialization import pkcs7
PKG='com.cmkit.screenoff'; ANS='http://schemas.android.com/apk/res/android'
ATTR={'theme':0x01010000,'label':0x01010001,'icon':0x01010002,'name':0x01010003,'hasCode':0x0101000c,'exported':0x01010010,
      'excludeFromRecents':0x01010017,'minSdkVersion':0x0101020c,'versionCode':0x0101021b,'versionName':0x0101021c,'noHistory':0x0101022d,'targetSdkVersion':0x01010270}
names=list(ATTR); S=names+['android',ANS,'package','manifest','uses-sdk','application','activity','intent-filter','action','category']
def si(s):
    if s not in S: S.append(s)
    return S.index(s)
STR,INT,BOOL,REF=3,0x10,0x12,1
tree=('manifest',[('package',STR,PKG),('versionCode',INT,1),('versionName',STR,'1.0')],[
 ('uses-sdk',[('minSdkVersion',INT,15),('targetSdkVersion',INT,22)],[]),
 ('application',[('label',STR,'Screen Off'),('icon',REF,0x01080030),('hasCode',BOOL,0)],[
  ('activity',[('theme',REF,0x01030055),('label',STR,'Screen Off'),('name',STR,'android.app.Activity'),('exported',BOOL,1),('excludeFromRecents',BOOL,1),('noHistory',BOOL,1)],[
   ('intent-filter',[],[('action',[('name',STR,'android.intent.action.MAIN')],[]),('category',[('name',STR,'android.intent.category.LAUNCHER')],[])])])])])
body=b''
def elem(e):
    global body
    tag,attrs,kids=e
    attrs=sorted(attrs,key=lambda a:ATTR.get(a[0],0))
    ab=b''
    for n,t,v in attrs:
        ns=0xffffffff if n=='package' else si(ANS)
        raw=si(v) if t==STR else 0xffffffff
        data=si(v) if t==STR else (0xffffffff if (t==BOOL and v) else v)
        ab+=struct.pack('<IIIHBBI',ns,si(n),raw,8,0,t,data)
    ext=struct.pack('<IIHHHHHH',0xffffffff,si(tag),20,20,len(attrs),0,0,0)
    body+=struct.pack('<HHIII',0x102,16,16+len(ext)+len(ab),1,0xffffffff)+ext+ab
    for k in kids: elem(k)
    body+=struct.pack('<HHIIIII',0x103,16,24,1,0xffffffff,0xffffffff,si(tag))
si('android');si(ANS)
nsb=struct.pack('<HHIIIII',0x100,16,24,1,0xffffffff,si('android'),si(ANS))
elem(tree)
nse=struct.pack('<HHIIIII',0x101,16,24,1,0xffffffff,si('android'),si(ANS))
sd=b'';offs=[]
for s in S:
    offs.append(len(sd)); u=s.encode('utf-16le'); sd+=struct.pack('<H',len(s))+u+b'\0\0'
while len(sd)%4: sd+=b'\0'
sp_hdr=28; start=sp_hdr+4*len(S)
sp=struct.pack('<HHIIIIII',1,28,start+len(sd),len(S),0,0,start,0)+b''.join(struct.pack('<I',o) for o in offs)+sd
rm=struct.pack('<HHI',0x180,8,8+4*len(names))+b''.join(struct.pack('<I',ATTR[n]) for n in names)
x=sp+rm+nsb+body+nse
axml=struct.pack('<HHI',3,8,8+len(x))+x
# signing key
key=rsa.generate_private_key(public_exponent=65537,key_size=2048)
nm=x509.Name([x509.NameAttribute(NameOID.COMMON_NAME,'cmkit screenoff')])
now=datetime.datetime(2026,1,1)
cert=x509.CertificateBuilder().subject_name(nm).issuer_name(nm).public_key(key.public_key()).serial_number(x509.random_serial_number()).not_valid_before(now).not_valid_after(now+datetime.timedelta(days=365*30)).sign(key,hashes.SHA256())
files={'AndroidManifest.xml':axml}
d=lambda b:base64.b64encode(hashlib.sha256(b).digest()).decode()
mf='Manifest-Version: 1.0\r\nCreated-By: cmkit\r\n\r\n'; secs=[]
for n,b in files.items():
    s='Name: %s\r\nSHA-256-Digest: %s\r\n\r\n'%(n,d(b)); mf+=s; secs.append((n,s))
mfb=mf.encode()
sf='Signature-Version: 1.0\r\nCreated-By: cmkit\r\nSHA-256-Digest-Manifest: %s\r\n\r\n'%d(mfb)
for n,s in secs: sf+='Name: %s\r\nSHA-256-Digest: %s\r\n\r\n'%(n,d(s.encode()))
sfb=sf.encode()
sig=pkcs7.PKCS7SignatureBuilder().set_data(sfb).add_signer(cert,key,hashes.SHA256()).sign(serialization.Encoding.DER,[pkcs7.PKCS7Options.DetachedSignature,pkcs7.PKCS7Options.NoCapabilities])
out=sys.argv[1]
with zipfile.ZipFile(out,'w') as z:
    for n,b in [('META-INF/MANIFEST.MF',mfb),('META-INF/CERT.SF',sfb),('META-INF/CERT.RSA',sig)]+list(files.items()):
        zi=zipfile.ZipInfo(n,(2026,1,1,0,0,0)); zi.compress_type=zipfile.ZIP_DEFLATED; z.writestr(zi,b)
print('ok',out)
