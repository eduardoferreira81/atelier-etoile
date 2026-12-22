extends RefCounted
# Positions are centers in normalized studio coordinates.
const BOXES = {
 "wall":{"size":Vector2(125.0/680,180.0/770),"center":Vector2(592.5/680,310.0/770),"min":Vector2(0.15,0.22),"max":Vector2(0.90,0.56)},
 "table":{"size":Vector2(130.0/680,140.0/770),"center":Vector2(315.0/680,355.0/770),"min":Vector2(0.12,0.31),"max":Vector2(0.88,0.74)},
 "floor":{"size":Vector2(520.0/680,240.0/770),"center":Vector2(340.0/680,615.0/770),"min":Vector2(0.40,0.63),"max":Vector2(0.60,0.84)}
}

static func constrain(slot: String, point: Vector2) -> Vector2:
 if not BOXES.has(slot) or not point.is_finite(): return Vector2.ZERO
 var box = BOXES[slot]
 var half: Vector2 = box.size * 0.5
 return point.clamp((box.min as Vector2).max(half),(box.max as Vector2).min(Vector2.ONE-half))

static func default_position(slot: String) -> Vector2:
 return BOXES[slot].center if BOXES.has(slot) else Vector2.ZERO

static func rect(slot: String, point: Vector2, canvas: Rect2) -> Rect2:
 if not BOXES.has(slot): return Rect2()
 var extent: Vector2 = canvas.size * BOXES[slot].size
 var center = constrain(slot,point)
 return Rect2(canvas.position+canvas.size*center-extent*0.5,extent)
