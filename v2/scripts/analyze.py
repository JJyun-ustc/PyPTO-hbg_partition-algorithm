"""Single entry for verifying immutable evidence and reconstructing all tabular results."""
from common import *
import measure, gold, audit, lanes, control, crosscheck, seams, mix_evidence, supplement, receipts, payback, host_intervals, integration, issuer, interaction

def main():
    conf=json.loads(read(BASE/'code'/'experiments.json'))
    receipts.receipts()
    gold.run(conf['gold'])
    crosscheck.crosscheck()
    measure.main()
    host_intervals.phases()
    payback.cumulative()
    interaction.interaction()
    audit.main()
    lanes.collect(conf['l1'])
    issuer.routes(conf['l1'])
    control.collect_control(conf['control'])
    seams.collect_seams(conf['control'])
    mix_evidence.collect_mix(conf['l1'])
    integration.validate()
    (OUT/'appendix.md').write_text(supplement.render(),encoding='utf8',newline='\n')
    print('Generated tables',OUT)
if __name__=='__main__':main()
