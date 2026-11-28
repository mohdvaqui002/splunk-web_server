import json
from traffic_common import ROOT, parser, run_scenarios

if __name__ == '__main__':
    p = parser('Generate harmless, labeled security indicators against localhost:8080')
    p.add_argument('--scenario', default='all')
    args = p.parse_args()
    scenarios = json.loads((ROOT / 'testing' / 'test_scenarios.json').read_text(encoding='utf-8'))
    selected = [s for s in scenarios if args.scenario in ('all', s['id'])]
    if not selected:
        p.error('Unknown scenario')
    run_scenarios(selected, args)
