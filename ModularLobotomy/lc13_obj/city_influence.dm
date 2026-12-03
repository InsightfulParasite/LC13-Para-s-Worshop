/obj/machinery/influence_console
	name = "influence console"
	desc = "A console used by major factions in order to keep track and benefit from subjugated minor factions."
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "nanite_program_hub"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	density = TRUE
	var/leader_faction
	//Tributaries is a term used for someone who pays tribute. These factions are allied and contribute to payout.
	var/list/tribtaries = list()

//Stolen from nanite_program_hub.dm
/obj/machinery/influence_console/update_overlays()
	. = ..()
	SSvis_overlays.remove_vis_overlay(src, managed_vis_overlays)
	SSvis_overlays.add_vis_overlay(src, icon, "nanite_program_hub_on", layer, plane)
	SSvis_overlays.add_vis_overlay(src, icon, "nanite_program_hub_on", EMISSIVE_LAYER, EMISSIVE_PLANE)

/obj/machinery/influence_console/ui_interact(mob/user)
	. = ..()
	if(isliving(user))
		playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)
	var/dat = UIProc(user)
	var/datum/browser/popup = new(user, "Influence", "FactionInfluence", 500, 600)
	popup.set_content(dat)
	popup.open()
	return

//This is where the magic happens with the adventure datum. Choices in the datum are returned and processed here.
/obj/machinery/influence_console/Topic(href, href_list)
	. = ..()
	if(.)
		return .
	if(!ishuman(usr))
		return
	usr.set_machine(src)
	add_fingerprint(usr)

	if(href_list["profile"])
		updateUsrDialog()
		return TRUE

/obj/machinery/influence_console/proc/UIProc(mob/living/user)
	if(!user)
		return "ERROR_404:USER"
	. = "|Welcome [user.job]| <br>"
	. = ""
