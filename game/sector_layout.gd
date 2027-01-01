extends RefCounted
# Shared gameplay/visual bounds; sector one preserves the original benchmark.
const FIRST := Rect2(420,408,100,22)
const RELAY := Rect2(390,408,150,22)
const PERIOD := 3.0
const LIVE_DURATION := 1.35
const WARNING_START := 2.65
static func hazard(sector: int) -> Rect2:
	return RELAY if sector == 2 else FIRST
static func phase(sector: int, elapsed: float) -> String:
	if sector == 1:
		return "live"
	var position := fposmod(elapsed, PERIOD)
	if position < LIVE_DURATION:
		return "live"
	if position >= WARNING_START:
		return "warning"
	return "safe"
