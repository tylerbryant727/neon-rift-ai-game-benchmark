import argparse
import json
import subprocess
import time
from pathlib import Path

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--godot', default='godot')
    args = parser.parse_args()
    game = Path(__file__).resolve().parents[1] / 'game'
    start = time.monotonic()
    try:
        result = subprocess.run([args.godot, '--headless', '--path', str(game), '--script', 'res://tests/test_rules.gd'], capture_output=True, text=True, timeout=120)
        verified = result.returncode == 0 and 'RULES_SUITE_COMPLETE' in result.stdout and 'FAIL:' not in result.stderr and 'SCRIPT ERROR' not in result.stderr
        report = dict(exit_code=0 if verified else 1, seconds=round(time.monotonic()-start,3), stdout=result.stdout, stderr=result.stderr, status='passed' if verified else 'failed')
    except (OSError, subprocess.TimeoutExpired) as exc:
        report = dict(exit_code=2, error=str(exc), status='not_verified')
    print(json.dumps(report, indent=2))
    return report['exit_code']

if __name__ == '__main__':
    raise SystemExit(main())
