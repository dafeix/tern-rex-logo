--!strict
-- Rex Dino Logo & Composer Pet plugin:
--   - Global styles.css provides the fire-breathing T-Rex welcome lockup + single T-Rex composer pet
--     with task-state animations (idle, work, ask/permission, error, sleep).
--   - Runtime settings (`tern.kv`) drive dynamic CSS overrides via `tern.css("settings", ...)`
--     and an interactive Settings Canvas opened from the command palette or widget bar.

local ui = tern.ui

local SETTINGS_KEY = "rex_logo_settings_v1"
local CANVAS_TAG = "rex-logo-settings"
local CANVAS_TITLE = "Rex Dino Pet"

type ScaleKey = "sm" | "md" | "lg"
type PreviewState = "auto" | "idle" | "work" | "ask" | "error" | "sleep"

type Settings = {
	petEnabled: boolean,
	welcomeEnabled: boolean,
	scale: ScaleKey,
	sleepDimmed: boolean,
	pauseUnfocused: boolean,
	preview: PreviewState,
}

local DEFAULTS: Settings = {
	petEnabled = true,
	welcomeEnabled = true,
	scale = "md",
	sleepDimmed = true,
	pauseUnfocused = true,
	preview = "auto",
}

local SCALE_VALUES: { [ScaleKey]: string } = {
	sm = "0.75",
	md = "1",
	lg = "1.25",
}

local SCALE_LABELS: { [ScaleKey]: string } = {
	sm = "Compact (48×42)",
	md = "Standard (64×56)",
	lg = "Large (80×70)",
}

local STATE_META: { { id: PreviewState, label: string, desc: string, frames: string, file: string } } = {
	{ id = "auto", label = "Auto (Live)", desc = "Follows OMP dock & overlay state", frames = "auto", file = "rex-pet-idle-dark.svg" },
	{ id = "idle", label = "Idle", desc = "Gentle breathing & tail sway", frames = "6f · 1.8s", file = "rex-pet-idle-dark.svg" },
	{ id = "work", label = "Working", desc = "Excited hop + sparks while running", frames = "6f · 0.84s", file = "rex-pet-work-dark.svg" },
	{ id = "ask", label = "Ask / Perm", desc = "Curious tilt + '?' bubble", frames = "4f · 1.2s", file = "rex-pet-ask-dark.svg" },
	{ id = "error", label = "Error", desc = "Sweat drop + '!' alert", frames = "4f · 0.9s", file = "rex-pet-error-dark.svg" },
	{ id = "sleep", label = "Sleep", desc = "Curled up + floating Zzz", frames = "4f · 2.4s", file = "rex-pet-sleep-dark.svg" },
}

local function sanitize(raw: any): Settings
	local s: Settings = {
		petEnabled = DEFAULTS.petEnabled,
		welcomeEnabled = DEFAULTS.welcomeEnabled,
		scale = DEFAULTS.scale,
		sleepDimmed = DEFAULTS.sleepDimmed,
		pauseUnfocused = DEFAULTS.pauseUnfocused,
		preview = DEFAULTS.preview,
	}
	if type(raw) ~= "table" then
		return s
	end
	if type(raw.petEnabled) == "boolean" then
		s.petEnabled = raw.petEnabled
	end
	if type(raw.welcomeEnabled) == "boolean" then
		s.welcomeEnabled = raw.welcomeEnabled
	end
	if raw.scale == "sm" or raw.scale == "md" or raw.scale == "lg" then
		s.scale = raw.scale
	end
	if type(raw.sleepDimmed) == "boolean" then
		s.sleepDimmed = raw.sleepDimmed
	end
	if type(raw.pauseUnfocused) == "boolean" then
		s.pauseUnfocused = raw.pauseUnfocused
	end
	if
		raw.preview == "auto"
		or raw.preview == "idle"
		or raw.preview == "work"
		or raw.preview == "ask"
		or raw.preview == "error"
		or raw.preview == "sleep"
	then
		s.preview = raw.preview
	end
	return s
