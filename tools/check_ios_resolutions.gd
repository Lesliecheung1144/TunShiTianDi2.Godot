extends SceneTree

const SIZES := [Vector2i(2556, 1179), Vector2i(2796, 1290), Vector2i(1334, 750), Vector2i(2360, 1640), Vector2i(1280, 720)]
const OUT_DIR := "res://build/ios_res_shots"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var abs_out := ProjectSettings.globalize_path(OUT_DIR)
	var mk := DirAccess.make_dir_recursive_absolute(abs_out)
	if mk != OK and mk != ERR_ALREADY_EXISTS:
		print("ERROR: failed to create output dir: ", abs_out, " err=", mk)
		quit(1)
		return

	var scene_path := "res://game/launcher/start.tscn"
	if not ResourceLoader.exists(scene_path):
		print("ERROR: scene not found: ", scene_path)
		quit(1)
		return
	var packed := load(scene_path)
	if packed == null:
		print("ERROR: failed to load scene: ", scene_path)
		quit(1)
		return
	var inst = packed.instantiate()
	if inst == null:
		print("ERROR: failed to instantiate scene")
		quit(1)
		return
	root.add_child(inst)

	await create_timer(9.0).timeout

	for sz in SIZES:
		root.size = sz
		for i in 5:
			await process_frame
		await RenderingServer.frame_post_draw

		var tex := root.get_texture()
		if tex == null:
			print("ERROR: root texture null at ", sz)
			quit(1)
			return
		var img := tex.get_image()
		if img == null:
			print("ERROR: image null at ", sz)
			quit(1)
			return
		var fname := "%dx%d.png" % [sz.x, sz.y]
		var path := abs_out.path_join(fname)
		var err := img.save_png(path)
		print("shot ", sz, " saved=", err == OK, " img=", img.get_width(), "x", img.get_height())
		if err != OK:
			print("ERROR: save_png failed ", path, " err=", err)
			quit(1)
			return

	print("IOS_RES_SHOTS done")
	quit(0)