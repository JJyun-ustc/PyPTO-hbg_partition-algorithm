"""Render 01 from its reviewed components without any network access."""
from common import *
from papers import cards
def assemble(vals,final=True):
    folder=ROOT/'analysis'
    sections=[(folder/f'ch{i:02d}.md').read_text(encoding='utf8').strip() for i in range(1,8)]
    notes=(folder/'phase_note.md').read_text(encoding='utf8')
    assert cards(json.loads((ROOT/'literature/sources.json').read_bytes())).strip()==sections[-1]
    text='\n\n'.join(sections).replace('#DEVICE_PHASE#',notes.replace('#PHASE_VALUES#',vals.strip()).strip())+'\n'
    assert not re.search(r'#[A-Z_]+#',text)
    assert '；' not in text
    links=re.findall(r'\]\(([^)\s]+)\)',text)
    for url in links:
        if not url.startswith(('https://','http://','#')):
            assert (ROOT/url.split('#')[0]).is_file(),url
    assert len(re.findall(r'^#### [HQXR][0-9]{2}　',text,re.M))==58
    print(len(text),'characters',len(links),'links',sha(text.encode()))
    return text
if __name__=='__main__':
    full=assemble((ROOT/'analysis/phase_values.md').read_text(encoding='utf8'))
    path=ROOT/'01_v2_postmortem_F_autopsy_and_literature.md'
    if '--build' in sys.argv:put(path,full)
    else:assert path.read_bytes()==full.encode()