end

local function load_settings(): Settings
	local ok, raw = pcall(tern.kv.get, SETTINGS_KEY)
	if not ok then
		return sanitize(nil)
	end
	return sanitize(raw)
end

local state: Settings = load_settings()

local function save_settings(next_state: Settings)
	state = sanitize(next_state)
	pcall(tern.kv.set, SETTINGS_KEY, state)
end

local function meter_right_offset(scale: ScaleKey): string
	if scale == "sm" then
		return "68px"
	elseif scale == "lg" then
		return "102px"
	end
	return "84px"
end

local function preview_css(mode: PreviewState): string
	if mode == "auto" then
		return ""
	end
	local light_file = "rex-pet-" .. mode .. ".svg"
	local dark_file = "rex-pet-" .. mode .. "-dark.svg"
	local size = if mode == "idle" or mode == "work" then "384px 56px" else "256px 56px"
	local anim = if mode == "idle"
		then "rex-pet-6f 1.8s steps(1, end) infinite"
		elseif mode == "work" then "rex-pet-6f 0.84s steps(1, end) infinite"
		elseif mode == "ask" then "rex-pet-4f 1.2s steps(1, end) infinite"
		elseif mode == "error" then "rex-pet-4f 0.9s steps(1, end) infinite"
		else "rex-pet-4f 2.4s steps(1, end) infinite"
	local light_filter = if mode == "error"
		then "drop-shadow(0 0 6px rgb(239 68 68 / 28%)) drop-shadow(0 2px 5px rgb(0 0 0 / 26%))"
		elseif mode == "work" then "drop-shadow(0 0 8px rgb(245 158 11 / 28%)) drop-shadow(0 2px 5px rgb(0 0 0 / 26%))"
		elseif mode == "ask" then "drop-shadow(0 0 7px rgb(14 165 233 / 28%)) drop-shadow(0 2px 5px rgb(0 0 0 / 26%))"
		elseif mode == "sleep" then "drop-shadow(0 2px 4px rgb(0 0 0 / 18%))"
		else "drop-shadow(0 2px 5px rgb(0 0 0 / 22%))"
	local dark_filter = if mode == "error"
		then "drop-shadow(0 0 9px rgb(255 85 85 / 35%)) drop-shadow(0 2px 6px rgb(0 0 0 / 48%))"
		elseif mode == "work" then "drop-shadow(0 0 10px rgb(255 184 108 / 34%)) drop-shadow(0 0 6px rgb(90 216 230 / 26%)) drop-shadow(0 2px 6px rgb(0 0 0 / 48%))"
		elseif mode == "ask" then "drop-shadow(0 0 9px rgb(139 233 253 / 34%)) drop-shadow(0 2px 6px rgb(0 0 0 / 48%))"
		elseif mode == "sleep" then "drop-shadow(0 0 6px rgb(166 136 250 / 22%)) drop-shadow(0 2px 4px rgb(0 0 0 / 38%))"
		else "drop-shadow(0 0 8px rgb(90 216 230 / 22%)) drop-shadow(0 2px 6px rgb(0 0 0 / 45%))"
	return string.format(
		[[
.sf-dock .sf-col[data-role^='omp.editor']::after {
	background-image: url(%s) !important;
	background-size: %s !important;
	filter: %s !important;
	animation: %s !important;
}
[data-theme='dark'] .sf-dock .sf-col[data-role^='omp.editor']::after {
	background-image: url(%s) !important;
	filter: %s !important;
}
]],
		light_file,
		size,
		light_filter,
		anim,
		dark_file,
		dark_filter
	)
end

