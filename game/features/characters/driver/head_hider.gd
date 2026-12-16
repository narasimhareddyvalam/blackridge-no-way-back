extends SkeletonModifier3D
## Ethan's head hidden from his own eyes in first person (C75; the rework's Plan A, task 3): while
## the camera at his eyes is the one drawing, his head bone is scaled to nothing, so the view is
## not from inside his skull; for any other camera (a cutscene's, a mirror's) his head is left as
## animated.

const BONE := "mixamorig_Head"
const HIDDEN := 0.001

var eye_camera: Camera3D
var _bone := -1


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null or eye_camera == null or not eye_camera.is_inside_tree():
		return
	if eye_camera.get_viewport().get_camera_3d() != eye_camera:
		return
	if _bone < 0:
		_bone = skeleton.find_bone(BONE)
	if _bone >= 0:
		skeleton.set_bone_pose_scale(_bone, Vector3.ONE * HIDDEN)
