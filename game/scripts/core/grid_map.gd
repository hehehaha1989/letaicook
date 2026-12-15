class_name GridMapData
extends RefCounted

enum Terrain {
	TERRAIN_PLAIN = 0,
	TERRAIN_COVER = 1,
	TERRAIN_WALL = 2,
}

const DIRS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

var width: int = 10
var height: int = 8
var cells: Array[int] = []


func _init(p_width: int = 10, p_height: int = 8) -> void:
	width = p_width
	height = p_height
	cells.resize(width * height)
	cells.fill(Terrain.TERRAIN_PLAIN)


func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < width and pos.y >= 0 and pos.y < height


func get_terrain(pos: Vector2i) -> int:
	if not in_bounds(pos):
		return Terrain.TERRAIN_WALL
	return cells[pos.y * width + pos.x]


func set_terrain(pos: Vector2i, terrain_type: int) -> void:
	if in_bounds(pos):
		cells[pos.y * width + pos.x] = terrain_type


func get_terrain_name(pos: Vector2i) -> String:
	match get_terrain(pos):
		Terrain.TERRAIN_PLAIN:
			return "平地"
		Terrain.TERRAIN_COVER:
			return "掩体 (DEF+2 / AVO+20%)"
		Terrain.TERRAIN_WALL:
			return "墙体 (不可通行)"
	return "未知"


func get_def_bonus(pos: Vector2i) -> int:
	if get_terrain(pos) == Terrain.TERRAIN_COVER:
		return 2
	return 0


func get_avo_bonus(pos: Vector2i) -> int:
	if get_terrain(pos) == Terrain.TERRAIN_COVER:
		return 20
	return 0


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func get_unit_at(pos: Vector2i, units: Array[UnitState]) -> UnitState:
	for u in units:
		if u.is_alive() and u.grid_pos == pos:
			return u
	return null


func get_reachable_tiles(unit: UnitState, units: Array[UnitState]) -> Dictionary:
	# Maps Vector2i -> best remaining move points.
	# Allies can be passed through, but you cannot end movement on an occupied tile (except your own).
	var best_rem: Dictionary = {}
	var queue: Array[Vector2i] = [unit.grid_pos]
	best_rem[unit.grid_pos] = unit.data.get_eff_move_range()

	var head: int = 0
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		var rem: int = best_rem[cur]
		if rem <= 0:
			continue

		for d in DIRS:
			var nxt: Vector2i = cur + d
			if not in_bounds(nxt):
				continue
			if get_terrain(nxt) == Terrain.TERRAIN_WALL:
				continue
			var occupant: UnitState = get_unit_at(nxt, units)
			if occupant != null and occupant.data.team != unit.data.team:
				continue
			var next_rem: int = rem - 1
			if not best_rem.has(nxt) or next_rem > int(best_rem[nxt]):
				best_rem[nxt] = next_rem
				queue.append(nxt)

	var valid_stops: Dictionary = {}
	for pos in best_rem.keys():
		var occupant: UnitState = get_unit_at(pos, units)
		if occupant == null or occupant == unit:
			valid_stops[pos] = best_rem[pos]
	return valid_stops


func get_shortest_path(from_pos: Vector2i, to_pos: Vector2i, unit: UnitState, units: Array[UnitState]) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if from_pos == to_pos:
		path.append(from_pos)
		return path

	var parent_map: Dictionary = {}
	var dist_map: Dictionary = {}
	var queue: Array[Vector2i] = [from_pos]
	dist_map[from_pos] = 0
	var max_move: int = unit.data.get_eff_move_range()

	var head: int = 0
	var found: bool = false
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		if cur == to_pos:
			found = true
			break
		var cur_dist: int = dist_map[cur]
		if cur_dist >= max_move:
			continue

		for d in DIRS:
			var nxt: Vector2i = cur + d
			if not in_bounds(nxt):
				continue
			if get_terrain(nxt) == Terrain.TERRAIN_WALL:
				continue
			var occupant: UnitState = get_unit_at(nxt, units)
			if occupant != null and occupant.data.team != unit.data.team:
				continue
			if not dist_map.has(nxt):
				dist_map[nxt] = cur_dist + 1
				parent_map[nxt] = cur
				queue.append(nxt)

	if not found:
		return path

	var rev: Array[Vector2i] = []
	var step: Vector2i = to_pos
	while true:
		rev.append(step)
		if step == from_pos:
			break
		step = parent_map[step]

	for i in range(rev.size() - 1, -1, -1):
		path.append(rev[i])
	return path


func get_attackable_tiles_from(pos: Vector2i, unit: UnitState) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	var min_r: int = unit.data.get_eff_min_range()
	var max_r: int = unit.data.get_eff_max_range()
	for y in range(height):
		for x in range(width):
			var p := Vector2i(x, y)
			var dist: int = manhattan(pos, p)
			if dist >= min_r and dist <= max_r and get_terrain(p) != Terrain.TERRAIN_WALL:
				tiles.append(p)
	return tiles


func get_attackable_enemies_from(pos: Vector2i, unit: UnitState, units: Array[UnitState]) -> Array[UnitState]:
	var targets: Array[UnitState] = []
	var min_r: int = unit.data.get_eff_min_range()
	var max_r: int = unit.data.get_eff_max_range()
	for other in units:
		if not other.is_alive():
			continue
		if other.data.team == unit.data.team:
			continue
		var dist: int = manhattan(pos, other.grid_pos)
		if dist >= min_r and dist <= max_r:
			targets.append(other)
	return targets
