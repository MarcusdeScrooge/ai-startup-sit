# pictures of the phone: PARTS="careerui,phone" play/go.sh x ; python3 play/soul_ui.py out_dir [raw.txt] [regex]
import sys,re,os,zlib,base64,shutil,subprocess
H=os.path.dirname(os.path.abspath(__file__)); raw=sys.argv[2] if len(sys.argv)>2 else H+'/raw.txt'
z=''.join(re.findall(r'DUMPZ (\S+)',open(raw,encoding='utf-8').read()))
W='/tmp/soului'; os.makedirs(W,exist_ok=True); open(W+'/raw.txt','w',encoding='utf-8').write(zlib.decompress(base64.b64decode(z)).decode()+'\n')
shutil.copy(H+'/guns_ui.py',W+'/guns_ui.py'); subprocess.run([sys.executable,W+'/guns_ui.py',sys.argv[1]]+sys.argv[3:4])
