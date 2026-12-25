import sys,time; from bewegung import *; import strippe2
t=time.time(); L=strippe2.bau(); p=Puppe(L); p.sichern('/tmp/strippe.npz'); print('gesichert',time.time()-t)
