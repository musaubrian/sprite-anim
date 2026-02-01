package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

Sprite :: struct {
	texture:       rl.Texture2D,
	position:      rl.Vector2,
	steps:         i32,
	frames_count:  i32,
	current_frame: i32,
	frame_rect:    rl.Rectangle,
}

main :: proc() {
	screen_width :: 1080
	screen_height :: 720
	rl.InitWindow(screen_width, screen_height, "Sprite Animation")
	rl.SetTargetFPS(30)

	debug := false

	explody_texture := rl.LoadTexture("resources/small_explody.png")
	defer rl.UnloadTexture(explody_texture)
	explody_sprite := Sprite {
		texture       = explody_texture,
		position      = rl.Vector2{cast(f32)(screen_width - (explody_texture.width / 8)), 10.0},
		steps         = 8,
		frames_count  = 0,
		current_frame = 0,
		frame_rect    = rl.Rectangle {
			0.0,
			0.0,
			cast(f32)(explody_texture.width / 8),
			cast(f32)(explody_texture.height),
		},
	}

	campfire_texture := rl.LoadTexture("resources/campfire.png")
	defer rl.UnloadTexture(campfire_texture)
	campfire_sprite := Sprite {
		texture       = campfire_texture,
		position      = rl.Vector2 {
			cast(f32)((screen_width / 2) - (campfire_texture.width / 5)),
			cast(f32)((screen_height / 2) - campfire_texture.height),
		},
		steps         = 5,
		frames_count  = 0,
		current_frame = 0,
		frame_rect    = rl.Rectangle {
			0.0,
			0.0,
			cast(f32)(campfire_texture.width / 5),
			cast(f32)(campfire_texture.height),
		},
	}

	scarfy_texture := rl.LoadTexture("resources/scarfy.png")
	defer rl.UnloadTexture(scarfy_texture)
	scarfy_sprite := Sprite {
		texture       = scarfy_texture,
		position      = rl.Vector2{10.0, cast(f32)(screen_height - scarfy_texture.height)},
		steps         = 6,
		frames_count  = 0,
		current_frame = 0,
		frame_rect    = rl.Rectangle {
			0.0,
			0.0,
			cast(f32)(scarfy_texture.width / 6),
			cast(f32)(scarfy_texture.height),
		},
	}

	tonado_texture := rl.LoadTexture("resources/tonado.png")
	defer rl.UnloadTexture(tonado_texture)
	tonado_sprite := Sprite {
		texture       = tonado_texture,
		position      = rl.Vector2 {
			cast(f32)(screen_width - (tonado_texture.width / 8)),
			cast(f32)(screen_height - tonado_texture.height),
		},
		steps         = 8,
		frames_count  = 0,
		current_frame = 0,
		frame_rect    = rl.Rectangle {
			0.0,
			0.0,
			cast(f32)(tonado_texture.width / 8),
			cast(f32)(tonado_texture.height),
		},
	}


	text := strings.clone_to_cstring(fmt.aprintf("Version: %s", version()))

	for !rl.WindowShouldClose() {
		if rl.IsKeyDown(rl.KeyboardKey.LEFT_CONTROL) && rl.IsKeyPressed(rl.KeyboardKey.Q) {break}
		if rl.IsKeyPressed(rl.KeyboardKey.D) {debug = !debug}

		frame(&explody_sprite)
		frame(&scarfy_sprite)
		frame(&tonado_sprite)
		frame(&campfire_sprite)

		rl.ClearBackground(rl.Color{23, 23, 23, 0})
		rl.BeginDrawing()
		defer rl.EndDrawing()

		rl.DrawText(text, 10, 10, 20, rl.RAYWHITE)
		if debug {
			draw_debug_texture(tonado_sprite.texture, 10, 30, tonado_sprite.frame_rect)
			draw_debug_texture(
				campfire_sprite.texture,
				10,
				10 + tonado_sprite.texture.height,
				campfire_sprite.frame_rect,
			)
		}

		rl.DrawTextureRec(
			campfire_sprite.texture,
			campfire_sprite.frame_rect,
			campfire_sprite.position,
			rl.ORANGE,
		)

		rl.DrawTextureRec(
			explody_sprite.texture,
			explody_sprite.frame_rect,
			explody_sprite.position,
			rl.WHITE,
		)

		rl.DrawTextureRec(
			scarfy_sprite.texture,
			scarfy_sprite.frame_rect,
			scarfy_sprite.position,
			rl.WHITE,
		)

		rl.DrawTextureRec(
			tonado_sprite.texture,
			tonado_sprite.frame_rect,
			tonado_sprite.position,
			rl.WHITE,
		)
	}
}

frame :: proc(sprite: ^Sprite) {
	sprite.frames_count += 1
	if sprite.frames_count >= (rl.GetFPS() / sprite.steps) {
		sprite.current_frame += 1
		sprite.frames_count = 0
		if sprite.current_frame >= sprite.steps {sprite.current_frame = 0}
		sprite.frame_rect.x =
			cast(f32)sprite.current_frame * cast(f32)(sprite.texture.width / sprite.steps)
	}
}

draw_debug_texture :: proc(texture: rl.Texture2D, x: i32, y: i32, frame_rect: rl.Rectangle) {
	rl.DrawTexture(texture, x, y, rl.WHITE)
	rl.DrawRectangleLines(x, y, texture.width, texture.height, rl.GREEN)
	rl.DrawRectangleLines(
		x + cast(i32)frame_rect.x,
		y + cast(i32)frame_rect.y,
		cast(i32)frame_rect.width,
		cast(i32)frame_rect.height,
		rl.PURPLE,
	)
}

version :: proc() -> string {
	hash := #config(COMMIT, "")
	return fmt.aprintfln("%s-%s", #config(TAG, ""), hash[:6])
}

