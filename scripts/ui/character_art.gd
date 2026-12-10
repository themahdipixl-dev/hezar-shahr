class_name CharacterArt
extends RefCounted
## Full-body character art for the card popup's character slot (`CardProfile.character_slot`).
## Loads `assets/ui/cards/characters/<card id>.webp` (transparent, about 700x1024, one file per card, e.g. `rostam.webp`)
## and shows it whole (never cropped), centred in the slot. A missing file returns null, so the slot keeps its placeholder text.
## Display only: no animation yet, no input, no rules.
## New character: put `<card id>.webp` in the folder (turn on **Mipmaps > Generate** in the Import dock); nothing else to change.

const DIR := "res://assets/ui/cards/characters/"
const EXT := ".webp"
## Height (px) the slot grows to when it has art; the art keeps its aspect ratio inside it.
const SLOT_H := 220.0


## The art for `card_id` (e.g. "rostam") as a picture that fills its slot, or null if the card has no character file.
static func make(card_id: String) -> TextureRect:
	var path := DIR + card_id + EXT
	if card_id == "" or not ResourceLoader.exists(path):
		return null
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
