"""Derived, non-ranking diagnostic revisions only. Match a pinned parent exactly.
Use full source copies as reviewable artifacts; every substitution has a site-count test.
"""
from capture import *
import tempfile
H='src/common/host_build_graph/'
A='src/a2a3/runtime/host_build_graph/'
S=A+'runtime/scheduler/'
class Edit:
    def __init__(self,path,raw):
        self.path=path; self.raw=raw
    def change(self,x,y,n=1):
        assert self.raw.count(x)==n,(self.path,x,n,self.raw.count(x))
        self.raw=self.raw.replace(x,y)
    def before(self,x,y,n=1):self.change(x,y+'\n'+x,n)
    def after(self,x,y,n=1):self.change(x,x+'\n'+y,n)

def clocks(a,s,d):
    # Match timestamp lifetime to the sequence-protected payload of the ED queue only.
    site='    bool push_value(CapturedReadySlot value, TaskId task_id_snapshot) {'
    begin=s.raw.index(site)
    end=s.raw.index('        note_occupancy(pos + 1);',begin)
    block=Edit('push',s.raw[begin:end])
    block.after(site,'''        auto &mon=hbgdiag::local();
        bool timing=mon.chainQ==this;
        if(timing)++mon.app;''')
    block.before('                if (enqueue_pos.compare_exchange_weak(', '                if(timing)++mon.pushTry;')
    block.before('                return false;  // Queue full','                if(timing)++mon.appFull;')
    block.before('        slot->slot_value = value;','        if(timing){++mon.appOk;mon.hold=hbgdiag::tick();}')
    block.before('        slot->sequence.store(static_cast<int64_t>(pos + 1), std::memory_order_release);',
        '''        if(timing)mon.record(pos&mask);''')
    s.raw=s.raw[:begin]+block.raw+s.raw[end:]
    s.before('            const CapturedReadySlot value = slot->slot_value;\n            assign_output(out[i], value);',
        '''            if(hbgdiag::local().chainQ==this)hbgdiag::local().receive((pos+i)&mask);''',2)
    s.change('                    meter.blocked+=enqueue_pos.load(std::memory_order_relaxed)>pos;',
        '''                    meter.hole(pos,enqueue_pos.load(std::memory_order_relaxed)>pos);''')
    s.change('                if(tailQ)++meter.qDone;',
             '                if(tailQ){++meter.qDone;meter.hole(pos,false);}')
    a.before('    measure.report(thread_idx);','    if(thread_idx==4 && aicpu_thread_num_==6)measure.calibrate();')
    if '++qm.revisit' in d.raw:
        d.before('                    if constexpr(Profile)++stale;\n                    return;',
            '                    ++qm.terminal;')