local function apply_runtime_css()
	local chunks: { string } = {}
	local scale_val = SCALE_VALUES[state.scale] or "1"

	table.insert(
		chunks,
		string.format(
			":root { --rex-pet-scale: %s; }\n.sf-dock .sf-meter[data-role='omp.composer.context'] { right: %s; }\n",
			scale_val,
			if state.petEnabled then meter_right_offset(state.scale) else "16px"
		)
	)

	if not state.petEnabled then
		table.insert(chunks, ".sf-dock .sf-col[data-role^='omp.editor']::after { display: none !important; }\n")
	end

	if not state.welcomeEnabled then
		table.insert(
			chunks,
			[[
[data-role='omp.welcome.logo'] > * { display: block !important; }
[data-role='omp.welcome.logo'],
.sf-chat-reader [data-role='omp.welcome']:has(.sf-slot) [data-role='omp.welcome.logo'],
[data-theme='dark'] [data-role='omp.welcome.logo'],
[data-theme='dark'] .sf-chat-reader [data-role='omp.welcome']:has(.sf-slot) [data-role='omp.welcome.logo'],
.sf-chat-spine .sf-image[data-role='omp.welcome.logo'],
[data-theme='dark'] .sf-chat-spine .sf-image[data-role='omp.welcome.logo'] {
	width: initial !important;
	height: initial !important;
	background-image: none !important;
	filter: none !important;
	animation: initial !important;
}
[data-role='omp.welcome.wordmark'],
.sf-chat-console .sf-card[data-role='omp.welcome'] [data-role='omp.welcome.wordmark'] {
	display: initial !important;
	align-items: initial !important;
	font-size: initial !important;
	line-height: initial !important;
	color: var(--t1) !important;
}
[data-role='omp.welcome.wordmark'] > *,
.sf-chat-console .sf-card[data-role='omp.welcome'] [data-role='omp.welcome.wordmark'] > *,
.sf-chat-spine [data-role='omp.welcome.wordmark'] > * {
	display: initial !important;
	font-family: inherit !important;
	font-size: inherit !important;
	font-weight: inherit !important;
	line-height: inherit !important;
	letter-spacing: inherit !important;
	text-transform: none !important;
	color: var(--t1) !important;
	margin-bottom: 0 !important;
}
[data-role='omp.welcome.wordmark'] > *::before,
.sf-chat-console .sf-card[data-role='omp.welcome'] [data-role='omp.welcome.wordmark'] > *::before {
	display: none !important;
	content: none !important;
}
[data-role='omp.welcome.wordmark']::before {
	display: none !important;
	content: none !important;
}
[data-role='omp.welcome.lockup']:not(:has([data-role='omp.welcome.logo']))::before {
	display: none !important;
	content: none !important;
}
]]
		)
	end

	if not state.sleepDimmed then
		table.insert(
			chunks,
			[[
.sf-dock:is(.sf-folded, .sf-unfocused):not(:has([data-role='omp.working'], [data-role='omp.errorBanner'], [data-role='omp.hint.retry'], [data-role^='omp.editor.ask'])) .sf-col[data-role^='omp.editor']:not([data-tone='pending'])::after {
	background-image: url(rex-pet-idle.svg);
	background-size: 384px 56px;
	filter: drop-shadow(0 2px 5px rgb(0 0 0 / 22%));
	animation: rex-pet-6f 1.8s steps(1, end) infinite;
}
[data-theme='dark'] .sf-dock:is(.sf-folded, .sf-unfocused):not(:has([data-role='omp.working'], [data-role='omp.errorBanner'], [data-role='omp.hint.retry'], [data-role^='omp.editor.ask'])) .sf-col[data-role^='omp.editor']:not([data-tone='pending'])::after {
	background-image: url(rex-pet-idle-dark.svg);
	filter:
		drop-shadow(0 0 8px rgb(90 216 230 / 22%))
		drop-shadow(0 2px 6px rgb(0 0 0 / 45%));
}
]]
		)
	end

	if not state.pauseUnfocused then
		table.insert(
			chunks,
			[[
.sf-dock.sf-paused .sf-col[data-role^='omp.editor']::after,
.sf-chat-reader:is(.sf-blurred, .sf-unfocused, .sf-paused) [data-role='omp.welcome.logo'],
.sf-chat-reader:is(.sf-blurred, .sf-unfocused, .sf-paused) [data-role='omp.welcome.wordmark']::before,
.sf-chat-reader:is(.sf-blurred, .sf-unfocused, .sf-paused) [data-role='omp.welcome.lockup']:not(:has([data-role='omp.welcome.logo']))::before {
	animation-play-state: running !important;
}
]]
		)
	end

	if state.petEnabled and state.preview ~= "auto" then
		table.insert(chunks, preview_css(state.preview))
	end

	-- Preview tile styling inside the plugin's own Settings Canvas
	table.insert(
		chunks,
		[[
[data-role='rex.preview.stage'] {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
	padding: 12px 14px;
	border-radius: 10px;
	background: var(--chip-bg);
}
[data-role='rex.preview.sprite'] {
	width: 64px;
	height: 56px;
	flex-shrink: 0;
	background-repeat: no-repeat;
	image-rendering: pixelated;
	transform: scale(var(--rex-pet-scale, 1));
	transform-origin: center center;
}
[data-role='rex.preview.sprite'][data-mark='idle'] {
	background-image: url(rex-pet-idle.svg);
	background-size: 384px 56px;
	animation: rex-pet-6f 1.8s steps(1, end) infinite;
}
[data-theme='dark'] [data-role='rex.preview.sprite'][data-mark='idle'] {
	background-image: url(rex-pet-idle-dark.svg);
}
[data-role='rex.preview.sprite'][data-mark='work'] {
	background-image: url(rex-pet-work.svg);
	background-size: 384px 56px;
	animation: rex-pet-6f 0.84s steps(1, end) infinite;
}
[data-theme='dark'] [data-role='rex.preview.sprite'][data-mark='work'] {
	background-image: url(rex-pet-work-dark.svg);
}
[data-role='rex.preview.sprite'][data-mark='ask'] {
	background-image: url(rex-pet-ask.svg);
	background-size: 256px 56px;
	animation: rex-pet-4f 1.2s steps(1, end) infinite;
}
[data-theme='dark'] [data-role='rex.preview.sprite'][data-mark='ask'] {
	background-image: url(rex-pet-ask-dark.svg);
}
[data-role='rex.preview.sprite'][data-mark='error'] {
	background-image: url(rex-pet-error.svg);
	background-size: 256px 56px;
	animation: rex-pet-4f 0.9s steps(1, end) infinite;
}
[data-theme='dark'] [data-role='rex.preview.sprite'][data-mark='error'] {
	background-image: url(rex-pet-error-dark.svg);
}
[data-role='rex.preview.sprite'][data-mark='sleep'] {
	background-image: url(rex-pet-sleep.svg);
	background-size: 256px 56px;
	animation: rex-pet-4f 2.4s steps(1, end) infinite;
}
[data-theme='dark'] [data-role='rex.preview.sprite'][data-mark='sleep'] {
	background-image: url(rex-pet-sleep-dark.svg);
}
]]
	)

	tern.css("settings", table.concat(chunks, "\n"))
