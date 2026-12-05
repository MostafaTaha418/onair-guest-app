"""Copies the backend's node-api.openapi.yaml into contracts/ without the routes the
guest app never calls (partner uploads and file links), which the client generator
(swagger_parser) cannot read anyway. Usage:

    python tool/sync_contract.py [path/to/onair-backend]
    dart run swagger_parser

The backend repo is the source of truth for this contract (GA-21).
"""
import re
import sys
from pathlib import Path

PARTNER_ONLY = {
    '/v1/uploads/{token}',
    '/v1/verification-documents/{documentId}/url',
    '/v1/files/{token}',
}

backend = Path(sys.argv[1] if len(sys.argv) > 1 else '../onair-backend')
source = (backend / 'contracts' / 'node-api.openapi.yaml').read_text(encoding='utf-8')
lines = source.replace('\r\n', '\n').split('\n')

kept = []
skipping = False
in_paths = False
for line in lines:
    if line.startswith('paths:'):
        in_paths = True
    elif in_paths and re.match(r'^\S', line):
        in_paths = False
        skipping = False
    if in_paths:
        match = re.match(r'^  (/\S+):\s*$', line)
        if match:
            skipping = match.group(1) in PARTNER_ONLY
    if not skipping:
        kept.append(line)

target = Path(__file__).resolve().parent.parent / 'contracts' / 'node-api.openapi.yaml'
target.write_text('\n'.join(kept), encoding='utf-8', newline='\n')
print('written', target, 'dropped', ', '.join(sorted(PARTNER_ONLY)))
