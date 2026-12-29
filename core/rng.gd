class_name Rng
extends RefCounted
## Deterministic xorshift32 PRNG matching reference model.py:6-10 bit-for-bit.
## Uses explicit 32-bit masking because GDScript integers are 64-bit signed.
## Zero Node, physics, render, or network access.

const MASK32: int = 0xFFFFFFFF
const SEED_ZERO_REPLACEMENT: int = 0x9E3779B9
const DAILY_PREFIX: String = "arrowloom|daily|g1|"

var _state: int = SEED_ZERO_REPLACEMENT


func _init(seed_value: int = 0) -> void:
	var masked: int = seed_value & MASK32
	_state = masked if masked != 0 else SEED_ZERO_REPLACEMENT


func next_u32() -> int:
	var x: int = _state
	x = x ^ ((x << 13) & MASK32)
	x = x ^ (x >> 17)
	x = x ^ ((x << 5) & MASK32)
	_state = x
	return x


func below(n: int) -> int:
	if n <= 0:
		return 0
	return next_u32() % n


static func daily_seed(date_iso: String) -> int:
	var hex_digest: String = BoardConfig.sha256_hex(DAILY_PREFIX + date_iso)
	return ("0x" + hex_digest.substr(0, 8)).hex_to_int()
