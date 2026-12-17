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

## What each paid people is, for its sheet: a line about it, then what buying it gives.
## Only what the game does today: no promise of anything still to be made.
const PITCH := {
	"kharzani": {
		"line": "Ride out of the desert as the Sultan's own.",
		"gets": [
			"Begin at Khalun, the Sultan's city on the southern shore",
			"A Kharzani company from day one: Askari, spearmen, bowmen and Faris riders",
			"Captains of the desert towns, and the Sultanate's banner over them",
			"Your own music by the campfire",
		],
	},
	"ryumon": {
		"line": "Cross the strait as the Shogun's own.",
		"gets": [
			"Begin at Kurogane, the Shogun's city beyond the eastern strait",
			"A Ryumon company from day one: samurai, ashigaru, yumi archers and riders",
			"Captains of the islands, and the Shogunate's banner over them",
			"Your own music by the campfire",
		],
	},
}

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
