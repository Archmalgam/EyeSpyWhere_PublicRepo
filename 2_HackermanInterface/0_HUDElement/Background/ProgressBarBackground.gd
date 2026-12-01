extends TextureProgressBar

var PlayerToLinkFromParent
var PlayerBodyToLinkFromParent

var CurrentState = "Idle"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_owner().AnimationsSet.play("BackgroundProgressBarAnimationIdle")
	value = max_value
	
	if get_owner().PlayerToLink != null:
		PlayerToLinkFromParent = get_owner().PlayerToLink
		
		PlayerBodyToLinkFromParent = PlayerToLinkFromParent.PlayerBody
		
		PlayerBodyToLinkFromParent.RestartComboTime.connect(UpdateProgressBar)
		PlayerBodyToLinkFromParent.EnteredCooldown.connect(
			ShowCooldown
			)
	else:
		print("Player Body Not Initialized! Failed to connect HUD.")
	
	pass # Replace with function body.

# I WOULD put states for this, but... that might be a tad overkill.
# I'm just linking this to the player's ray states.

func UpdateProgressBar(NewTime):
	
	max_value = NewTime
	value = NewTime
	
	CurrentState = "Combo"
	fill_mode = FILL_CLOCKWISE

func ShowCooldown(CooldownTime):
	max_value = CooldownTime
	value = 0
	
	CurrentState = "Reload"
	fill_mode = FILL_BOTTOM_TO_TOP
	pass
	
func _process(delta: float) -> void:
	if CurrentState == "Combo":
		value -= delta
	elif CurrentState == "Reload":
		value += delta
