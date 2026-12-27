extends Node

# REMOVE THIS FILE BEFORE SUBMITTING!

func _unhandled_key_input(event):
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_F12:
		await RenderingServer.frame_post_draw
		var img = get_viewport().get_texture().get_image()
		img.save_png("user://screenshot_%d.png" % Time.get_unix_time_from_system())
		print("Screenshot saved: ", img.get_size())
