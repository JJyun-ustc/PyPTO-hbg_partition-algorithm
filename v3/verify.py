#!/usr/bin/env python3
"""Recompute from the packed measurements. No device, network, Git or CANN required."""
from pathlib import Path
import hashlib,sys,tempfile,os,csv,json,subprocess,math,time,argparse
from concurrent.futures import ThreadPoolExecutor
ROOT=Path(__file__).resolve().parent
V2_PIPE='source_delta ledger micro operations scopes owners physical binding cold_meta proxy grain bridge order exposure flow workload localize papers phases phase_values assemble checks tasks figures'.split()
EXPERIMENT_PIPE='budget_inputs native_sources timer_scope images_check executor elfparts load_map setup_times interrupted preregistered lineage design_costs snapshots replay_path admission control_image scoring series higher_order funnel failures widths stability confirmation session_horizon setup_exposure session_span host_tail simultaneous probe stages after_prepare phase_parallelism helper_limits prepare_window resolver_window geometry resolution_cuts deadline_price striped pulse_order pulse_budget fanout_pressure onset cadence launch terminal_path lane_map mix_geometry heads_proof left_space partition_bound residue residue_budget residue_fees merge_arithmetic triple stack_path cache rank inversions meter localize_phases class_shares outer class_cost contention tail_service certificate_window bind_detail host_cross buffer_cost cold_outer launch_prefix audit_bind pages definition termination consumer_order implementations identity prefix_cost hot_kernel linked frontier gap_response local_setup clock_scale kernel_transfer kernel_joint mix_spill width_share availability barrier_effect envelope terminal_balance prep_overlap cut_prep prep_replay owner_busy materializer prefetch paced materializer_cost materializer_chart trace_interruption release_paths repeats profile_layers guard_table withdrawal entry_integrity early_close ablation_contract upstream_roles checkpoint_summary terminal_receipt inside inside_exposed priority_price tiles_plot result_plot delegation sandwich role_census milestones portability conditional direct_plot order_bounds explorer catalog'.split()
def digest(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for chunk in iter(lambda:f.read(1<<20),b''):h.update(chunk)
    return h.hexdigest()
def manifest():
    base=ROOT
    if os.name=='nt' and ROOT.drive.endswith(':'):
        base=Path(chr(92)*2+'?'+chr(92)+str(ROOT))
    index=base/'MANIFEST.sha256'
    n=0
    assert index.is_file()
    for line in index.read_text(encoding='utf8').splitlines():
        name=line[66:];p=base/name
        assert p.resolve().is_relative_to(base) and not p.is_symlink() and p.is_file(),name
        assert digest(p)==line[:64],name
        n+=1
    assert n
    print('Verified',n,'file checksums')
def history():
    root=ROOT/'evidence'/'history'
    with (root/'manifest.csv').open(encoding='utf8') as f:
        rows=list(csv.DictReader(f))
    expected={}
    for r in rows:
        a=root/r['name']
        assert a.resolve().is_relative_to(root)
        assert a not in expected or expected[a]==r['sha256']
        expected[a]=r['sha256']
        assert len(r['input_sha256'])==64
    for a,sha in expected.items():assert digest(a)==sha,a
    print(len(rows),'V2 source receipts,',len(expected),'normalized files')
def compare(a,b):
    if a.read_bytes()==b.read_bytes():return True
    # Different Python versions/libm may perturb the least significant digits.
    # Never compare integers, identifiers, or hashes by numeric conversion.
    import itertools,re
    with a.open(encoding='utf8',newline='') as f,b.open(encoding='utf8',newline='') as g:
        for i,(u,v) in enumerate(itertools.zip_longest(csv.reader(f),csv.reader(g)),1):
            assert u is not None and v is not None and len(u)==len(v),(a,i)
            for j,(x,y) in enumerate(zip(u,v)):
                if x==y:continue
                assert i>1 and all(re.fullmatch(r'-?\d+(?:\.\d+(?:e[+-]?\d+)?|e[+-]?\d+)',s) for s in (x,y)),(a,i,j,x,y)
                assert math.isclose(float(x),float(y),rel_tol=1e-12,abs_tol=1e-10),(a,i,j,x,y)
    return False
def waves():
    """Each inner list is serial. A wave joins all its lists before continuing."""
    all_steps=V2_PIPE+EXPERIMENT_PIPE
    batches=[
        [['checks'],['probe'],['stages'],['cadence'],['launch'],['onset'],['phase_parallelism'],
         V2_PIPE[:V2_PIPE.index('checks')],['admission'],['resolver_window']],
        [line.split() for line in (
            'repeats guard_table','profile_layers','images_check geometry', 'series','load_map','tasks','delegation','sandwich')],
        [line.split() for line in (
            'availability','frontier','striped','barrier_effect',
            'owner_busy','prep_overlap',
            'resolution_cuts deadline_price','fanout_pressure')]
    ]
    # These stages split the independent trace groups internally, in frozen order.
    batches.append([['gap_response','local_setup','clock_scale','kernel_transfer','width_share']])
    done=[k for w in batches for seq in w for k in seq]
    assert len(done)==len(set(done)) and set(done)<=set(all_steps)
    batches.append([[k for k in all_steps if k not in done]])
    assert len(all_steps)==len(set(all_steps))==sum(len(seq)for w in batches for seq in w)
    return batches

def execute(run,stages=None,jobs=1):
    def series(seq):
        for stage in seq:
            start=time.monotonic()
            print('Recompute',stage,flush=True)
            run('analysis/'+stage+'.py')
            print('Completed',stage,round(time.monotonic()-start,2),'s',flush=True)
    if stages is not None or jobs==1:
        series(stages or V2_PIPE+EXPERIMENT_PIPE)
        return
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        for wave in waves():
            futures=[pool.submit(series,seq) for seq in wave]
            for task in futures:task.result()
def compute(work,unpack=True,stages=None,jobs=1):
    dest=work/'computed'
    dest.mkdir()
    env=os.environ.copy()
    env.update(V3_EXCLUSIVE_TABLES='1',V3_COMPACT='1' if unpack else '0',PYTHONUTF8='1',PYTHONDONTWRITEBYTECODE='1',PYTHONHASHSEED='0',V3_TABLES=str(dest),V3_FIGURES=str(work/'figures'),
            V3_RAW=str(work/'raw' if unpack else ROOT/'evidence'/'raw'))
    def run(f):
        workers=jobs if Path(f).stem in ('gap_response','local_setup','clock_scale','width_share') else 1
        subprocess.run([sys.executable,'-B','-X','utf8',str(ROOT/f)],env=dict(env,V3_TRACE_WORKERS=str(workers)),cwd=ROOT,check=True)
    if unpack:run('scripts/unpack.py')
    execute(run,stages,jobs)
    figures=work/'figures'
    expected_assets={p.name for p in (ROOT/'figures').iterdir() if p.is_file() and p.suffix in {'.svg','.html'}}
    assert expected_assets and expected_assets=={p.name for p in figures.iterdir() if p.is_file()}
    for label in sorted(expected_assets):
        assert (figures/label).read_bytes()==(ROOT/'figures'/label).read_bytes(),label
    ref=ROOT/'tables'
    expected={p.name for p in ref.glob('*.csv')}
    actual={p.name for p in dest.glob('*.csv')}
    assert expected==actual and expected,(expected-actual,actual-expected)
    exact=sum(compare(ref/k,dest/k) for k in sorted(expected))
    print('PASS',len(expected),'tables validated,',exact,'byte-identical')
if __name__=='__main__':
    assert __debug__, 'Assertions required'
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--temp-dir',type=Path,help='Existing parent directory for a fresh scratch directory')
    parser.add_argument('--jobs',type=int,choices=range(1,13),default=1,
                        help='Maximum concurrent offline workers for each verification step (default 1)')
    args=parser.parse_args()
    if args.temp_dir is not None:
        args.temp_dir=args.temp_dir.expanduser().resolve(strict=True)
        if not args.temp_dir.is_dir():parser.error('--temp-dir must be an existing directory')
    tick=time.monotonic()
    import numpy
    manifest()
    import reproduce
    reproduce.checked()
    if (ROOT/'read.html').is_file():
        from scripts.reader import check
        check(ROOT)
    plans=json.loads((ROOT/'experiments.json').read_bytes())
    from scripts.focused import official
    for k in ('replay','confirmatory'):
        for item in plans[k]:reproduce.submission(item)
        assert plans[k][-1]['tag']=='replayReport'
    assert plans['confirmatory'][:-1]==official(plans['replay'][:-1],json.loads((ROOT/'analysis/orders.json').read_bytes()))
    from scripts.check_reports import audit,audit_more
    audit()
    audit_more()
    history()
    with tempfile.TemporaryDirectory(prefix='hbg3-',dir=args.temp_dir) as temp:
        compute(Path(temp).resolve(),jobs=args.jobs)
    print('Total verification time',round(time.monotonic()-tick,2),'s')
