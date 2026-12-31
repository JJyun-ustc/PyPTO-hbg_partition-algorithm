"""Generate the confirmatory launchers. The only extra timers bracket setup."""
from common import *
BENCH=ROOT/'code/bench'
def sources():
    shell=(BENCH/'compete.sh').read_text()
    python=(BENCH/'paired.py').read_text()
    def only(text,old,new):
        assert text.count(old)==1
        return text.replace(old,new)
    def insert(text,token,ls,after=False):
        line=one([s for s in text.splitlines() if s.strip().startswith(token)])
        indent=line[:len(line)-len(line.lstrip())]
        addition='\n'.join(indent+s+'  # SETUP_ONLY' for s in ls)
        return only(text,line,'\n'.join([line,addition] if after else [addition,line]))
    python=insert(python,'import sys',['import time',"_setup = {}"],True)
    for name,token in [('fixture','fixture = torch.load('),('cache','loaded = cache._load('),
                       ('upload','orig_upload(child_args,')]:
        python=insert(python,token,[f"assert '{name}' not in _setup","_tick = time.perf_counter_ns()"])
        python=insert(python,token,[f"_setup['{name}'] = time.perf_counter_ns() - _tick"],True)
    python=insert(python,'sys.exit(rc)',[
        'if rc in (0, None):',
        "    assert set(_setup)=={'fixture','cache','upload'}",
        "    print('SETUP',*(_setup[k] for k in ('fixture','cache','upload')),flush=True)"])
    assert '\n'.join(l for l in python.split('\n') if not l.endswith('  # SETUP_ONLY'))==(BENCH/'paired.py').read_text()
    shell=only(shell,'    script=paired.py','    [[ $mode == verify && $n -ge 65 ]]\n    script=paired_setup.py')
    shell=only(shell,'    echo "$comparator" > "$folder/comparator.txt"',
        '    echo "$comparator" > "$folder/comparator.txt"\n'
        '    (cd "$ROOT/bench" && sha256sum paired_setup.py confirmed.sh) > "$folder/launcher.sha256"')
    shell=only(shell,"    grep -qF '[qwen] PASSED'",'    [[ $(grep -Ec "^SETUP [0-9]+ [0-9]+ [0-9]+$" "$log") == 1 ]]\n'
        "    grep -qF '[qwen] PASSED'")
    # The executor is a separate object. Include it before execution and
    # compare again after the process returns, outside the ranking clocks.
    shell=only(shell,'    echo "$comparator" > "$folder/comparator.txt"',
        '    echo "$comparator" > "$folder/comparator.txt"\n'
        '    sha256sum build/lib/a2a3/onboard/host_build_graph/aicore_kernel.o > "$folder/executor.sha256"')
    shell=only(shell,'    echo "PASS $label $mode $n"',
        '    (cd "$WORK/$build"; sha256sum --quiet -c "$folder/executor.sha256")\n'
        '    echo "PASS $label $mode $n"')
    return {'paired_setup.py':python,'confirmed.sh':shell}
def audited(write_out=False):
    receipt=''
    for f,data in sources().items():
        if f.endswith('.py'):compile(data,f,'exec')
        if write_out:put(BENCH/f,data)
        assert (BENCH/f).read_bytes()==data.encode(),f
        receipt+=sha(data.encode())+'  '+f+'\n'
    return receipt
if __name__=='__main__':print(audited(sys.argv[1:]==['--generate']))
