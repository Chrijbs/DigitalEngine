class_name SkillMath
extends RefCounted

static func scale(level: float, max_val: float) -> float:
	return 1.0 + (max_val - 1.0) * (level / (level + 3.0))