def emit(label,parent):
    orig={} if parent=='F' else build(parent,False)['overlays']
    f=parent=='F'
    files={}
    def load(path):
        src=F if path not in orig else HERE/'revisions'/orig[path]['revision']
        files[path]=Edit(path,(src/path).read_text())
        return files[path]
    a=load(A+'aicpu/aicpu_executor.cpp')
    s=load(S+'scheduler.h')
    h=load(S+'scheduler_context.h')
    c=load(S+'scheduler_completion.cpp')
    d=load(S+'scheduler_dispatch.cpp')
    b=load(S+'scheduler_cold_path.cpp')
    s.after('#include "profiling_config.h"','#include "host_build_graph/v3_observe.h"')
    a.after('    int32_t run_rc = 0;','''    if(!hbgdiag::enabled(thread_idx))return -1;
    hbgdiag::start(thread_idx);
    auto &measure=hbgdiag::cpu[thread_idx];''')
    a.before('        rt->scheduler->seed_work_queues_partition(thread_idx, aicpu_thread_num_);',
             '''        measure.booted=hbgdiag::tick();
        measure.chainQ=&rt->scheduler->ed_publish_drain_queue;''')
    a.before('        sched_ctx_.classify_partition(thread_idx, aicpu_thread_num_, graph_image_view_for_reader(*runtime));',
             '        measure.startClass=hbgdiag::tick();')
    a.before('    classify_arrived_.fetch_add(1, std::memory_order_acq_rel);','    measure.endClass=hbgdiag::tick();')
    a.before('            int32_t completed =','            measure.released=hbgdiag::tick();')
    close='    int32_t shutdown_rc = sched_ctx_.shutdown(thread_idx, runtime);'
    a.before(close if f else '    if(!sched_ctx_.v3_stop_writers(thread_idx)) return -1;','    measure.quit=hbgdiag::tick();')
    a.before(close,'''    measure.joined=hbgdiag::tick();
    measure.report(thread_idx);''')
    layout='''            if(auto *audit=static_cast<GraphExecution *>(slot.graph_context)){
                auto &stat=hbgdiag::cpu[thread_idx];
                ++stat.graphs;
                if(%s)++stat.reuse;else ++stat.full;
                if(stat.graphs==1){
                    using GE=GraphExecution;
                    auto md=[](const void *p){return unsigned(uintptr_t(p)%%128);};
                    LOG_INFO("[V3-measure-abi] tid=%%d bytes=%%d align=%%d addr=%%u ctl=%%d lock=%%d rem=%%d ret=%%d pub=%%d pos=%%d mat=%%d",
                        thread_idx,int(sizeof(GE)),int(alignof(GE)),md(audit),
                        int(offsetof(GE,control)),int(offsetof(GE,materialize_busy)),
                        int(offsetof(GE,remaining_tasks)),int(offsetof(GE,retired_tasks)),
                        int(offsetof(GE,published_tasks)),int(offsetof(GE,route_cursor)),int(offsetof(GE,materialized_tasks)));
                    LOG_INFO("[V3-measure-stride] tid=%%d slot=%%d state=%%d tsa=%%u slots=%%u ack=%%d ackmod=%%u ticket=%%d ticketmod=%%u queue=%%d qmod=%%u",
                        thread_idx,int(sizeof(ChipTaskSlotState)),int(sizeof(audit->task_states[0])),md(audit->task_states),
                        md(audit->task_storage),int(sizeof(drain_ack_tokens_[0])),md(drain_ack_tokens_),
                        int(sizeof(sched_->early_dispatch_doorbell_table[0])),md(sched_->early_dispatch_doorbell_table),
                        int(sizeof(sp_queues_[0])),md(sp_queues_));
                }
            }'''%('false' if f else 'audit->v3_reused')
    if f:b.after('            if (graph_execution_localize(slot, image) == nullptr) slot.graph_context = nullptr;',layout)
    else:b.after('            previous=graph_execution_localize(slot,image,previous);',layout)
    if not f:
        h.before('        v3_idle_[t].set(h);','        ++hbgdiag::cpu[t].hintOps;hbgdiag::cpu[t].hintWrite+=v3_idle_[t].last!=h;')
        h.before('        if(!sp_queues_[t].push(s,completed_)){','        ++hbgdiag::cpu[t].donePut;')
    else:
        c.before('            sp_queues_[thread_idx].push(&slot_state);','            ++hbgdiag::cpu[thread_idx].donePut;')
        c.before('                    sp_queues_[thread_idx].push(execution->outer_slot);','                    ++hbgdiag::cpu[thread_idx].donePut;')
    d.change('            while ((slot = sp_queues_[s].pop()) != nullptr) {',
             '''            auto &acct=hbgdiag::cpu[thread_idx];
            while ((++acct.donePoll,slot = sp_queues_[s].pop()) != nullptr) {
                ++acct.doneGet;''')
    # Instrument the queue frontier itself. Extra peek of enqueue_pos after a miss is counted.
    s.after('    uint64_t size() {','        if(hbgdiag::local().chainQ==this)++hbgdiag::local().peek;')
    begin=s.raw.index('    int pop_values(Output *out, TaskId *task_id_snapshots, int max_count) {')
    end=s.raw.index('        LaneDemandCounter::Batch demand;',begin)
    p=Edit('pop_values',s.raw[begin:end])
    p.before('        uint64_t pos;','''        auto &meter=hbgdiag::local();
        bool tailQ=meter.chainQ==this;
        if(tailQ)++meter.attempts;''')
    p.before('            pos = dequeue_pos.load','            if(tailQ)++meter.headRead;')
    p.before('                int64_t seq = slot->sequence.load','                if(tailQ)++meter.seqRead;')
    p.change('            if (count == 0) return 0;', '''            if (count == 0) {
                if(tailQ){
                    ++meter.emptyQ;
                    meter.blocked+=enqueue_pos.load(std::memory_order_relaxed)>pos;
                }
                return 0;
            }''')
    p.before('            if (dequeue_pos.compare_exchange_weak(', '            if(tailQ)++meter.qCas;')
    p.change('                )) {\n                break;\n            }',
             '                )) {\n                if(tailQ)++meter.qDone;\n                break;\n            }\n            if(tailQ)++meter.qLost;')
    s.raw=s.raw[:begin]+p.raw+s.raw[end:]
    s.after('    int32_t graph_route_ready_roots(GraphExecution &execution) {',
            '''        auto &metric=hbgdiag::local();
        ++metric.routes;''')
    s.before('        const int32_t published = execution.published_tasks.load(std::memory_order_acquire);',
             '        ++metric.readUpper;')
    s.before('            if (!execution.route_cursor.compare_exchange_weak(', '            ++metric.routeTry;')
    s.before('            if (execution.fanin_offsets[i] == execution.fanin_offsets[i + 1]) {',
             '            ++metric.steps;++metric.nonempty;')
    s.before('        return routed;','        metric.routed+=routed;')
    if not f:
        s.change('        int start=hbg3::route_range(execution.route_cursor,published);',
            '''        int start=execution.route_cursor.load(hbg3::relaxed);
        while(start<published){
            ++metric.routeTry;
            if(execution.route_cursor.compare_exchange_weak(start,published,hbg3::both,hbg3::relaxed))break;
        }
        if(start<published){++metric.nonempty;metric.steps+=published-start;}
        else ++metric.routeSkip;''')
    s.before('        graph_execution_signal_external_ready(*execution);',
             '        hbgdiag::of(*execution).ext=hbgdiag::tick();')
    c.before('            execution->store_completed(u);','            hbgdiag::resolved(*execution,u);')
    c.after('            const bool graph_done = graph_execution_complete_sub_task(*execution);',
            '            if(graph_done)hbgdiag::of(*execution).retire=hbgdiag::tick();')
    s.before('        execution->store_completed(task_index);','        hbgdiag::resolved(*execution,task_index);')
    s.after('        const bool graph_completed = graph_execution_complete_sub_task(*execution);',
            '        if(graph_completed)hbgdiag::of(*execution).retire=hbgdiag::tick();')
    s.before('        execution.published_tasks.store(last, std::memory_order_release);' if f else
             '        hbg3::publish_prefix(execution.published_tasks,execution.control,last);',
             '        hbgdiag::prefix(execution,first,last);')
    s.before('            if (!execution.is_completed(execution.fanin_indices[begin + row])) {',
             '            ++hbgdiag::local().wakeScan;')
    s.after('    void register_graph_wake(GraphExecution &execution, ChipTaskSlotState *producer, ChipTaskSlotState *consumer) {',
            '        auto &wm=hbgdiag::local();++wm.wakeTry;')
    s.before('                consumer->next_in_wake_list = expected;\n                if (producer->wake_list_head.compare_exchange_weak(\n                        expected, consumer, std::memory_order_acq_rel, std::memory_order_relaxed',
             '                ++hbgdiag::local().wakeCas;',2)
    s.change('                        expected, consumer, std::memory_order_acq_rel, std::memory_order_relaxed\n                    )) {\n                    return;\n                }',
             '                        expected, consumer, std::memory_order_acq_rel, std::memory_order_relaxed\n                    )) {\n                    return;\n                }else ++hbgdiag::local().wakeLost;',2)
    # Cycle counts and release paths. The diagnostic always exits before the next call.
    s.after('    inline void enqueue_early_dispatch_candidate(ChipTaskSlotState &consumer) {',
            '''        auto &cnt=hbgdiag::local();
        ++cnt.enterED;
        if(consumer.task_kind==TaskKind::GRAPH)++cnt.outerED;
        if(consumer.task_attrs.requires_sync_start() && consumer.graph_context)
            hbgdiag::first(hbgdiag::of(consumer).syncTry,hbgdiag::tick());''')
    s.before('            enqueue_early_dispatch_candidate(root);',
             '''            ++hbgdiag::local().roots;
            if(root.graph_context)hbgdiag::first(hbgdiag::of(root).exposed,hbgdiag::tick());''')
    s.before('                stage_graph_roots_early(consumer);','                ++cnt.offered;')
    s.before('        const TaskId task_id = consumer.to_descriptor().task_id;',
             '        ++cnt.queuedED;')
    s.after('        if (!queued) {','            ++cnt.failED;')
    s.after('    inline bool try_early_dispatch_release(ChipTaskSlotState &slot_state) {',
            '''        auto &diag=hbgdiag::local();
        if(slot_state.task_attrs.requires_sync_start() && slot_state.graph_context)
            hbgdiag::first(hbgdiag::of(slot_state).ready,hbgdiag::tick());''')
    s.before('                uint64_t owned = claim_all_staged_doorbell_bits(payload.staged_core_mask[w]);',
             '                ++diag.exchanges;')
    s.before('                ring_staged_doorbell_bits(w, owned);','''                auto nr=__builtin_popcountll(owned);
                diag.byR+=nr;
                if(!nr)++diag.zeroEmpty;''')
    s.before('            for (int w = 0; w < EARLY_DISPATCH_CORE_MASK_WORDS; w++) {\n                ++diag.exchanges;',
             '            ++diag.releases;')
    s.after('    inline bool account_published_blocks(ChipTaskSlotState &slot_state, int32_t count) {',
            '''        auto &diag=hbgdiag::local();++diag.chunks;
        diag.published+=count;
        if(slot_state.ed_flags&ED_FLAG_TRACKED)++diag.tracked;''')
    if 'v3_sinks.fetch_sub' in s.raw:
        s.before('        const int16_t total = static_cast<int16_t>(\n            slot_state.to_payload().published_block_count.fetch_add(',
                 '''#if V3_CUT>=4
        if(auto *x=sub_task_execution_of(slot_state)){
            if(x->task_count!=289 && hbg3::shape(x->task_count).sink(slot_state.sub_task_local_id)){
                auto &r=hbgdiag::of(*x);auto t=hbgdiag::tick();
                hbgdiag::first(r.firstsink,t);r.lastsink=t;
                ++r.parts;r.blocks+=count;
            }
        }
#endif''')
        s.before('                if(execution->v3_sinks.fetch_sub(1,hbg3::both)==1){',
                 '                ++hbgdiag::of(*execution).terms;')
        s.after('                if(execution->v3_sinks.fetch_sub(1,hbg3::both)==1){',
                '                    hbgdiag::of(*execution).certificate=hbgdiag::tick();')
    s.before('        if (slot_state.ed_publish_list_head.load(std::memory_order_acquire) == ED_PUBLISH_LIST_SENTINEL) return;',
             '        auto &mm=hbgdiag::local();++mm.seals;')
    s.change('        if (slot_state.ed_publish_list_head.load(std::memory_order_acquire) == ED_PUBLISH_LIST_SENTINEL) return;',
             '        if (slot_state.ed_publish_list_head.load(std::memory_order_acquire) == ED_PUBLISH_LIST_SENTINEL){++mm.sealsSkip;return;}')
    s.before('        if (head == nullptr) return;\n#if SIMPLER_SCHED_PROFILING\n        ed_publish_stats.chains_detached',
             '        if(!head)++mm.sealsNone;')
    s.after('        if (!ed_publish_drain_queue.push(head)) {','            ++mm.drop;')
    s.after('    bool advance_ed_publish_scan(ChipTaskSlotState &c) {','        auto &ms=hbgdiag::local();++ms.check;')
    s.before('            const int32_t producer_index =\n                execution == nullptr ? fanin[i]',
             '            ++ms.stepsED;')
    s.before('            ChipTaskSlotState *expected = producer.ed_publish_list_head.load(std::memory_order_acquire);',
             '            ++ms.readsED;')
    s.before('                if (producer.ed_publish_list_head.compare_exchange_weak(', '                ++ms.attemptED;')
    s.before('                    hung = true;', '                    ++ms.casED;')
    s.after('            if (hung) {','                ++ms.hung;')
    # Observe the existing tests and retain their original success and failure order.
    s.after('    inline bool try_launch_sync_start_cohort(ChipTaskSlotState &slot_state) {',
            '''        auto &obs=hbgdiag::local();
        auto &mwave=hbgdiag::of(slot_state);
        ++obs.tryRing;++mwave.seen;''')
    if f:
        s.before('        int32_t staged_cores = 0;','        obs.pollMask+=EARLY_DISPATCH_CORE_MASK_WORDS;')
        s.change('        if (running_cores != staged_cores) return false;',
                 '        if (running_cores != staged_cores){++obs.notRunning;return false;}')
    else:
        s.change('        if (running_cores != 72) return false;', '        if (running_cores != 72){++obs.notRunning;return false;}')
        s.change('        if (slot_state.to_payload().staged_core_mask[0].load(hbg3::seq)!=~uint64_t{0} ||',
                 '        if ((++obs.pollMask,slot_state.to_payload().staged_core_mask[0].load(hbg3::seq))!=~uint64_t{0} ||')
        s.change('            slot_state.to_payload().staged_core_mask[1].load(hbg3::seq)!=uint64_t{255}) return false;',
                 '            (++obs.pollMask,slot_state.to_payload().staged_core_mask[1].load(hbg3::seq))!=uint64_t{255}) return false;')
    s.change('''        if (slot_state.to_payload().early_dispatch_state.load(std::memory_order_seq_cst) != EARLY_DISPATCH_DISPATCHED)
            return false;
        if (!try_claim_early_dispatch_launch(slot_state.to_payload())) return false;''',
             '''        hbgdiag::first(mwave.running,hbgdiag::tick());
        if (slot_state.to_payload().early_dispatch_state.load(std::memory_order_seq_cst) != EARLY_DISPATCH_DISPATCHED){
            ++obs.notReady;return false;
        }
        ++mwave.cas;
        if (!try_claim_early_dispatch_launch(slot_state.to_payload())){++mwave.lost;++obs.casMiss;return false;}
        ++obs.won;
        mwave.winner=hbgdiag::tick();''')
    s.before('        bool emitted=ring_all_staged_doorbells(slot_state);','        mwave.bell0=hbgdiag::tick();')
    s.after('        bool emitted=ring_all_staged_doorbells(slot_state);\n        wmb();','        mwave.finish=hbgdiag::tick();')
    s.after('        bool emitted=ring_all_staged_doorbells(slot_state);','        mwave.bellN=hbgdiag::tick();')
    # Each call of ring is now made from exactly one of gather or Cohort::release.
    # Count emitted commands once after the full 72-command validated group.
    s.after('        mwave.finish=hbgdiag::tick();',
            '        if(emitted)hbgdiag::local().gatedRuns+=hbg3::cohort_cores;')
    if not f:
        s.after('    inline void cancel_early_sync_drain(ChipTaskSlotState &s) {',
                '        ++hbgdiag::local().withdraw;')
    # Actual core register submissions. A first/last timestamp brackets the group
    # writes, not the instant at which a particular core sees a bus transaction.
    h.before('        write_reg(h.reg_addr, RegId::DATA_MAIN_BASE, static_cast<uint64_t>(h.reg_task_id));',
             '        ++hbgdiag::cpu[thread_idx].ordinary;')
    if not f:
        h.before('            if(cohort) {' if 'if(cohort)' in h.raw else '            sched_->deposit(c,h.reg_task_id);',
                 '            ++hbgdiag::cpu[thread_idx].low;')
    c.before('                    promoted->to_payload().running_slot_count.fetch_add(1, std::memory_order_seq_cst);',
             '''                    ++hbgdiag::cpu[thread_idx].promote;
                    ++hbgdiag::of(*promoted).promoted;''')
    c.before('            result.staged_blocks += claim;',
             '''            auto &events=hbgdiag::cpu[thread_idx];
            auto &row=hbgdiag::of(*slot_state);
            ++row.batches;
            hbgdiag::first(row.start,hbgdiag::tick());''')
    c.before('            const bool owns_seal = sched_->account_published_blocks(*slot_state, claim);',
             '''            row.fill=hbgdiag::tick();
            if(gated){row.gated+=handle_count;events.groupGate+=handle_count;}
            else {row.plain+=handle_count;events.groupPlain+=handle_count;}''')
    c.after('            uint64_t my_mask[EARLY_DISPATCH_CORE_MASK_WORDS] = {0};',
             '            hbgdiag::first(row.firstcmd,hbgdiag::tick());')
    c.before('                    if (my_mask[w] != 0) {',
             '                    if(my_mask[w]!=0){++row.words;++events.orMx;}')
    c.after('                    my_mask[cid >> 6] |= 1ULL << (cid & 63);\n                }\n            }',
            '            row.tailcmd=hbgdiag::tick();')
    c.before('            if (owns_seal) sched_->seal_ed_publish_list(*slot_state);',
             '            row.staged=hbgdiag::tick();')
    d.after('    const bool owns_seal = sched_->account_published_blocks(*c, staged);',
            '''    auto &edobs=hbgdiag::cpu[thread_idx];
    edobs.ordinaryBatches+=n>0;
    edobs.eligible+=n;''')
    d.before('    bool released =\n        staged > 0 && c->to_payload().early_dispatch_state.load',
             '''    for(int w=0;w<EARLY_DISPATCH_CORE_MASK_WORDS;w++)edobs.orEd+=my_cores[w]!=0;''')
    d.after('    if (released) {\n        uint64_t owned[EARLY_DISPATCH_CORE_MASK_WORDS] = {0};',
            '        ++edobs.lateTrips;')
    d.after('                    SchedulerState::claim_late_staged_doorbell_bits(c->to_payload().staged_core_mask[w], my_cores[w]);',
            '''                ++edobs.lateTry;
                edobs.lateWon+=owned[w]!=0;
                edobs.lateLost+=owned[w]==0;
                edobs.byLate+=__builtin_popcountll(owned[w]);''')
    d.before('            const bool all_published = sched_->advance_ed_publish_scan(*waiter);',
             '            auto &sweep=hbgdiag::cpu[thread_idx];++sweep.revisit;')
    d.before('            if (all_published) sched_->enqueue_early_dispatch_candidate(*waiter);',
             '            if(all_published)++sweep.sent;else ++sweep.terminal;')
    if 'int32_t SchedulerContext::v3_tail(' in d.raw:
        i=d.raw.index('int32_t SchedulerContext::v3_tail(')
        tail=Edit(d.path+'::tail',d.raw[i:])
        tail.change('    auto now=[](){return get_sys_cnt_aicpu();};',
                    '''    auto &qm=hbgdiag::cpu[tid];
    auto now=[&](){++qm.sClock;return get_sys_cnt_aicpu();};''')
        tail.before('        if constexpr(Profile)++loops;', '        ++qm.checks;')
        tail.before('                if constexpr(Profile)++visited;', '                ++qm.revisit;')
        tail.before('                    if constexpr(Profile)++offered;\n                } else if constexpr(Profile)++rehang;',
                    '                    ++qm.sent;')
        tail.change('                } else if constexpr(Profile)++rehang;',
                    '                } else {++qm.terminal;if constexpr(Profile)++rehang;}')
        tail.before('                d+=ex->published_tasks.load(hbg3::acq);','                ++qm.idlePause;')
        tail.before('                        const int high=e->published_tasks.load(hbg3::acq);','                        ++qm.readUpper;')
        tail.before('                wait+=spent;', '                qm.observe(spent);')
        d.raw=d.raw[:i]+tail.raw
    # Only count performed operations. Unavailable branches compile away.
    clocks(a,s,d)
    if not label:return
    with tempfile.TemporaryDirectory(dir=ROOT.parent/'tmp') as directory:
        blobs={H+'v3_observe.h':str(HERE/'observe_plus.h')}
        for j,(path,e) in enumerate(files.items()):
            p=Path(directory)/str(j)
            p.write_bytes(('\n'.join(line.rstrip() for line in e.raw.splitlines()).rstrip()+'\n').encode())
            blobs[path]=str(p)
        derive(label,'Independent CPU counter companion to '+parent+'. Not admissible for ranking.',parent,{'DIAG':2},blobs)
if __name__=='__main__':
    for x in sys.argv[1:]:
        label,parent=x.split('=')
        emit(label,parent)
