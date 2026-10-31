#!/usr/bin/env python3
import time
import sys
from asc_submit import Api

env = {}
with open('ios/deploy.env') as f:
    for line in f:
        line = line.strip()
        if line and not line.startswith('#') and '=' in line:
            k, v = line.split('=', 1)
            env[k.strip()] = v.strip().strip('\"\'')

api = Api(env['ASC_KEY_ID'], env['ASC_ISSUER_ID'], env['ASC_KEY_PATH'])
r = api.call('GET', '/apps?filter[bundleId]=rs.antonijevic.rigMaster')
app_id = r['data'][0]['id']
version_id = 'b4865f4f-bd45-4f7c-8f95-c7cd79f3df23'

print("Waiting for Build 8 to appear in App Store Connect...")
build8 = None
for i in range(40): # Poll for up to ~15 minutes
    try:
        r = api.call('GET', f'/builds?filter[app]={app_id}&sort=-uploadedDate&limit=5')
        for b in r.get('data', []):
            if b['attributes']['version'] == '8':
                build8 = b
                break
        if build8:
            state = build8['attributes']['processingState']
            print(f"[{i*20}s] Build 8 found! State: {state}")
            if state == 'VALID':
                break
            elif state == 'FAILED':
                print("Build 8 processing FAILED on Apple servers.")
                sys.exit(1)
        else:
            print(f"[{i*20}s] Build 8 not visible yet in API. Waiting...")
    except Exception as e:
        print(f"Transient error querying API: {e}")
    
    time.sleep(20)

if not build8 or build8['attributes']['processingState'] != 'VALID':
    print("Timed out waiting for Build 8 to become VALID.")
    sys.exit(1)

build8_id = build8['id']
print(f"Attaching Build 8 ({build8_id}) to App Store Version 1.0.1 ({version_id})...")
attach_res = api.call('PATCH', f'/appStoreVersions/{version_id}/relationships/build', json={
    'data': {
        'type': 'builds',
        'id': build8_id
    }
})

print("Verifying attached build...")
check = api.call('GET', f'/appStoreVersions/{version_id}/build')
print("Successfully attached build:", check['data']['attributes']['version'], "| ID:", check['data']['id'])
