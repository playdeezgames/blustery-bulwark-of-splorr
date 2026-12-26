#+build !js
package game

import "core:testing"

@(test)
test_about_opens_anywhere_and_goes_back :: proc(t: ^testing.T) {
	g := new_game()
	defer free(g)
	turn := g.turn
	for m in ([?]Mode{.Play, .Create, .Inventory, .Shop, .Automap, .Dead, .Learn, .End}) {
		g.mode = m
		command(g, .About)
		testing.expect_value(t, g.mode, Mode.About)
		command(g, .Cancel)
		testing.expect_value(t, g.mode, m)
		command(g, .About)
		command(g, .About)
		testing.expect_value(t, g.mode, m)
	}
	testing.expect_value(t, g.turn, turn)
}

@(test)
test_about_hint_can_be_clicked_on_the_first_screen :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)
	init_game(g, 7)
	pointer(g, PANEL_X + 2 + ABOUT_HINT_X + 4, SOUND_HINT_Y + 3, .Touch)
	testing.expect_value(t, g.mode, Mode.About)
	pointer(g, 20, ABOUT_ROW_Y + 3, .Touch)
	testing.expect_value(t, g.mode, Mode.Create)
}

@(test)
test_starting_over_asks_first :: proc(t: ^testing.T) {
	g := new_game()
	defer free(g)
	g.kills, g.sound_off = 5, true
	seed := g.seed
	command(g, .About)
	command(g, .South)
	command(g, .Confirm)
	testing.expect(t, g.mode == .About && g.about_sure && g.kills == 5)
	command(g, .North) // moving off the row forgets the first press
	command(g, .South)
	testing.expect(t, !g.about_sure)
	command(g, .Confirm)
	command(g, .Confirm)
	testing.expect_value(t, g.mode, Mode.Create)
	testing.expect_value(t, g.kills, 0)
	testing.expect(t, g.seed != seed && g.sound_off)
}

@(test)
test_about_lines_fit :: proc(t: ^testing.T) {
	for line in ABOUT_LINES {
		testing.expect(t, 12 + text_width(line) <= VIEW_W * TILE)
	}
	testing.expect(t, ABOUT_TEXT_Y + len(ABOUT_LINES) * ABOUT_LINE_H <= ABOUT_ROW_Y - 3)
}
