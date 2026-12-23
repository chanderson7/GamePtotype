## What the game sells: two peoples to begin a campaign as, each alone or both together.
## The Vardish are free and the whole game; buying a people changes where and as whom you
## begin, never what you can do once you ride out. Pure data, like cultures.gd.
##
## The ids are the App Store's product IDs, made once in App Store Connect and never
## changed (store/app-store-listing.md, "In-app purchases"). The prices are the US price
## of each one's tier there: the dev store shows them, and the real store shows its own,
## in the player's currency.
extends RefCounted

const KHARZANI := "vaskaria.people.kharzani"
const RYUMON := "vaskaria.people.ryumon"
const BOTH := "vaskaria.people.both"
const ORDER := [KHARZANI, RYUMON, BOTH]

const DATA := {
	KHARZANI: {"name": "The Kharzani", "price": "$3.99", "peoples": ["kharzani"]},
	RYUMON: {"name": "The Ryumon", "price": "$3.99", "peoples": ["ryumon"]},
	BOTH: {"name": "Both peoples", "price": "$5.99", "peoples": ["kharzani", "ryumon"]},
}

## What each paid people is, for its sheet: a line about it; how its own troops fight (the
## tier 2 units of units.gd, each with a line that says what it does); where you begin
## and whose captains you lead; and its theme (assets/audio/music/<id>.ogg, by its name in
## tools/realms.py), which plays while the sheet is open. Only what the game does today:
## no promise of anything still to be made. The squad you begin with is Units.SIGNATURE's,
## first in its list.
const PITCH := {
	"kharzani": {
		"line": "Ride out of the desert as the Sultan's own.",
		"troops": [
			["kharzani_faris_lancers", "A lance charge that breaks a line."],
			["kharzani_horse_archers", "Shoot from the saddle, and ride clear before foot can reach them."],
			["kharzani_javelin_askari", "Hurl three javelins each, then close with scimitars."],
			["kharzani_desert_archers", "Step back and keep shooting as the enemy comes on."],
		],
		"city": "Begin at Khalun, the Sultan's city on the southern shore",
		"captains": "Captains of the desert towns, under the Sultan's banner",
		"music": ["kharzani", "The Red Waste"],
	},
	"ryumon": {
		"line": "Cross the strait as the Shogun's own.",
		"troops": [
			["ryumon_naginata", "Curved polearms that sweep through foot and horse."],
			["ryumon_yumi_samurai", "Archers in armour who draw swords when they're caught."],
			["ryumon_ronin", "Fight on in a fury if their captain falls."],
			["ryumon_mounted_archers", "Loose arrows on the approach, then charge home."],
		],
		"city": "Begin at Kurogane, the Shogun's city beyond the eastern strait",
		"captains": "Captains of the islands, under the Shogun's banner",
		"music": ["ryumon", "Mist on the Strait"],
	},
}

## One battle to try each paid people in, free, from its sheet: their troops against a
## Vardish army, on their own ground, to their own music. Fought like a sandbox battle
## (nothing of a campaign is touched), and afterwards the sheet is back. `mine` and
## `enemy` are unit ids; tier 2 units come trained (level 2); `seed` picks the field (the
## fight itself is new each time) and `temper` the Vardish commander. `line` follows
## TRIAL_WORDS under the button.
##
## Sized for a first battle: a player who presses Advance all and nothing else wins about
## four in five (13 and 12 of 16 fights), one who gives no orders at all mostly loses, and
## one who takes the charge braced and then goes in wins every time; a minute or so on
## screen. The tests/plans.gd players, over sixteen fights on each field.
const TRIAL := {
	"kharzani": {
		"line": "Faris lancers and horse archers against a Vardish column",
		"mine": ["kharzani_horse_archers", "kharzani_javelin_askari", "kharzani_javelin_askari", "kharzani_desert_archers",
			"kharzani_spear_guard", "kharzani_faris_lancers"],
		"enemy": ["vardish_infantry", "vardish_infantry", "vardish_spearmen", "vardish_spearmen", "vardish_archers",
			"vardish_crossbowmen"],
		"temper": "Patient", "seed": 7,
	},
	"ryumon": {
		"line": "take a charge of Vardish knights on your naginata",
		"mine": ["ryumon_naginata", "ryumon_naginata", "ryumon_yumi_samurai", "ryumon_yumi_samurai", "ryumon_ronin",
			"ryumon_mounted_archers"],
		"enemy": ["vardish_knights", "vardish_knights", "vardish_infantry", "vardish_archers", "vardish_crossbowmen"],
		"temper": "Reckless", "seed": 9,
	},
}

## What the trial asks, before its line: "Free · a minute or two · take a charge…".
const TRIAL_WORDS := "Free · a minute or two · %s"

## The line every sheet ends on: buying a people takes nothing away from the free game.
const ALREADY_YOURS := "Everything else is already yours: the whole map, every lord and the crown, whichever people you lead."


static func has(product: String) -> bool:
	return DATA.has(product)


## The product that opens `culture` on its own, or "" for a free people.
static func for_people(culture: String) -> String:
	for p in [KHARZANI, RYUMON]:
		if (DATA[p]["peoples"] as Array).has(culture):
			return p
	return ""


## Whether `culture` is one of the paid peoples.
static func is_paid(culture: String) -> bool:
	return for_people(culture) != ""


## The peoples a product opens.
static func peoples(product: String) -> Array:
	return (DATA[product]["peoples"] as Array).duplicate() if DATA.has(product) else []


static func title(product: String) -> String:
	return String(DATA[product]["name"]) if DATA.has(product) else product


## The dev store's price for a product: its US tier.
static func list_price(product: String) -> String:
	return String(DATA[product]["price"]) if DATA.has(product) else ""
