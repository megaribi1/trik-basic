"""manual2html.py : converts manual.md to manual.html, which can be printed to PDF from a browser"""
import re, html, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
m = open(os.path.join(R, 'manual.md'), encoding='utf-8').read()
def inl(s):
    parts=re.split(r'(`[^`]+`)',s); o=''
    for p in parts:
        if p.startswith('`'): o+='<code>'+html.escape(p[1:-1])+'</code>'
        else:
            p=html.escape(p,quote=False)
            p=re.sub(r'!\[(.*?)\]\((.*?)\)',r'<figure><img src="\2" alt="\1"><figcaption>\1</figcaption></figure>',p)
            o+=re.sub(r'\*\*(.+?)\*\*',r'<b>\1</b>',p)
    return o
L=m.split('\n'); i=0; o=[]; toc=[]
while i<len(L):
    l=L[i]
    if l.startswith('```'):
        k=l[3:]; j=i+1
        while L[j]!='```': j+=1
        o.append(f'<pre class="{k.split()[0] if k else "cmd"}">'+html.escape('\n'.join(L[i+1:j]))+'</pre>'); i=j+1; continue
    h=re.match(r'(#+) (.*)',l)
    if h:
        n=len(h[1]); ident=f'h{i}'
        if n==2: toc.append((ident,h[2]))
        o.append(f'<h{n} id="{ident}">{inl(h[2])}</h{n}>'); i+=1; continue
    if l.startswith('|'):
        j=i
        while j<len(L) and L[j].startswith('|'): j+=1
        rows=[[c.strip() for c in r.strip('|').split('|')] for r in L[i:j]]
        o.append('<table><thead><tr>'+''.join(f'<th>{inl(c)}</th>' for c in rows[0])+'</tr></thead><tbody>'+''.join('<tr>'+''.join(f'<td>{inl(c)}</td>' for c in r)+'</tr>' for r in rows[2:])+'</tbody></table>'); i=j; continue
    for pat,tag in ((r'- ','ul'),(r'\d+\. ','ol')):
        if re.match(pat,l):
            j=i; it=[]
            while j<len(L) and re.match(pat,L[j]): it.append(re.sub('^'+pat,'',L[j])); j+=1
            o.append(f'<{tag}>'+''.join(f'<li>{inl(x)}</li>' for x in it)+f'</{tag}>'); i=j; break
    else:
        if l.strip(): o.append(inl(l) if l.startswith('![') else f'<p>{inl(l)}</p>')
        i+=1
k=next(x for x,s in enumerate(o) if s.startswith('<h2'))
o.insert(k,'<nav><b>Contents</b><ul>'+''.join(f'<li><a href="#{a}">{inl(b)}</a></li>' for a,b in toc)+'</ul></nav>')
css='''@page{size:A4;margin:20mm 20mm 18mm}body{font:10.5pt/1.45 Georgia,serif;color:#111}h1{font:bold 30pt Arial;margin:0;color:#3a31a0}
h2{font:bold 17pt Arial;color:#3a31a0;margin:22pt 0 6pt;break-after:avoid}h3{font:bold 12pt Arial;margin:15pt 0 3pt;break-after:avoid}p{margin:4pt 0 7pt;orphans:3;widows:3}
pre{font:9.5pt/1.35 Consolas,monospace;background:#f1f0fb;border:1px solid #d5d2f0;padding:6pt 9pt;margin:5pt 0 9pt;break-inside:avoid;white-space:pre-wrap}
pre.output{background:#fff;border-style:dashed}pre.output::before{content:"Result:";display:block;font:8.5pt Arial;color:#555}
code{font:9.5pt Consolas,monospace}table{break-inside:avoid;border-collapse:collapse;margin:6pt 0 10pt;font-size:9.5pt}tr{break-inside:avoid}thead{display:table-header-group}th,td{border:1px solid #bbb;padding:3pt 7pt;text-align:left;vertical-align:top}th{background:#e6e4f8;font-family:Arial}
li{margin:2pt 0}figure{margin:8pt 0;break-inside:avoid}img{width:95mm}figcaption{font-size:9pt;color:#555}nav{margin:16pt 0}nav ul{columns:2;list-style:none;padding:0}nav a{color:#3a31a0;text-decoration:none}'''
h=f'<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>TRIK BASIC user manual</title><style>{css}</style><body>'+'\n'.join(o)+'</body></html>'
open(os.path.join(R, 'manual.html'), 'w', encoding='utf-8').write(h)
