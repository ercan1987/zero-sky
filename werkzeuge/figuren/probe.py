import sys,traceback,time,berlin
for n in sys.argv[1:]:
    t=time.time()
    try: berlin.__dict__[n](); print('OK',n,'%.0f'%(time.time()-t),flush=True)
    except Exception as e: print('FEHLER',n,flush=True); traceback.print_exc()
