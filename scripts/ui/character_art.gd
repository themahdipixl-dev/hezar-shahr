class_name CharacterArt
extends RefCounted
## Full-body character art for the card popup's character slot (`CardProfile.character_slot`).
## Loads `assets/ui/cards/characters/<card id>_full.webp` (transparent, about 700x1024, one file per card, e.g. `rostam_full.webp`)
## and shows it whole (never cropped), no frame, centred in the slot and top-aligned. The art is `HEIGHT` tall whatever the slot's
## height is, so it hangs down past the slot behind whatever is drawn after the slot (the tab row hides its lower part).
## The `_full` ending keeps it apart from the card picture `assets/ui/cards/<card id>.webp`.
## A missing file returns null, so the slot keeps its placeholder text.
## Display only: no animation yet, no input, no rules.
## New character: put `<card id>_full.webp` in the folder (turn on **Mipmaps > Generate** in the Import dock); nothing else to change.

const DIR := "res://assets/ui/cards/characters/"
const SUFFIX := "_full"
const EXT := ".webp"
## Height (px) of the art. Bigger = a bigger character and more of its legs behind the tabs (its width is limited by the slot).
const HEIGHT := 330.0


## The art for `card_id` (e.g. "rostam") inside a plain holder that fills the slot, or null if the card has no character file.
static func make(card_id: String) -> Control:
	var path := DIR + card_id + SUFFIX + EXT
	if card_id == "" or not ResourceLoader.exists(path):
		return null
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.anchor_right = 1.0
	t.offset_bottom = HEIGHT
	holder.add_child(t)
	return holder
