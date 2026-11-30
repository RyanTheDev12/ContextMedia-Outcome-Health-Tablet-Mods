#!/usr/bin/env python3
"""debugfs helpers: rmtree <img> <path> -> prints debugfs cmds to delete recursively"""
import subprocess,sys
def ls(img,path):
    out=subprocess.run(['debugfs','-R','ls -p "%s"'%path,img],capture_output=True,text=True).stdout
    ents=[]
    for line in out.splitlines():
        p=line.strip().strip('/').split('/')
        if len(p)<5: continue
        ino,mode,name=p[0],p[1],p[4]
        if name in('.','..'): continue
        ents.append((name,mode.lstrip('0').startswith('4')))
    return ents
def rmtree(img,path,cmds):
    for name,isdir in ls(img,path):
        q=path.rstrip('/')+'/'+name
        if isdir: rmtree(img,q,cmds)
        else: cmds.append('rm "%s"'%q)
    cmds.append('rmdir "%s"'%path)
if __name__=='__main__':
    img=sys.argv[1]; cmds=[]
    for p in sys.argv[2:]: rmtree(img,p,cmds)
    print('\n'.join(cmds))
