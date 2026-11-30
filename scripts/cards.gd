class_name Cards
extends RefCounted
## Shooter cards (characters). Each has a charge-based ability.
## ability ids: bomb | wild | slow | rewind


static func list() -> Array:
	return [
		{
			"id": "cannoneer",
			"name": "توپچی",
			"desc": "گلوله‌ی انفجاری",
			"ability": "bomb",
			"color": Color("B5543F"),
		},
		{
			"id": "storyteller",
			"name": "نقال",
			"desc": "توپ جوکر",
			"ability": "wild",
			"color": Color("C79B3B"),
		},
		{
			"id": "clockmaker",
			"name": "ساعت‌ساز",
			"desc": "کُند شدن مسیر",
			"ability": "slow",
			"color": Color("5E7F6C"),
		},
		{
			"id": "mountaineer",
			"name": "کوهنورد",
			"desc": "عقب‌راندن زنجیر",
			"ability": "rewind",
			"color": Color("5877A0"),
		},
	]