end

local function active_preview_sprite(): string
	if state.preview == "auto" then
		return "idle"
	end
	return state.preview
end

local function build_settings_view(): Node
	local preview_sprite = active_preview_sprite()
	local preview_desc = "Live mode: automatically switches across Idle, Working, Ask/Perm, Error, and Sleep."
	for _, item in STATE_META do
		if item.id == state.preview then
			preview_desc = item.label .. " — " .. item.desc .. " (" .. item.frames .. ")"
			break
		end
	end

	local scale_buttons: { Node } = {}
	for _, k in { "sm", "md", "lg" } do
		local key_typed: ScaleKey = k :: ScaleKey
		local label = if k == "sm" then "Compact" elseif k == "md" then "Standard" else "Large"
		table.insert(
			scale_buttons,
			ui.button(label, {
				key = "scale-" .. k,
				size = "sm",
				on = state.scale == key_typed,
				variant = if state.scale == key_typed then "primary" else "default",
				actions = { click = "scale:" .. k },
			})
		)
	end

	local preview_buttons: { Node } = {}
	for _, item in STATE_META do
		local is_on = state.preview == item.id
		table.insert(
			preview_buttons,
			ui.button(item.label, {
				key = "prev-" .. item.id,
				size = "sm",
				on = is_on,
				variant = if is_on then "primary" else "default",
				actions = { click = "preview:" .. item.id },
			})
		)
	end

	local state_rows: { { any } } = {}
	for _, item in STATE_META do
		if item.id ~= "auto" then
			local active_badge = if state.preview == item.id
				then { badge = { text = "Pinned", tone = "accent" } }
				elseif state.preview == "auto" and item.id == "idle" then { badge = { text = "Default", tone = "success" } }
				else { badge = { text = "Auto", tone = "muted" } }
			table.insert(state_rows, {
				item.label,
				item.desc,
				ui.span(item.frames, "num"),
				active_badge,
			})
		end
	end

	return ui.col({
		ui.node("row", { key = "head", justify = "between", align = "center" }, {
			ui.text({
				ui.span("Rex Dino Pet ", "title"),
				ui.span("Composer & Welcome Mascot", "muted"),
			}),
			ui.node("row", { gap = "sm", align = "center" }, {
				ui.badge(if state.petEnabled then "Pet On" else "Pet Off", if state.petEnabled then "success" else "muted"),
				ui.button("Reset", {
					key = "reset",
					icon = "reset",
					size = "sm",
					variant = "quiet",
					actions = { click = "reset" },
				}),
			}),
		}),

		ui.stats({
			{
				label = "Composer Pet",
				value = if state.petEnabled then "Enabled" else "Hidden",
				tone = if state.petEnabled then "success" else "muted",
			},
			{
				label = "Pet Size",
				value = SCALE_LABELS[state.scale],
			},
			{
				label = "Active Mode",
				value = if state.preview == "auto" then "Auto (Live)" else string.upper(state.preview),
				tone = if state.preview == "auto" then "accent" else "warning",
			},
			{
				label = "Welcome Lockup",
				value = if state.welcomeEnabled then "Rex T-Rex" else "Default OMP",
			},
		}),

		ui.card("Live Preview", {
			ui.el("div", { key = "stage", role = "rex.preview.stage" }, {
				ui.col({
					ui.text({
						ui.span(if state.petEnabled then "T-Rex is perched above the input box" else "T-Rex pet is currently hidden", "strong"),
					}),
					ui.text(ui.span(preview_desc, "muted")),
					ui.node("row", { gap = "xs" }, preview_buttons),
				}),
				ui.el("div", {
					key = "sprite",
					role = "rex.preview.sprite",
					mark = preview_sprite,
					title = "Rex T-Rex sprite (" .. preview_sprite .. ")",
				}),
			}),
		}, { key = "preview-card", icon = "sparkle", meta = if state.preview == "auto" then "live DOM" else "pinned override" }),

		ui.card("Appearance & Behavior", {
			ui.node("row", { key = "row-pet", justify = "between", align = "center" }, {
				ui.col({
					ui.text(ui.span("Composer Pet (above input)", "strong")),
					ui.text(ui.span("Show the single pixel T-Rex perched at the top-right of the OMP input box.", "muted")),
				}),
				ui.button(if state.petEnabled then "On" else "Off", {
					key = "toggle-pet",
					size = "sm",
					on = state.petEnabled,
					variant = if state.petEnabled then "primary" else "default",
					actions = { click = "toggle:petEnabled" },
				}),
			}),

			ui.rule(""),

			ui.node("row", { key = "row-welcome", justify = "between", align = "center" }, {
				ui.col({
					ui.text(ui.span("REX Welcome Logo & Fire Wordmark", "strong")),
					ui.text(ui.span("Replace the default OMP splash logo and wordmark with the fire-breathing T-Rex.", "muted")),
				}),
				ui.button(if state.welcomeEnabled then "On" else "Off", {
					key = "toggle-welcome",
					size = "sm",
					on = state.welcomeEnabled,
					variant = if state.welcomeEnabled then "primary" else "default",
					actions = { click = "toggle:welcomeEnabled" },
				}),
			}),

			ui.rule(""),

			ui.node("row", { key = "row-scale", justify = "between", align = "center" }, {
				ui.col({
					ui.text(ui.span("Pet Size", "strong")),
					ui.text(ui.span("Adjust T-Rex scale and automatically shift the context meter clear of its feet.", "muted")),
				}),
				ui.node("row", { gap = "xs" }, scale_buttons),
			}),

			ui.rule(""),

			ui.node("row", { key = "row-sleep", justify = "between", align = "center" }, {
				ui.col({
					ui.text(ui.span("Sleep When Pane Unfocused / Folded", "strong")),
					ui.text(ui.span("Curl up with Zzz animation when the pane loses focus or is folded.", "muted")),
				}),
				ui.button(if state.sleepDimmed then "On" else "Off", {
					key = "toggle-sleep",
					size = "sm",
					on = state.sleepDimmed,
					variant = if state.sleepDimmed then "primary" else "default",
					actions = { click = "toggle:sleepDimmed" },
				}),
			}),

			ui.rule(""),

			ui.node("row", { key = "row-pause", justify = "between", align = "center" }, {
				ui.col({
					ui.text(ui.span("Pause Animation on Background Panes", "strong")),
					ui.text(ui.span("Freeze sprite frames when a pane is hidden or covered by another overlay.", "muted")),
				}),
				ui.button(if state.pauseUnfocused then "On" else "Off", {
					key = "toggle-pause",
					size = "sm",
					on = state.pauseUnfocused,
					variant = if state.pauseUnfocused then "primary" else "default",
					actions = { click = "toggle:pauseUnfocused" },
				}),
			}),
		}, { key = "behavior-card", icon = "sliders" }),

		ui.card("Task-State Animations", {
			ui.table({
				{ id = "state", head = "State" },
				{ id = "desc", head = "Reaction", grow = 1 },
				{ id = "frames", head = "Timing", align = "end", mono = true },
				{ id = "mode", head = "Mode" },
			}, state_rows),
		}, { key = "states-card", icon = "activity", meta = "5 states" }),
	})
