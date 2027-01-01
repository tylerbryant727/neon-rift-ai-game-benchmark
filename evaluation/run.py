import argparse
import json
import subprocess
import time
from pathlib import Path

SUITES = [
    ('rules', 'res://tests/test_rules.gd', 'RULES_SUITE_COMPLETE'),
    ('scene', 'res://tests/test_scene.gd', 'SCENE_SUITE_COMPLETE'),
    ('progression', 'res://tests/test_progression.gd', 'PROGRESSION_SUITE_COMPLETE'),
    ('motor', 'res://tests/test_motor.gd', 'MOTOR_SUITE_COMPLETE'),
    ('pose', 'res://tests/test_pose.gd', 'POSE_SUITE_COMPLETE'),
    ('transitions', 'res://tests/test_motion_transitions.gd', 'TRANSITIONS_SUITE_COMPLETE'),
    ('limbs', 'res://tests/test_limbs.gd', 'LIMBS_SUITE_COMPLETE'),
    ('platforms', 'res://tests/test_platforms.gd', 'PLATFORMS_SUITE_COMPLETE'),
    ('lift', 'res://tests/test_lift.gd', 'LIFT_SUITE_COMPLETE'),
    ('enemy', 'res://tests/test_enemy.gd', 'ENEMY_SUITE_COMPLETE'),
    ('player_combat', 'res://tests/test_player_combat.gd', 'PLAYER_COMBAT_SUITE_COMPLETE'),
    ('combat_presentation', 'res://tests/test_combat_presentation.gd', 'COMBAT_PRESENTATION_SUITE_COMPLETE'),
    ('audio', 'res://tests/test_audio.gd', 'AUDIO_SUITE_COMPLETE'),
    ('character_art', 'res://tests/test_character_art.gd', 'CHARACTER_ART_SUITE_COMPLETE'),
    ('session', 'res://tests/test_session.gd', 'SESSION_SUITE_COMPLETE'),
    ('facility', 'res://tests/test_facility.gd', 'FACILITY_SUITE_COMPLETE'),
    ('playthrough', 'res://tests/test_playthrough.gd', 'PLAYTHROUGH_SUITE_COMPLETE'),
    ('view', 'res://tests/test_view.gd', 'VIEW_SUITE_COMPLETE'),
    ('settings', 'res://tests/test_settings.gd', 'SETTINGS_SUITE_COMPLETE'),
    ('touch', 'res://tests/test_touch.gd', 'TOUCH_SUITE_COMPLETE'),
    ('sector', 'res://tests/test_sector.gd', 'SECTOR_SUITE_COMPLETE'),
]

def execute(command, marker=None):
    start = time.monotonic()
    try:
        result = subprocess.run(command, capture_output=True, text=True, timeout=120)
        output = result.stdout + '\n' + result.stderr
        errors = ('SCRIPT ERROR', 'Parse Error', 'ERROR:', 'FAIL:')
        passed = result.returncode == 0 and (marker is None or marker in result.stdout) and not any(e in output for e in errors)
        return dict(status='passed' if passed else 'failed', returncode=result.returncode, seconds=round(time.monotonic()-start, 3), stdout=result.stdout, stderr=result.stderr)
    except (OSError, subprocess.TimeoutExpired) as exc:
        return dict(status='not_verified', error=str(exc))

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--godot', default='godot')
    parser.add_argument('--report', type=Path)
    args = parser.parse_args()
    game = Path(__file__).resolve().parents[1] / 'game'
    base = [args.godot, '--headless', '--path', str(game)]
    checks = {'import': execute(base + ['--editor', '--import'])}
    for name, script, marker in SUITES:
        checks[name] = execute(base + ['--script', script], marker)
    checks['launch'] = execute(base + ['--quit-after', '120'])
    statuses = [c['status'] for c in checks.values()]
    status = 'failed' if 'failed' in statuses else 'not_verified' if 'not_verified' in statuses else 'passed'
    report = dict(status=status, checks=checks)
    payload = json.dumps(report, indent=2)
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(payload + '\n', encoding='utf-8')
    print(payload)
    return {'passed': 0, 'failed': 1, 'not_verified': 2}[status]

if __name__ == '__main__':
    raise SystemExit(main())
