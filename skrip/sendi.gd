extends RefCounted
# Pembungkus satu tulang supaya bisa diputar seperti Node3D biasa

var kerangka: Skeleton3D
var nomor = -1
var asal = Vector3.ZERO

var rotation = Vector3.ZERO:
	set(v):
		rotation = v
		kerangka.set_bone_pose_rotation(nomor, Basis.from_euler(v, EULER_ORDER_XYZ).get_rotation_quaternion())

var geser = Vector3.ZERO:
	set(v):
		geser = v
		kerangka.set_bone_pose_position(nomor, asal + v)


func pasang(k, i):
	kerangka = k
	nomor = i
	asal = k.get_bone_rest(i).origin
	return self


# Letak tulang di dunia, untuk rambut dan efek
func letak():
	return kerangka.global_transform * kerangka.get_bone_global_pose(nomor)