end

local function find_settings_canvas(cx: WindowCx): number?
	for _, info in cx.canvas:list() do
		if info.owner == tern.plugin.id and info.about == CANVAS_TAG then
			return info.pane
		end
	end
	return nil
end

local function refresh_open_canvases(cx: WindowCx)
	local view = build_settings_view()
	for _, info in cx.canvas:list() do
		if info.owner == tern.plugin.id and info.about == CANVAS_TAG then
			pcall(function()
				cx.canvas:set(info.pane, { title = CANVAS_TITLE, view = view })
			end)
		end
	end
end

local function open_settings(cx: WindowCx)
	local existing = find_settings_canvas(cx)
	if existing then
		cx.canvas:set(existing, { title = CANVAS_TITLE, view = build_settings_view() })
		cx.layout:focus(existing)
		return
	end
	local pane, err = cx.canvas:open({
		title = CANVAS_TITLE,
		about = CANVAS_TAG,
		view = build_settings_view(),
		how = "beside",
		focus = true,
	})
	if not pane then
		cx:toast("error", "Could not open Rex Dino Pet settings", tostring(err))
	end
end

local function handle_action(act: string, cx: WindowCx): boolean
	if act == "reset" then
		save_settings(DEFAULTS)
		apply_runtime_css()
		refresh_open_canvases(cx)
		cx:toast("info", "Rex Dino Pet reset to defaults")
		return true
	end

	local toggle_field = string.match(act, "^toggle:(.+)$")
	if toggle_field then
		local next_s: Settings = sanitize(state)
		if toggle_field == "petEnabled" then
			next_s.petEnabled = not state.petEnabled
		elseif toggle_field == "welcomeEnabled" then
			next_s.welcomeEnabled = not state.welcomeEnabled
		elseif toggle_field == "sleepDimmed" then
			next_s.sleepDimmed = not state.sleepDimmed
		elseif toggle_field == "pauseUnfocused" then
			next_s.pauseUnfocused = not state.pauseUnfocused
		else
			return false
		end
		save_settings(next_s)
		apply_runtime_css()
		refresh_open_canvases(cx)
		tern.chrome.refresh()
		return true
	end

	local scale_pick = string.match(act, "^scale:(%a+)$")
	if scale_pick == "sm" or scale_pick == "md" or scale_pick == "lg" then
		local next_s: Settings = sanitize(state)
		next_s.scale = scale_pick :: ScaleKey
		save_settings(next_s)
		apply_runtime_css()
		refresh_open_canvases(cx)
		tern.chrome.refresh()
		return true
	end

	local preview_pick = string.match(act, "^preview:(%a+)$")
	if
		preview_pick == "auto"
		or preview_pick == "idle"
		or preview_pick == "work"
		or preview_pick == "ask"
		or preview_pick == "error"
		or preview_pick == "sleep"
	then
		local next_s: Settings = sanitize(state)
		next_s.preview = preview_pick :: PreviewState
		save_settings(next_s)
		apply_runtime_css()
		refresh_open_canvases(cx)
		tern.chrome.refresh()
		return true
	end

	return false
