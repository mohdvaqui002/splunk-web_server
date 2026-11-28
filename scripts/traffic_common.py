"""Bounded synthetic HTTP traffic. Only the fixed local demonstration server."""
import argparse
import datetime as dt
import http.client
import json
from pathlib import Path
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]

def parser(description):
    p = argparse.ArgumentParser(description=description)
    p.add_argument('--run-id', default=uuid.uuid4().hex)
    p.add_argument('--delay', type=float, default=0.25)
    return p

def request(path, run, scenario, agent='SOC-Lab-Browser/1.0', method='GET'):
    if not path.startswith('/') or path.startswith('//') or '\r' in path or '\n' in path:
        raise ValueError('Only relative local paths are allowed')
    conn = http.client.HTTPConnection('127.0.0.1', 8080, timeout=5)
    started = dt.datetime.now(dt.timezone.utc).isoformat()
    try:
        conn.request(method, path, headers={
            'Host': 'localhost', 'User-Agent': agent,
            'X-Lab-Run': run, 'X-Lab-Scenario': scenario, 'X-Lab-Synthetic': 'true'
        })
        response = conn.getresponse()
        response.read(65536)
        if response.getheader('X-Lab-Server') != 'splunk-web-security':
            raise RuntimeError('Target is not the expected local lab')
        return {'sent_at': started, 'uri': path, 'status': response.status,
                'lab_run': run, 'lab_scenario': scenario, 'synthetic': True}
    finally:
        conn.close()

def run_scenarios(scenarios, args):
    if not 0.2 <= args.delay <= 5:
        raise ValueError('Delay must be between 0.2 and 5 seconds (maximum 5 requests/sec)')
    total = sum(s.get('repeat', 1) * len(s['paths']) for s in scenarios)
    if total > 200:
        raise ValueError('Maximum 200 requests per invocation')
    request('/healthz', args.run_id, 'preflight')
    events = []
    for scenario in scenarios:
        for _ in range(scenario.get('repeat', 1)):
            for path in scenario['paths']:
                event = request(path, args.run_id, scenario['id'], scenario.get('user_agent', 'SOC-Lab-Browser/1.0'), scenario.get('method', 'GET'))
                event['expected_detection'] = scenario['expected_detection']
                events.append(event)
                time.sleep(args.delay)
    dest = ROOT / 'testing' / 'evidence'
    dest.mkdir(parents=True, exist_ok=True)
    # Run ids must not be allowed to become filesystem paths.
    safe_run = ''.join(c for c in args.run_id if c.isalnum() or c in '-_')[:80]
    outfile = dest / f'{safe_run}-{scenarios[0]["id"]}.json'
    outfile.write_text(json.dumps(events, indent=2), encoding='utf-8')
    print(json.dumps({'run_id': args.run_id, 'requests': len(events), 'evidence': str(outfile)}))
