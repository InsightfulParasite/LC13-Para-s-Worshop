/mob/living/simple_animal/hostile/megafauna/xcorp_heart
	name = "Heart of Greed"
	desc = "The nexus of unchecked desire."
	icon = 'ModularLobotomy/_Lobotomyicons/rce96x96.dmi'
	icon_state = "heart"
	//stop_automated_movement = 1
	stop_automated_movement_when_pulled = 1
	wander = FALSE
	health = 5000
	maxHealth = 5000
	vision_range = 13
	pixel_x = -32
	base_pixel_x = -32
	pixel_y = -16
	base_pixel_y = -16
	del_on_death = TRUE
	ranged_cooldown_time = 5
	gps_name = "Thumping Signal"
	movement_type = GROUND
	faction = list("enemy", "hostile")
	melee_damage_type = PALE_DAMAGE
	melee_damage_lower = 5
	melee_damage_upper = 20

	var/attack_cycle = 0

	//A list for tracking the enemies
	var/list/signal_tracker = list()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/Initialize()
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/LateInitialize()
	. = ..()
	SSgamedirector.RegisterHeart(src)

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/Destroy()
	for(var/mob/living/memory in signal_tracker)
		UnregisterSignal(memory,COMSIG_PARENT_QDELETING)
	signal_tracker.Cut()
	return ..()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/can_be_pulled(user, grab_state, force)
	return FALSE

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/AttackingTarget(atom/attacked_target)
	if(!can_act && !client)
		return
	if(!target)
		GiveTarget(attacked_target)
	if(!isliving(attacked_target) && !ismecha(attacked_target))
		say("BASH")
		return ..()
	return OpenFire()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/OpenFire()
	if(!can_act)
		return FALSE
	if(ranged_cooldown > world.time)
		return
	ranged_cooldown = world.time + ranged_cooldown_time
	AbilityRoulette(target)
	return

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/AbilityRoulette(trg = target)
	if(!trg)
		return
	can_act = FALSE
	if(do_after(src, 2, target = src))
		switch(attack_cycle)
			//Attempt to spawn some pins
			if(-INFINITY to 3)
				RangedBasic(trg)
			if(4)
				SummonAndSleep()

	can_act = TRUE
	attack_cycle++

/*-----\
|VISUAL|
\-----*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/BeatingAnimation()
	var/obj/effect/temp_visual/decoy/D = new(get_turf(src), src)
	animate(D, alpha = 0, transform = matrix()*2, time = 5)

/*--------\
|ABILITIES|
\--------*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/RangedBasic(mob/living/trg)
	BeatingAnimation()
	var/first_angle = WRAP(first.Angle - 20, 0 ,360)
	var/angle_change = 0
	for(var/iteration = 1 to 3)
		var/obj/projectile/flowerpin/new_pin = DeferProjectile(/obj/projectile/xcorp_bone2, trg, get_turf(src), 8 + iteration)
		new_pin.set_angle(WRAP(first_angle + angle_change, 0 ,360))
		//-20, -10, 10, 20
		if(iteration != 2)
			angle_change += 10
			continue
		angle_change += 20

	do_after(src, 8, target = src)

/*
* Summon enemies and become immortal until they are slain
*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/SummonAndSleep()
	var/list/places = list()
	places += SurroundTarget(src, 2)
	var/amt = length(places)
	if(amt < 5)
		return FALSE
	can_act = FALSE
	RegisterSignal(src, COMSIG_MOB_APPLY_DAMGE, PROC_REF(DenyDamage))
	for(var/I = 1 to 5)
		var/spawn_location = pick_n_take(places)
		var/mob/living/monster = SpawnMinion(spawn_location)
		Beam(monster, icon_state = "blood", time = INFINITY, maxdistance = 10, beam_type = /obj/effect/ebeam/blood_connection)

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/Awaken()
	BeatingAnimation()
	UnregisterSignal(src, COMSIG_MOB_APPLY_DAMGE)
	can_act = TRUE

	//Spawning and summoning
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/SpawnMinion(turf/spawn_turf)
	var/mob/living/simple_animal/hostile/greed/spawningmonster = new(spawn_turf)
	RegisterSignal(spawningmonster, COMSIG_PARENT_QDELETING, PROC_REF(MinionSlain))
	signal_tracker += spawningmonster
	return spawningmonster

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/MinionSlain(mob/living/L)
	SIGNAL_HANDLER
	signal_tracker -= L
	UnregisterSignal(L,COMSIG_PARENT_QDELETING)
	if(!length(signal_tracker))
		Awaken()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/DenyDamage()
	SIGNAL_HANDLER
	return COMPONENT_MOB_DENY_DAMAGE
