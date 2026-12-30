class_name Bomb_Spider extends MechEnemy

@onready var explosion_comp := $ExplodeArea
@onready var explosion_state := $FiniteStateMachine/Explode
@onready var prime_explosion_state := $FiniteStateMachine/PrimeExplosion
@onready var shockwave := $Shockwave
@onready var hitbox_area := $HitboxArea

@export var extreme_knockback_force_val = 150.0


var is_priming := false 

func _ready() -> void:
	super()
	
	explosion_comp.radius_changed.connect(shockwave.update_shockwave)
	explosion_comp.explosion_done.connect(explosion_state.exit_state)
	explosion_comp.explosion_done.connect(shockwave.end_shockwave)
	explosion_comp.death_from_friendly_explosion.connect(die)
	explosion_comp.friendly_explode.connect(explosion_comp.trigger_explosion)
	explosion_comp.friendly_explode.connect(shockwave.activate_shockwave)
	
	explosion_state.explode.connect(explosion_comp.trigger_explosion)
	explosion_state.explode.connect(shockwave.activate_shockwave)

	shockwave.set_max_radius(explosion_comp.explosion_final_radius)
	
	prime_explosion_state.enemy_sprite = anim_sprite_comp
	
	if debug:
		pass
		#shockwave.activate_shockwave()
		#explosion_comp.trigger_explosion()


func take_damage(damage : float, stun_value := 0.1)->void:
	super(damage,stun_value)
	#health_comp.take_damage(damage,stun_value)
	#if is_priming:
		#pass
	
func hit(knockback_source, this_knockback_force_val = knockback_force_val)->void:
	if not is_instance_valid(knockback_source):
		return
	var knockback_direction = (knockback_source.global_position - global_position).normalized()
	if is_priming:
		if debug:
			print("Extreme KnockBack")
			make_projectile()
		this_knockback_force_val = extreme_knockback_force_val
	apply_knockback(-1 * knockback_direction, this_knockback_force_val, knockback_duration)

func make_projectile()->void:
	hitbox_area.set_collision_mask_value(5,true)
	


func _on_hitbox_area_body_entered(body: Node2D) -> void:
	if debug:
		print(body, " : this body entered BOMB SPIDER Body Projectile")
	if body == self:
		return
	anim_sprite_comp.hide()
	explosion_comp.friendly_explosion()
	knockback_active = false