end

apply_runtime_css()

tern.on("window_start", function(_cx)
	state = load_settings()
	apply_runtime_css()
end)

tern.on("canvas_action", function(ev: CanvasAction, cx: WindowCx): boolean?
	if ev.owner ~= tern.plugin.id then
		return false
	end
	return handle_action(ev.act, cx)
end)

tern.command({
	id = "settings",
	title = "Rex Dino Pet: Settings",
	icon = "sparkle",
	run = function(cx)
		open_settings(cx)
	end,
})

tern.command({
	id = "toggle-pet",
	title = "Rex Dino Pet: Toggle Composer Pet",
	icon = "eye",
	run = function(cx)
		local next_s: Settings = sanitize(state)
		next_s.petEnabled = not state.petEnabled
		save_settings(next_s)
		apply_runtime_css()
		refresh_open_canvases(cx)
		tern.chrome.refresh()
		cx:toast("info", if next_s.petEnabled then "Rex T-Rex Pet enabled" else "Rex T-Rex Pet hidden")
	end,
})

tern.command({
	id = "cycle-scale",
	title = "Rex Dino Pet: Cycle Size",
	icon = "sliders",
	run = function(cx)
		local next_scale: ScaleKey = if state.scale == "sm" then "md" elseif state.scale == "md" then "lg" else "sm"
		local next_s: Settings = sanitize(state)
		next_s.scale = next_scale
		save_settings(next_s)
		apply_runtime_css()
		refresh_open_canvases(cx)
		tern.chrome.refresh()
		cx:toast("info", "Rex T-Rex Pet size: " .. SCALE_LABELS[next_scale])
	end,
})

tern.chrome.widget("pet", {
	name = "Rex Dino Pet",
	description = "Click to open Rex Dino Pet settings & task-state preview",
	icon = "sparkle",
	styles = { "text" },
	render = function(_pane)
		local text = if not state.petEnabled
			then "Rex Off"
			elseif state.preview ~= "auto" then "Rex [" .. state.preview .. "]"
			else "Rex"
		return {
			text = text,
			icon = "sparkle",
			tone = if state.petEnabled then "accent" else "muted",
			title = "Rex Dino Pet (" .. SCALE_LABELS[state.scale] .. ") — click to open settings",
			command = "plugin.rex-logo.settings",
		}
	end,
})
