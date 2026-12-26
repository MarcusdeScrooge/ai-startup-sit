"""Draws the screens dumped by the last test run (parts gunsui, worksui, benchui) as PNG. usage: python3 tools/nyd/ui_pictures.py OUT_DIR [part of the task name]"""
import re,zlib,base64,subprocess,os,sys
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); out=sys.argv[1]; os.makedirs(out,exist_ok=True); os.makedirs('/tmp/soului',exist_ok=True)
for part in open(R+'/.tools/raw.txt',encoding='utf-8').read().split('== task')[1:]:
    if len(sys.argv)>2 and sys.argv[2] not in part[:200]: continue
    z=''.join(re.findall(r'DUMPZ (\S+)',part))
    if z: open('/tmp/soului/raw.txt','w',encoding='utf-8').write(zlib.decompress(base64.b64decode(z)).decode()+'\n'); break
else: sys.exit('no screens in the last run')
import shutil; shutil.copy(R+'/tools/play/guns_ui.py','/tmp/soului/guns_ui.py'); subprocess.run([sys.executable,'/tmp/soului/guns_ui.py',out],check=True)
