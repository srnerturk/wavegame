class_name LooseParts
extends SpringBoneSimulator3D
## Cape, skirt and plume: they follow the pose of the clips, but late, and swing out.

## First bone, last bone, stiffness, drag, weight.
const CHAINS := [
	["cape1", "cape3", 1.6, 0.32, 0.5],
	["front1", "front2", 2.6, 0.4, 0.3],
	["back1", "back2", 2.6, 0.4, 0.3],
	["plume1", "plume3", 2.2, 0.25, 0.15],
]


func _ready() -> void:
	var skeleton := get_skeleton()
	for chain: Array in CHAINS:
		if skeleton.find_bone(chain[0]) < 0:
			continue
		var i := setting_count
		setting_count = i + 1
		set_root_bone_name(i, chain[0])
		set_end_bone_name(i, chain[1])
		set_extend_end_bone(i, true)
		set_end_bone_length(i, 0.2)
		set_stiffness(i, chain[2])
		set_drag(i, chain[3])
		set_gravity(i, chain[4])
