package game

// The About screen (December 26, 2026): the credits and the AI statement, and starting over. They
// were only in the page's footer, which the OpenGame build leaves out (tools/opengame.sh). A opens
// and closes it from any screen, as does a click or tap on the panel's hint; it takes no turn.

ABOUT_LINES := [?]string {
	"A Metaphor by TheGrumpyGameDev, 2026.",
	"",
	"Code, tests, sounds and draft text by",
	"Claude Code, an AI agent, at the",
	"author's direction.",
	"",
	"Tiles: Urizen by vurmux (CC0).",
	"Font: DINOBYTE by mby (CC BY 4.0,",
	"creativecommons.org/licenses/by/4.0).",
	"Sounds made with jsfxr.",
}

ABOUT_TEXT_Y :: 22
ABOUT_LINE_H :: 10
ABOUT_ROW_Y :: 132
ABOUT_ROW_H :: 14
ABOUT_BACK :: 0
ABOUT_START_OVER :: 1
ABOUT_ROWS :: 2

toggle_about :: proc(g: ^Game) {
	if g.mode == .About {
		g.mode = g.about_from
		return
	}
	g.about_from = g.mode
	g.about_row, g.about_sure = ABOUT_BACK, false
	g.mode = .About
}

about_command :: proc(g: ^Game, c: Command) {
	#partial switch c {
	case .North, .North_West, .North_East, .South, .South_West, .South_East:
		g.about_row = (g.about_row + 1) % ABOUT_ROWS
		g.about_sure = false
	case .Cancel:
		toggle_about(g)
	case .Confirm:
		about_choose(g)
	}
}

// Starting over takes two presses: the first asks.
@(private = "file")
about_choose :: proc(g: ^Game) {
	switch {
	case g.about_row == ABOUT_BACK:
		toggle_about(g)
	case !g.about_sure:
		g.about_sure = true
	case:
		start_over(g)
	}
}

// Forgets this climber for a new one, on a new seed drawn from the old climb. Sound stays as it was.
start_over :: proc(g: ^Game) {
	sound_off := g.sound_off
	init_game(g, g.seed ~ rng_next(&g.rng))
	g.sound_off = sound_off
}

about_pointer :: proc(g: ^Game, sx, sy: int) {
	if sx >= VIEW_W * TILE {
		return
	}
	for row in 0 ..< ABOUT_ROWS {
		y := ABOUT_ROW_Y + row * ABOUT_ROW_H
		if sy >= y - 3 && sy < y + ABOUT_ROW_H - 3 {
			if row != g.about_row {
				g.about_row, g.about_sure = row, false
			}
			about_choose(g)
			return
		}
	}
}

draw_about :: proc(f: ^Frame, g: ^Game) {
	print(f, "Blustery Bulwark of SPLORR!!", 12, 8, COLOR_CYAN)
	for line, i in ABOUT_LINES {
		print(f, line, 12, ABOUT_TEXT_Y + i * ABOUT_LINE_H, COLOR_LIGHT)
	}
	rows := [ABOUT_ROWS]string {
		ABOUT_BACK       = "Back",
		ABOUT_START_OVER = g.about_sure ? "Forget this climber? Again to be sure." : "Start over with a new climber",
	}
	for text, row in rows {
		y := ABOUT_ROW_Y + row * ABOUT_ROW_H
		if g.about_row == row {
			fill_rect(f, 2, y - 3, VIEW_W * TILE - 4, ABOUT_ROW_H, COLOR_DARK)
			print(f, ">", 4, y, COLOR_YELLOW)
		}
		print(f, text, 12, y, row == ABOUT_START_OVER && g.about_sure ? COLOR_ORANGE : COLOR_YELLOW)
	}
}
