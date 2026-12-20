extends "res://game/GameWorld.gd"

var chat # used for logging stuff from AP

var archipelago = load("res://mods-unpacked/Arrcival-Archipelago/content/archipelago/ArchipelagoData.gd").new()

const CONSTARRC = preload("res://mods-unpacked/Arrcival-Archipelago/Consts.gd")

func init():
	super.init()
	if not archipelago.upgrade_received.is_connected(_on_archipelago_upgrade_received):
		archipelago.upgrade_received.connect(_on_archipelago_upgrade_received)
	# Bypass progression locks for the randomizer, but preserve DLC restrictions.
	unlockEverything()
	if not Platform.purchased_keeper_dlc():
		update_keeper_dlc(false)
		# Refresh the unlock state used by the loadout and saved-selection fallback.
		unlocks.update()

	upgradeBought.connect(_on_upgrade_bought)

func _on_archipelago_upgrade_received(item_name: String) -> void:
	addUpgrade(item_name, "team1")

# Deathlink, dome explosion / also GA loss
# TODO: deathlink issue on ressurection: HP technically drops to 0
func handleGameLost(backendData:Dictionary = {}):
	super.handleGameLost(backendData)
	GameWorld.archipelago.send_possible_dl(won, false)

func levelInitialized():
	super.levelInitialized()
	archipelago.prepare_level()

func _on_upgrade_bought(id: String, teamId: String, playerId: String):
	if id.begins_with("team1.archipelago"):
		archipelago.submitUpgrade(id)

func buyUpgrade(id: String, teamId: String, playerId: String):
	# preventing any crash from empty upgrades
	if id == "":
		return

	super.buyUpgrade(id, teamId, playerId)

func requestUpgrade(id: String, teamId: String) -> bool:
	if archipelago.is_relic_hunt() and not CONSTARRC.is_upgrade_purchasable(id.to_lower()):
		return false

	return super.requestUpgrade(id, teamId)

func prepareLevelStart(levelStartData:LevelStartData):
	if levelStartData.loadout.modeId == CONST.MODE_ASSIGNMENTS:
		var assignment_name = levelStartData.loadout.modeConfig.get(CONST.MODE_CONFIG_ASSIGNMENT, "projectilehell")
		Level.levelSeed = archipelago.get_seed(assignment_name)
	elif levelStartData.loadout.modeId == CONST.MODE_RELICHUNT:
		Level.levelSeed = archipelago.get_seed()
	super.prepareLevelStart(levelStartData)
