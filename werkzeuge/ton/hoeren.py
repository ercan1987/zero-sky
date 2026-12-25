import sys,glob,os,numpy as np,subprocess,csv,re,collections
from ai_edge_litert.interpreter import Interpreter
I=Interpreter('/tmp/yam/yamnet_audio_classifier_with_metadata.tflite',num_threads=2); I.allocate_tensors(); E=I.get_input_details()[0]; A=I.get_output_details()[0]; K=[r[2] for r in csv.reader(open('/tmp/yam/yamnet_class_map.csv'))][1:]
def hoer(f):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar','16000','-f','f32le','-'],capture_output=True).stdout,np.float32); n=E['shape'][-1]; y=np.zeros(max(n,len(x)+800),np.float32); y[400:400+len(x)]=x; S=[]
    for a in range(0,len(y)-n+1,n//2): I.set_tensor(E['index'],y[a:a+n].reshape(E['shape'])); I.invoke(); S.append(I.get_tensor(A['index'])[0])
    return np.max(S,0),len(x)/16000
if __name__=='__main__':
    G=collections.defaultdict(list); P=sys.argv[1:] or ['/home/claude/nach-der-ebbe/audio/fx_*_[0-9].ogg']
    for p in P:
        for f in sorted(glob.glob(p)): G[re.sub(r'_\d$','',os.path.basename(f)[3:-4])].append(f)
    for n,L in G.items():
        o=[]
        for f in L: s,d=hoer(f); o.append('%.1fs '%d+', '.join(f'{K[i][:22]} {s[i]:.2f}' for i in np.argsort(-s)[:3] if s[i]>.05))
        print(n,'|',' / '.join(o))
