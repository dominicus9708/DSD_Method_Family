import sys,json,hashlib,zlib,base64
sys.path.insert(0,sys.argv[1]+'/20261229_VP11'); sys.path.insert(0,sys.argv[1]+'/20261229_VP10')
from fol_contract import all_formulas,pure
from verify_witness import DAG
def canon(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=True).encode('ascii')
w=json.load(open(sys.argv[1]+'/20261229_VP10/WITNESS.json'))
d=DAG(w);f=d.root_fields();forms,_=all_formulas(d,f)
def tolist(x):return [tolist(y) for y in x] if isinstance(x,tuple) else x
rep=json.load(open(sys.argv[2]))
names=[r['name'] for r in rep['clauses']]
print('order_equal', list(forms.keys())==names)
ok=0
for r in rep['clauses']:
    h=hashlib.sha256(canon(tolist(pure(forms[r['name']])))).hexdigest()
    ok+= h==r['pure_ast_sha256']
    if h!=r['pure_ast_sha256']: print('MISMATCH',r['name'])
print('per-name pure AST match',ok,'/',len(names))
