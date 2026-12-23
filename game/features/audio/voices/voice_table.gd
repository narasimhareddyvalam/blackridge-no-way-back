extends RefCounted
## Written by tools/make_voices_elevenlabs.py; do not edit by hand. Each line Ethan and Maya speak,
## as "SPEAKER|words", to [its voice file, its length in seconds, heard through a phone].

const LINES := {
	"ADRIAN|And you brought him into it.":
		["res://features/audio/voices/adrian_and_you_brought_him_adc844.wav", 1.353, false],
	"ADRIAN|Bring him to berth 2. One more run. Lily comes home after.":
		["res://features/audio/voices/adrian_bring_him_to_berth_7a2b3f.wav", 3.823, false],
	"ADRIAN|Eleven years I built that company. You gave it away in a week.":
		["res://features/audio/voices/adrian_eleven_years_i_built_c21ae2.wav", 3.215, false],
	"ADRIAN|Maya.":
		["res://features/audio/voices/adrian_maya_beec9d.wav", 0.844, false],
	"ADRIAN|She's my daughter.":
		["res://features/audio/voices/adrian_she_s_my_daughter_92f3fd.wav", 0.929, false],
	"ADRIAN|This time it's him or her. Choose.":
		["res://features/audio/voices/adrian_this_time_it_s_03e250.wav", 1.769, false],
	"ADRIAN|You'd pick your brother over your own daughter?":
		["res://features/audio/voices/adrian_you_d_pick_your_760e14.wav", 1.976, false],
	"DOCK HAND|He takes the night bus down from up there. If you ever see him...":
		["res://features/audio/voices/dock_hand_he_takes_the_night_3f50ec.wav", 3.065, false],
	"DOCK HAND|My son hasn't come home since Thursday. Won't answer his phone.":
		["res://features/audio/voices/dock_hand_my_son_hasn_t_08e2e2.wav", 3.407, false],
	"DOCK HAND|Police say give it a few days. A few days for what?":
		["res://features/audio/voices/dock_hand_police_say_give_it_b55bf7.wav", 2.838, false],
	"DOCK HAND|Seal log. Sign by the number.":
		["res://features/audio/voices/dock_hand_seal_log_sign_by_ae9971.wav", 2.054, false],
	"DOCK HAND|Sorry. Long night. My head's not here.":
		["res://features/audio/voices/dock_hand_sorry_long_night_my_107aa5.wav", 2.468, false],
	"DOCK HAND|You drive the hill road?":
		["res://features/audio/voices/dock_hand_you_drive_the_hill_b1479a.wav", 1.115, false],
	"ETHAN|...Maya.":
		["res://features/audio/voices/ethan_maya_2ca277.wav", 0.837, false],
	"ETHAN|Come by Sunday. I'll cook.":
		["res://features/audio/voices/ethan_come_by_sunday_i_83f9c5.wav", 1.277, false],
	"ETHAN|Don't call me.":
		["res://features/audio/voices/ethan_don_t_call_me_a766e5.wav", 0.665, false],
	"ETHAN|Don't!":
		["res://features/audio/voices/ethan_don_t_52c359.wav", 0.443, false],
	"ETHAN|Get back to the car. Don't let her look.":
		["res://features/audio/voices/ethan_get_back_to_the_72de9f.wav", 1.743, false],
	"ETHAN|Getting gas.":
		["res://features/audio/voices/ethan_getting_gas_h412243.wav", 0.649, false],
	"ETHAN|I forgive you. But I can't just trust you like I did.":
		["res://features/audio/voices/ethan_i_forgive_you_but_e71d9d.wav", 3.111, false],
	"ETHAN|I heard you say no, too.":
		["res://features/audio/voices/ethan_i_heard_you_say_1b5171.wav", 1.099, false],
	"ETHAN|I heard.":
		["res://features/audio/voices/ethan_i_heard_3e784e.wav", 0.479, false],
	"ETHAN|I raised you, Maya.":
		["res://features/audio/voices/ethan_i_raised_you_maya_8c4aad.wav", 0.836, false],
	"ETHAN|I really am. I used to drive your mom to school in a truck like this.":
		["res://features/audio/voices/ethan_i_really_am_i_a35fd5.wav", 3.436, false],
	"ETHAN|I'm your Uncle Ethan. Your mom sent me.":
		["res://features/audio/voices/ethan_i_m_your_uncle_e08b30.wav", 1.704, false],
	"ETHAN|Is she with them?":
		["res://features/audio/voices/ethan_is_she_with_them_8ef99a.wav", 1.279, false],
	"ETHAN|It was me.":
		["res://features/audio/voices/ethan_it_was_me_a9d855.wav", 0.578, false],
	"ETHAN|It was never yours to carry.":
		["res://features/audio/voices/ethan_it_was_never_yours_eec05b.wav", 1.199, false],
	"ETHAN|It's over, Adrian. Let them go home.":
		["res://features/audio/voices/ethan_it_s_over_adrian_f6b045.wav", 1.949, false],
	"ETHAN|Keep your hands where I can see them.":
		["res://features/audio/voices/ethan_keep_your_hands_where_68aad0.wav", 1.459, false],
	"ETHAN|Last run of the night. Almost done.":
		["res://features/audio/voices/ethan_last_run_of_the_ac434b.wav", 1.733, false],
	"ETHAN|Lock it anyway, little sister.":
		["res://features/audio/voices/ethan_lock_it_anyway_little_47ff21.wav", 1.212, false],
	"ETHAN|Lock your door tonight.":
		["res://features/audio/voices/ethan_lock_your_door_tonight_5c984e.wav", 0.916, false],
	"ETHAN|Maya. What do you know?":
		["res://features/audio/voices/ethan_maya_what_do_you_725b97.wav", 0.913, false],
	"ETHAN|New dispatcher. Better money.":
		["res://features/audio/voices/ethan_dispatcher_better_money_b33279.wav", 1.689, false],
	"ETHAN|No.":
		["res://features/audio/voices/ethan_no_b8b9f1.wav", 0.301, false],
	"ETHAN|She was never in them.":
		["res://features/audio/voices/ethan_she_was_never_in_037c2e.wav", 0.916, false],
	"ETHAN|She's five? You've had a daughter for five years?":
		["res://features/audio/voices/ethan_she_s_five_you_8dadd9.wav", 2.144, false],
	"ETHAN|So you chose. Her over me.":
		["res://features/audio/voices/ethan_so_you_chose_her_cd2f89.wav", 2.043, false],
	"ETHAN|Sunday still on?":
		["res://features/audio/voices/ethan_sunday_still_on_ece531.wav", 0.929, false],
	"ETHAN|That's not an answer.":
		["res://features/audio/voices/ethan_that_s_not_an_h589008.wav", 0.789, false],
	"ETHAN|The back lots. There's a freight due on the port line. If I beat it over, it "
		+ "holds them at the crossing.":
		["res://features/audio/voices/ethan_the_back_lots_there_06c24b.wav", 6.147, false],
	"ETHAN|The van on the hill road. Thursday night.":
		["res://features/audio/voices/ethan_the_van_on_the_3fe37b.wav", 1.609, false],
	"ETHAN|Then we bring her home.":
		["res://features/audio/voices/ethan_then_we_bring_her_4217a4.wav", 1.567, false],
	"ETHAN|Then why 'He trusts me'? That was your number.":
		["res://features/audio/voices/ethan_then_why_he_trusts_bfbc7c.wav", 3.121, false],
	"ETHAN|They tried to kill me tonight.":
		["res://features/audio/voices/ethan_they_tried_to_kill_f78923.wav", 1.270, false],
	"ETHAN|They'll be ahead of me.":
		["res://features/audio/voices/ethan_they_ll_be_ahead_7091e4.wav", 1.356, false],
	"ETHAN|This time, it's not about looking after you. It's about being a family.":
		["res://features/audio/voices/ethan_this_time_it_s_0c349c.wav", 4.204, false],
	"ETHAN|Vale. Vale Freight.":
		["res://features/audio/voices/ethan_vale_vale_freight_d76b57.wav", 1.967, false],
	"ETHAN|When they get here, I'm telling them everything. The hill road too.":
		["res://features/audio/voices/ethan_when_they_get_here_d17153.wav", 3.337, false],
	"ETHAN|When this is over. I promise.":
		["res://features/audio/voices/ethan_when_this_is_over_aca97b.wav", 1.480, false],
	"ETHAN|Whose phone was that, Maya? Your number's in it.":
		["res://features/audio/voices/ethan_whose_phone_was_that_0ed19d.wav", 2.179, false],
	"ETHAN|You eating okay?":
		["res://features/audio/voices/ethan_you_eating_okay_6894ae.wav", 0.654, false],
	"ETHAN|You sound tired.":
		["res://features/audio/voices/ethan_you_sound_tired_4a1af6.wav", 0.744, false],
	"FATHER|...Is that you?":
		["res://features/audio/voices/father_is_that_you_aa7c97.wav", 0.795, true],
	"FATHER|Hello?":
		["res://features/audio/voices/father_hello_ec6b08.wav", 0.482, true],
	"FATHER|Hello? Please. Say something.":
		["res://features/audio/voices/father_hello_please_say_something_4e21da.wav", 2.353, true],
	"LILY|Are you really my uncle?":
		["res://features/audio/voices/lily_are_you_really_my_79148c.wav", 1.969, false],
	"LILY|Can we go for a drive? A real one?":
		["res://features/audio/voices/lily_can_we_go_for_80d564.wav", 2.386, false],
	"LILY|Mommy, can we go home now?":
		["res://features/audio/voices/lily_mommy_can_we_go_32fad8.wav", 1.258, false],
	"LILY|Uncle Ethan! You promised we'd go for a drive!":
		["res://features/audio/voices/lily_uncle_ethan_you_promised_de8adb.wav", 2.220, false],
	"MAN|BR zero four eight.":
		["res://features/audio/voices/man_br_zero_four_eight_43f547.wav", 1.617, false],
	"MAYA|Bring her home. And come home yourself.":
		["res://features/audio/voices/maya_bring_her_home_and_635d38.wav", 2.391, false],
	"MAYA|Drive safe, okay?":
		["res://features/audio/voices/maya_drive_safe_okay_d95b30.wav", 1.028, true],
	"MAYA|Ethan.":
		["res://features/audio/voices/maya_ethan_1840ad.wav", 0.511, false],
	"MAYA|Ethan...":
		["res://features/audio/voices/maya_ethan_33e2e1.wav", 0.648, false],
	"MAYA|Ethan? Where are you?":
		["res://features/audio/voices/maya_ethan_where_are_you_1c19d6.wav", 1.158, true],
	"MAYA|Good. That's good, Ethan. Keep at it.":
		["res://features/audio/voices/maya_good_that_s_good_d573cf.wav", 2.177, true],
	"MAYA|He has her. If I don't do what he says...":
		["res://features/audio/voices/maya_he_has_her_if_7cddcd.wav", 2.824, false],
	"MAYA|He knows I turned. He's taking Lily tonight. A private plane, from the airfield.":
		["res://features/audio/voices/maya_he_knows_i_turned_75ffc8.wav", 4.796, false],
	"MAYA|He stood over me while I typed it. If I didn't, Lily would pay. So I sent you in. "
		+ "And I cut the lights.":
		["res://features/audio/voices/maya_he_stood_over_me_5ee2f7.wav", 5.568, false],
	"MAYA|Hey. Still working?":
		["res://features/audio/voices/maya_hey_still_working_7e1fa5.wav", 1.344, true],
	"MAYA|Hey. You're out again?":
		["res://features/audio/voices/maya_hey_you_re_out_ba3114.wav", 1.440, true],
	"MAYA|I know.":
		["res://features/audio/voices/maya_i_know_dff1f8.wav", 0.808, false],
	"MAYA|I know. I'm married, Ethan. To Adrian Vale.":
		["res://features/audio/voices/maya_i_know_i_m_h713659.wav", 3.390, false],
	"MAYA|I never knew how to carry that. So I hid from it.":
		["res://features/audio/voices/maya_i_never_knew_how_f25408.wav", 2.917, false],
	"MAYA|I thought about saying yes. I need you to know that.":
		["res://features/audio/voices/maya_i_thought_about_saying_d22d0e.wav", 3.158, false],
	"MAYA|I won't buy her life with his. And I won't leave her with you.":
		["res://features/audio/voices/maya_i_won_t_buy_a6f236.wav", 3.520, false],
	"MAYA|I'm fine. Just take the work. Don't think about it too much.":
		["res://features/audio/voices/maya_i_m_fine_just_60d3ed.wav", 3.065, true],
	"MAYA|I'm fine. Work's just busy.":
		["res://features/audio/voices/maya_i_m_fine_work_b7068c.wav", 2.040, true],
	"MAYA|I'm not asking you to forgive me.":
		["res://features/audio/voices/maya_i_m_not_asking_cab41f.wav", 1.997, false],
	"MAYA|I'm twenty-five.":
		["res://features/audio/voices/maya_i_m_twenty_five_4f1075.wav", 1.135, true],
	"MAYA|It's tonight. Two cars from the compound, up the coastal road to the airfield.":
		["res://features/audio/voices/maya_it_s_tonight_two_bd700f.wav", 4.737, true],
	"MAYA|Just do it. Please.":
		["res://features/audio/voices/maya_just_do_it_please_c82039.wav", 1.108, true],
	"MAYA|Lily. Look at me. Only at me.":
		["res://features/audio/voices/maya_lily_look_at_me_a3d49c.wav", 2.276, false],
	"MAYA|Maybe. I'll let you know.":
		["res://features/audio/voices/maya_maybe_i_ll_let_c51134.wav", 1.533, true],
	"MAYA|No.":
		["res://features/audio/voices/maya_no_b8b9f1.wav", 0.372, false],
	"MAYA|Not if you know a quicker way.":
		["res://features/audio/voices/maya_not_if_you_know_f509b9.wav", 1.364, true],
	"MAYA|She has to be. He won't let her out of his sight.":
		["res://features/audio/voices/maya_she_has_to_be_41afbd.wav", 2.786, true],
	"MAYA|Soon, baby. Soon.":
		["res://features/audio/voices/maya_soon_baby_soon_4a3020.wav", 1.622, false],
	"MAYA|That's not what this is. Please. Listen to it. Then decide.":
		["res://features/audio/voices/maya_that_s_not_what_1bec8d.wav", 3.855, false],
	"MAYA|The airfield's service gate, off the freight track. Two, four, one, seven.":
		["res://features/audio/voices/maya_the_airfield_s_service_h435390.wav", 4.365, true],
	"MAYA|The jobs. The routes. They came through me.":
		["res://features/audio/voices/maya_the_jobs_the_routes_0c61c9.wav", 2.793, false],
	"MAYA|Then I'll be right there with you.":
		["res://features/audio/voices/maya_then_i_ll_be_80d809.wav", 1.553, false],
	"MAYA|We have a daughter. Lily. She's five.":
		["res://features/audio/voices/maya_we_have_a_daughter_b2ef4f.wav", 3.019, false],
	"MAYA|We'll see. Drive safe.":
		["res://features/audio/voices/maya_we_ll_see_drive_5c6d6a.wav", 1.477, true],
	"MAYA|Whatever they want, do it. Please.":
		["res://features/audio/voices/maya_whatever_they_want_do_aa0d8c.wav", 2.415, true],
	"MAYA|When you have her, bring her there. I'll be waiting.":
		["res://features/audio/voices/maya_when_you_have_her_689a45.wav", 2.166, true],
	"MAYA|You always say that.":
		["res://features/audio/voices/maya_you_always_say_that_22dde3.wav", 0.873, true],
	"MAYA|You don't have to look after me anymore, Ethan.":
		["res://features/audio/voices/maya_you_don_t_have_788eff.wav", 2.621, false],
	"MAYA|You gave up so much for me, Ethan. All those years.":
		["res://features/audio/voices/maya_you_gave_up_so_b2d94e.wav", 3.111, false],
	"MAYA|You said she'd come home last time.":
		["res://features/audio/voices/maya_you_said_she_d_882b7a.wav", 1.718, false],
	"RADIO|...and police in Blackridge are asking for your help tonight.":
		["res://features/audio/voices/radio_and_police_in_blackridge_48d33b.wav", 2.676, false],
	"RADIO|A local man hasn't been seen since Thursday night, near the bus shelter on the "
		+ "Hill Road.":
		["res://features/audio/voices/radio_a_local_man_hasn_6c1237.wav", 4.009, false],
	"RADIO|His family say it isn't like him. Anyone who drove the Hill Road that night is "
		+ "asked to call.":
		["res://features/audio/voices/radio_his_family_say_it_41e7f3.wav", 4.361, false],
}
