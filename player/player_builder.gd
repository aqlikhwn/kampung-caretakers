class_name PlayerBuilder
extends RefCounted


static func get_outfit_style(player_id: int, outfit_id: String) -> Dictionary:
	var p1 := player_id == 1
	match outfit_id:
		"river_safety":
			return {
				"tunic": Color("#ea580c") if p1 else Color("#0284c7"),
				"trim": Color("#fde047") if p1 else Color("#a3e635"),
				"slacks": Color("#1e293b"),
				"boot": Color("#0f172a"),
				"sole": Color("#cbd5e1"),
				"hat_style": "cap" if p1 else "tudung",
				"hat_col": Color("#f97316") if p1 else Color("#1e3a8a"),
				"hat_trim": Color("#fef08a") if p1 else Color("#a3e635"),
				"apron": false,
				"safety_vest": true,
				"rain_boots": false,
			}
		"farmer_paddy":
			return {
				"tunic": Color("#4d7c0f") if p1 else Color("#65a30d"),
				"trim": Color("#fef08a"),
				"slacks": Color("#451a03"),
				"boot": Color("#451a03"),
				"sole": Color("#a8a29e"),
				"hat_style": "terendak",
				"hat_col": Color("#d97706"),
				"hat_trim": Color("#fde68a"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": true,
			}
		"friday_masjid":
			return {
				"tunic": Color("#f8fafc") if p1 else Color("#ecfdf5"),
				"trim": Color("#10b981"),
				"slacks": Color("#f1f5f9") if p1 else Color("#065f46"),
				"boot": Color("#78350f"),
				"sole": Color("#fef3c7"),
				"hat_style": "kopiah" if p1 else "tudung",
				"hat_col": Color("#ffffff") if p1 else Color("#059669"),
				"hat_trim": Color("#fde047"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": false,
			}
		"market_apron":
			return {
				"tunic": Color("#0d9488") if p1 else Color("#2563eb"),
				"trim": Color("#fef2f2"),
				"slacks": Color("#334155"),
				"boot": Color("#1e293b"),
				"sole": Color.WHITE,
				"hat_style": "cap" if p1 else "tudung",
				"hat_col": Color("#dc2626") if p1 else Color("#f59e0b"),
				"hat_trim": Color("#fef2f2"),
				"apron": true,
				"apron_col": Color("#dc2626") if p1 else Color("#d97706"),
				"safety_vest": false,
				"rain_boots": false,
			}
		"orchard_explorer":
			return {
				"tunic": Color("#15803d") if p1 else Color("#b45309"),
				"trim": Color("#fef3c7"),
				"slacks": Color("#3f3f46"),
				"boot": Color("#78350f"),
				"sole": Color("#d6d3d1"),
				"hat_style": "sunhat" if p1 else "tudung",
				"hat_col": Color("#92400e") if p1 else Color("#15803d"),
				"hat_trim": Color("#fde047"),
				"apron": not p1,
				"apron_col": Color("#fef3c7"),
				"safety_vest": p1,
				"rain_boots": false,
			}
		"coastal_breeze":
			return {
				"tunic": Color("#06b6d4") if p1 else Color("#f43f5e"),
				"trim": Color("#fef08a"),
				"slacks": Color("#e2e8f0") if p1 else Color("#1e3a8a"),
				"boot": Color("#92400e"),
				"sole": Color("#fde68a"),
				"hat_style": "sunhat" if p1 else "tudung",
				"hat_col": Color("#fde68a") if p1 else Color("#38bdf8"),
				"hat_trim": Color("#0284c7"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": false,
			}
		"flood_raincoat":
			return {
				"tunic": Color("#eab308"),
				"trim": Color("#f8fafc"),
				"slacks": Color("#0f172a"),
				"boot": Color("#1e293b"),
				"sole": Color("#facc15"),
				"hat_style": "rainhat" if p1 else "tudung",
				"hat_col": Color("#facc15") if p1 else Color("#0284c7"),
				"hat_trim": Color("#f8fafc"),
				"apron": false,
				"safety_vest": true,
				"rain_boots": true,
			}
		"ramadan_bazaar":
			return {
				"tunic": Color("#6d28d9") if p1 else Color("#be185d"),
				"trim": Color("#fde047"),
				"slacks": Color("#1e1b4b") if p1 else Color("#500724"),
				"boot": Color("#1e293b"),
				"sole": Color("#fde68a"),
				"hat_style": "songkok" if p1 else "tudung",
				"hat_col": Color("#1e1b4b") if p1 else Color("#fef3c7"),
				"hat_trim": Color("#fde047"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": false,
			}
		"kenduri_festive":
			return {
				"tunic": Color("#047857") if p1 else Color("#9f1239"),
				"trim": Color("#facc15"),
				"slacks": Color("#064e3b") if p1 else Color("#4c0519"),
				"boot": Color("#451a03"),
				"sole": Color("#fde047"),
				"hat_style": "songkok" if p1 else "tudung",
				"hat_col": Color("#0f172a") if p1 else Color("#fde68a"),
				"hat_trim": Color("#facc15"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": false,
			}
		_:
			return {
				"tunic": Color("#0d9488") if p1 else Color("#2563eb"),
				"trim": Color("#99f6e4") if p1 else Color("#bfdbfe"),
				"slacks": Color("#1e293b") if p1 else Color("#1e3a8a"),
				"boot": Color("#1e293b"),
				"sole": Color.WHITE,
				"hat_style": "songkok" if p1 else "tudung",
				"hat_col": Color("#0f172a") if p1 else Color("#fef3c7"),
				"hat_trim": Color("#fde047"),
				"apron": false,
				"safety_vest": false,
				"rain_boots": false,
			}


func build_player_scene(player_script: Script) -> CharacterBody3D:
	var root := CharacterBody3D.new()
	root.name = "Player"
	root.set_script(player_script)

	# Collider
	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.6
	col.shape = cap
	col.position = Vector3(0.0, 0.8, 0.0)
	root.add_child(col)

	var accent_gold := Color("#fde047")
	var skin_col := Color("#f0bc88")
	var ring_col := Color("#14b8a6")

	# Player Ground Ring
	var ring := MeshInstance3D.new()
	ring.name = "GroundRing"
	var tm := TorusMesh.new()
	tm.outer_radius = 0.70
	tm.inner_radius = 0.58
	tm.rings = 32
	ring.mesh = tm
	ring.position = Vector3(0.0, 0.04, 0.0)
	var ring_mat := _make_unshaded_mat(ring_col)
	ring.material_override = ring_mat
	root.add_child(ring)

	# Glowing Dash Wind Ring
	var dash_ring := MeshInstance3D.new()
	dash_ring.name = "DashRing"
	var dtm := TorusMesh.new()
	dtm.outer_radius = 0.94
	dtm.inner_radius = 0.80
	dtm.rings = 28
	dash_ring.mesh = dtm
	dash_ring.position = Vector3(0.0, 0.48, 0.0)
	dash_ring.material_override = _make_unshaded_mat(accent_gold)
	dash_ring.visible = false
	root.add_child(dash_ring)

	# Visual Root (rotates toward facing direction)
	var visual := Node3D.new()
	visual.name = "VisualRoot"
	root.add_child(visual)

	var chev := _make_cylinder(0.02, 0.16, 0.04, accent_gold, true)
	chev.name = "DirectionChevron"
	chev.rotation_degrees.x = 90.0
	chev.position = Vector3(0.0, 0.05, 0.72)
	visual.add_child(chev)

	var dust := _make_sphere(0.14, Color(0.96, 0.96, 0.92, 0.52))
	dust.name = "DustPuff"
	dust.position = Vector3(0.0, 0.14, -0.46)
	dust.visible = false
	visual.add_child(dust)

	# ------------------------------------------------------------------
	# FEET
	# ------------------------------------------------------------------
	var feet := Node3D.new()
	feet.name = "Feet"
	visual.add_child(feet)
	for side_i in [-1, 1]:
		var s_name := "FootL" if side_i < 0 else "FootR"
		var foot := Node3D.new()
		foot.name = s_name
		foot.position = Vector3(float(side_i) * 0.16, 0.16, 0.0)
		feet.add_child(foot)

		var boot := _make_capsule(0.105, 0.24, Color("#1e293b"))
		boot.name = "Boot"
		boot.position = Vector3(0.0, 0.0, 0.02)
		foot.add_child(boot)

		var toe := _make_sphere(0.105, Color("#1e293b"))
		toe.name = "ToeCap"
		toe.scale = Vector3(1.0, 0.72, 1.25)
		toe.position = Vector3(0.0, -0.05, 0.09)
		foot.add_child(toe)

		var sole := _make_box(Vector3(0.20, 0.05, 0.30), Color.WHITE)
		sole.name = "Sole"
		sole.position = Vector3(0.0, -0.11, 0.04)
		foot.add_child(sole)

	# ------------------------------------------------------------------
	# BODY & OUTFIT LAYERS
	# ------------------------------------------------------------------
	var body := Node3D.new()
	body.name = "Body"
	visual.add_child(body)

	var slacks := _make_cylinder(0.27, 0.32, 0.38, Color("#1e293b"))
	slacks.name = "Slacks"
	slacks.position = Vector3(0.0, 0.35, 0.0)
	body.add_child(slacks)

	var torso := _make_capsule(0.33, 0.74, Color("#0d9488"))
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.77, 0.0)
	body.add_child(torso)

	var sampin := _make_cylinder(0.355, 0.365, 0.22, Color("#99f6e4"))
	sampin.name = "Sampin"
	sampin.position = Vector3(0.0, 0.55, 0.0)
	body.add_child(sampin)

	var sampin_trim := _make_cylinder(0.362, 0.368, 0.04, accent_gold, true)
	sampin_trim.name = "SampinTrim"
	sampin_trim.position = Vector3(0.0, 0.65, 0.0)
	body.add_child(sampin_trim)

	var neck := _make_cylinder(0.14, 0.16, 0.14, skin_col)
	neck.name = "Neck"
	neck.position = Vector3(0.0, 1.13, 0.0)
	body.add_child(neck)

	var collar := _make_cylinder(0.22, 0.26, 0.11, Color("#f8fafc"))
	collar.name = "Collar"
	collar.position = Vector3(0.0, 1.09, 0.0)
	body.add_child(collar)

	var badge := _make_box(Vector3(0.15, 0.13, 0.06), accent_gold, true)
	badge.name = "Badge"
	badge.position = Vector3(0.13, 0.89, 0.31)
	body.add_child(badge)

	# Backpack
	var backpack := Node3D.new()
	backpack.name = "Backpack"
	body.add_child(backpack)
	var pack_body := _make_box(Vector3(0.38, 0.44, 0.22), Color("#0f5e56"))
	pack_body.name = "PackBody"
	pack_body.position = Vector3(0.0, 0.81, -0.32)
	backpack.add_child(pack_body)
	var pack_flap := _make_box(Vector3(0.41, 0.14, 0.25), Color("#99f6e4"))
	pack_flap.name = "PackFlap"
	pack_flap.position = Vector3(0.0, 0.98, -0.32)
	backpack.add_child(pack_flap)
	var buckle := _make_box(Vector3(0.10, 0.08, 0.05), accent_gold, true)
	buckle.name = "PackBuckle"
	buckle.position = Vector3(0.0, 0.90, -0.44)
	backpack.add_child(buckle)
	for sx in [-0.16, 0.16]:
		var strap := _make_box(Vector3(0.065, 0.40, 0.34), Color("#99f6e4"))
		strap.name = "StrapL" if sx < 0.0 else "StrapR"
		strap.position = Vector3(sx, 0.86, -0.10)
		backpack.add_child(strap)

	# Toggleable Safety Vest (visible on River Safety, Orchard, Flood Raincoat)
	var vest := Node3D.new()
	vest.name = "SafetyVest"
	vest.visible = false
	body.add_child(vest)
	for sx in [-0.15, 0.15]:
		var band := _make_box(Vector3(0.08, 0.44, 0.56), Color("#fde047"), true)
		band.name = "ReflectorL" if sx < 0.0 else "ReflectorR"
		band.position = Vector3(sx, 0.82, 0.0)
		vest.add_child(band)
	var waist_ref := _make_cylinder(0.365, 0.37, 0.07, Color("#fde047"), true)
	waist_ref.name = "ReflectorWaist"
	waist_ref.position = Vector3(0.0, 0.66, 0.0)
	vest.add_child(waist_ref)

	# Toggleable Market / Orchard Apron
	var apron := Node3D.new()
	apron.name = "Apron"
	apron.visible = false
	body.add_child(apron)
	var apron_front := _make_box(Vector3(0.46, 0.56, 0.08), Color("#dc2626"))
	apron_front.name = "ApronFront"
	apron_front.position = Vector3(0.0, 0.66, 0.32)
	apron.add_child(apron_front)
	var apron_pocket := _make_box(Vector3(0.28, 0.16, 0.05), Color.WHITE)
	apron_pocket.name = "ApronPocket"
	apron_pocket.position = Vector3(0.0, 0.58, 0.36)
	apron.add_child(apron_pocket)

	# ------------------------------------------------------------------
	# HEAD, EXPRESSIVE FACE & ALL HEADWEAR VARIANTS
	# ------------------------------------------------------------------
	var head_group := Node3D.new()
	head_group.name = "HeadGroup"
	head_group.position = Vector3(0.0, 1.40, 0.0)
	visual.add_child(head_group)

	var head := _make_sphere(0.315, skin_col)
	head.name = "Head"
	head.scale = Vector3(1.03, 0.98, 1.0)
	head_group.add_child(head)

	for side_i in [-1, 1]:
		var ear := _make_sphere(0.072, skin_col.darkened(0.04))
		ear.name = "EarL" if side_i < 0 else "EarR"
		ear.scale = Vector3(0.65, 1.0, 0.85)
		ear.position = Vector3(float(side_i) * 0.31, -0.01, -0.01)
		head_group.add_child(ear)

	var face := Node3D.new()
	face.name = "Face"
	head_group.add_child(face)
	for side_i in [-1, 1]:
		var s := float(side_i)
		var eye := Node3D.new()
		eye.name = "EyeL" if side_i < 0 else "EyeR"
		eye.position = Vector3(s * 0.115, 0.02, 0.265)
		face.add_child(eye)

		var sclera := _make_sphere(0.072, Color.WHITE)
		sclera.name = "Sclera"
		sclera.scale = Vector3(0.95, 1.08, 0.72)
		eye.add_child(sclera)
		var iris := _make_sphere(0.050, Color("#3b2818"))
		iris.name = "Iris"
		iris.position = Vector3(0.0, -0.002, 0.032)
		eye.add_child(iris)
		var pupil := _make_sphere(0.032, Color("#0f172a"))
		pupil.name = "Pupil"
		pupil.position = Vector3(0.0, -0.002, 0.052)
		eye.add_child(pupil)
		var shine := _make_sphere(0.017, Color.WHITE, true)
		shine.name = "Highlight"
		shine.position = Vector3(0.018, 0.022, 0.068)
		eye.add_child(shine)

		var brow := _make_box(Vector3(0.095, 0.026, 0.03), Color("#1e293b"))
		brow.name = "EyebrowL" if side_i < 0 else "EyebrowR"
		brow.position = Vector3(s * 0.115, 0.115, 0.275)
		brow.rotation_degrees.z = -9.0 * s
		face.add_child(brow)

		var blush := _make_sphere(0.052, Color("#fda4af"))
		blush.name = "BlushL" if side_i < 0 else "BlushR"
		blush.scale = Vector3(1.2, 0.65, 0.5)
		blush.position = Vector3(s * 0.195, -0.065, 0.235)
		face.add_child(blush)

	var nose := _make_sphere(0.038, skin_col.darkened(0.08))
	nose.name = "Nose"
	nose.scale = Vector3(1.1, 0.85, 1.0)
	nose.position = Vector3(0.0, -0.03, 0.308)
	face.add_child(nose)

	# Curved friendly smile
	var smile := Node3D.new()
	smile.name = "Smile"
	smile.position = Vector3(0.0, -0.105, 0.285)
	face.add_child(smile)
	var smile_mid := _make_box(Vector3(0.085, 0.024, 0.032), Color("#9f1239"))
	smile_mid.name = "Center"
	smile.add_child(smile_mid)
	for sx in [-1.0, 1.0]:
		var corner := _make_box(Vector3(0.042, 0.022, 0.030), Color("#9f1239"))
		corner.name = "CornerL" if sx < 0.0 else "CornerR"
		corner.position = Vector3(sx * 0.054, 0.012, -0.008)
		corner.rotation_degrees.z = 26.0 * sx
		smile.add_child(corner)

	# All Headwear Variants as real nodes (toggled by outfit)
	var headwear := Node3D.new()
	headwear.name = "Headwear"
	head_group.add_child(headwear)

	var hair := Node3D.new()
	hair.name = "Hair"
	headwear.add_child(hair)
	var hair_main := _make_sphere(0.322, Color("#1e293b"))
	hair_main.name = "HairCap"
	hair_main.position = Vector3(0.0, 0.045, -0.045)
	hair.add_child(hair_main)
	for sx in [-1.0, 1.0]:
		var bang := _make_sphere(0.062, Color("#1e293b"))
		bang.name = "BangL" if sx < 0.0 else "BangR"
		bang.scale = Vector3(1.25, 0.55, 0.72)
		bang.position = Vector3(sx * 0.105, 0.142, 0.215)
		hair.add_child(bang)

	# Songkok
	var songkok := Node3D.new()
	songkok.name = "Songkok"
	headwear.add_child(songkok)
	var s_crown := _make_cylinder(0.245, 0.275, 0.23, Color("#0f172a"))
	s_crown.name = "Crown"
	s_crown.position = Vector3(0.0, 0.27, 0.0)
	songkok.add_child(s_crown)
	var s_band := _make_cylinder(0.28, 0.28, 0.05, accent_gold, true)
	s_band.name = "GoldBand"
	s_band.position = Vector3(0.0, 0.18, 0.0)
	songkok.add_child(s_band)

	# Kopiah
	var kopiah := Node3D.new()
	kopiah.name = "Kopiah"
	kopiah.visible = false
	headwear.add_child(kopiah)
	var k_cap := _make_cylinder(0.255, 0.275, 0.19, Color.WHITE)
	k_cap.name = "Cap"
	k_cap.position = Vector3(0.0, 0.24, 0.0)
	kopiah.add_child(k_cap)
	var k_trim := _make_cylinder(0.28, 0.28, 0.042, accent_gold, true)
	k_trim.name = "TrimBand"
	k_trim.position = Vector3(0.0, 0.17, 0.0)
	kopiah.add_child(k_trim)

	# Cap / Rainhat
	var cap_hat := Node3D.new()
	cap_hat.name = "Cap"
	cap_hat.visible = false
	headwear.add_child(cap_hat)
	var c_dome := _make_sphere(0.325, Color("#f97316"))
	c_dome.name = "Dome"
	c_dome.scale = Vector3(1.0, 0.85, 1.0)
	c_dome.position = Vector3(0.0, 0.13, -0.01)
	cap_hat.add_child(c_dome)
	var c_visor := _make_box(Vector3(0.38, 0.048, 0.26), Color("#fef08a"))
	c_visor.name = "Visor"
	c_visor.position = Vector3(0.0, 0.14, 0.27)
	c_visor.rotation_degrees.x = 6.0
	cap_hat.add_child(c_visor)
	var c_btn := _make_sphere(0.042, Color("#fef08a"))
	c_btn.name = "TopButton"
	c_btn.position = Vector3(0.0, 0.41, -0.01)
	cap_hat.add_child(c_btn)

	# SunHat
	var sunhat := Node3D.new()
	sunhat.name = "SunHat"
	sunhat.visible = false
	headwear.add_child(sunhat)
	var sh_brim := _make_cylinder(0.49, 0.51, 0.042, Color("#fde68a"))
	sh_brim.name = "Brim"
	sh_brim.position = Vector3(0.0, 0.19, 0.0)
	sunhat.add_child(sh_brim)
	var sh_crown := _make_cylinder(0.24, 0.28, 0.19, Color("#fde68a"))
	sh_crown.name = "Crown"
	sh_crown.position = Vector3(0.0, 0.30, 0.0)
	sunhat.add_child(sh_crown)
	var sh_rib := _make_cylinder(0.29, 0.29, 0.055, Color("#0284c7"))
	sh_rib.name = "Ribbon"
	sh_rib.position = Vector3(0.0, 0.23, 0.0)
	sunhat.add_child(sh_rib)

	# Terendak (Malaysian conical paddy hat)
	var terendak := Node3D.new()
	terendak.name = "Terendak"
	terendak.visible = false
	headwear.add_child(terendak)
	var t_scarf := _make_sphere(0.335, Color("#fef3c7"))
	t_scarf.name = "InnerScarf"
	t_scarf.position = Vector3(0.0, 0.02, -0.04)
	t_scarf.visible = false
	terendak.add_child(t_scarf)
	var t_cone := _make_cylinder(0.04, 0.58, 0.28, Color("#d97706"))
	t_cone.name = "Cone"
	t_cone.position = Vector3(0.0, 0.34, 0.0)
	terendak.add_child(t_cone)
	var t_rim := _make_cylinder(0.58, 0.60, 0.036, Color("#fde68a"))
	t_rim.name = "Rim"
	t_rim.position = Vector3(0.0, 0.20, 0.0)
	terendak.add_child(t_rim)

	# Tudung (Modest layered headscarf framing the face + shoulder drape + brooch)
	var tudung := Node3D.new()
	tudung.name = "Tudung"
	tudung.visible = false
	headwear.add_child(tudung)
	var tu_crown := _make_sphere(0.335, Color("#fef3c7"))
	tu_crown.name = "ScarfCrown"
	tu_crown.scale = Vector3(1.06, 1.05, 1.02)
	tu_crown.position = Vector3(0.0, 0.055, -0.070)
	tudung.add_child(tu_crown)
	var tu_drape := _make_cylinder(0.285, 0.39, 0.24, Color("#2563eb"))
	tu_drape.name = "ScarfDrape"
	tu_drape.position = Vector3(0.0, -0.30, -0.025)
	tudung.add_child(tu_drape)
	var tu_pin := _make_sphere(0.048, accent_gold, true)
	tu_pin.name = "BroochPin"
	tu_pin.position = Vector3(0.16, -0.22, 0.275)
	tudung.add_child(tu_pin)

	# ------------------------------------------------------------------
	# ARTICULATED ARMS + HANDS + CARETAKER TOOL
	# ------------------------------------------------------------------
	for side_i in [-1, 1]:
		var arm := Node3D.new()
		arm.name = "ArmL" if side_i < 0 else "ArmR"
		arm.position = Vector3(float(side_i) * 0.38, 0.98, 0.0)
		visual.add_child(arm)

		var shoulder := _make_sphere(0.096, Color("#14b8a6"))
		shoulder.name = "Shoulder"
		arm.add_child(shoulder)

		var sleeve := _make_capsule(0.096, 0.38, Color("#14b8a6"))
		sleeve.name = "Sleeve"
		sleeve.position = Vector3(0.0, -0.16, 0.0)
		arm.add_child(sleeve)

		var cuff := _make_cylinder(0.102, 0.102, 0.055, Color("#f8fafc"))
		cuff.name = "Cuff"
		cuff.position = Vector3(0.0, -0.30, 0.0)
		arm.add_child(cuff)

		var hand := _make_sphere(0.096, skin_col)
		hand.name = "Hand"
		hand.position = Vector3(0.0, -0.38, 0.0)
		arm.add_child(hand)

		if side_i > 0:
			var tool := Node3D.new()
			tool.name = "ToolProp"
			tool.position = Vector3(0.0, -0.40, 0.16)
			tool.visible = false
			arm.add_child(tool)
			var handle := _make_cylinder(0.038, 0.042, 0.60, Color("#78350f"))
			handle.name = "Handle"
			handle.rotation_degrees.x = 76.0
			tool.add_child(handle)
			var head_tool := _make_box(Vector3(0.26, 0.14, 0.16), accent_gold, true)
			head_tool.name = "ToolHead"
			head_tool.position = Vector3(0.0, 0.08, 0.28)
			tool.add_child(head_tool)

	# ------------------------------------------------------------------
	# CARRIED PARCEL VISUAL
	# ------------------------------------------------------------------
	var carried := Node3D.new()
	carried.name = "CarriedVisual"
	carried.position = Vector3(0.0, 0.94, 0.58)
	carried.visible = false
	visual.add_child(carried)

	var parcel := _make_box(Vector3(0.48, 0.36, 0.44), accent_gold, true)
	parcel.name = "Parcel"
	carried.add_child(parcel)
	var rib_x := _make_box(Vector3(0.50, 0.38, 0.10), Color.WHITE)
	rib_x.name = "RibbonX"
	carried.add_child(rib_x)
	var rib_z := _make_box(Vector3(0.10, 0.38, 0.46), Color.WHITE)
	rib_z.name = "RibbonZ"
	carried.add_child(rib_z)

	# ------------------------------------------------------------------
	# FLOATING NAME & TOSS HINT LABELS
	# ------------------------------------------------------------------
	var tag := Label3D.new()
	tag.name = "NameTag"
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.font_size = 34
	tag.outline_size = 8
	tag.pixel_size = 0.011
	tag.text = "P1: Aiman"
	tag.modulate = Color("#99f6e4")
	tag.outline_modulate = Color(0.04, 0.06, 0.12, 0.95)
	tag.position = Vector3(0.0, 2.26, 0.0)
	root.add_child(tag)

	var hint := Label3D.new()
	hint.name = "HintTag"
	hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hint.no_depth_test = true
	hint.font_size = 28
	hint.outline_size = 8
	hint.pixel_size = 0.011
	hint.modulate = accent_gold
	hint.outline_modulate = Color(0.04, 0.06, 0.12, 0.95)
	hint.position = Vector3(0.0, 2.66, 0.0)
	hint.visible = false
	root.add_child(hint)

	_set_owners_recursive(root, root)
	apply_outfit_to_rig(root, 1, "casual_kampung")
	return root


static func apply_outfit_to_rig(root: Node3D, player_id: int, outfit_id: String) -> void:
	var style := get_outfit_style(player_id, outfit_id)
	var vest_col: Color = style["tunic"]
	var trim_col: Color = style["trim"]
	var skin_col := Color("#f0bc88") if player_id == 1 else Color("#eab37e")
	var ring_col := Color("#14b8a6") if player_id == 1 else Color("#3b82f6")
	var is_vest: bool = bool(style.get("safety_vest", false))
	var is_apron: bool = bool(style.get("apron", false))
	var is_rain: bool = bool(style.get("rain_boots", false))
	var hat_style: String = str(style.get("hat_style", "songkok"))
	var hat_col: Color = style.get("hat_col", Color("#0f172a"))
	var hat_trim: Color = style.get("hat_trim", Color("#fde047"))

	_set_mesh_color(root.get_node_or_null("GroundRing"), ring_col, false, true)
	var tag := root.get_node_or_null("NameTag") as Label3D
	if tag != null:
		tag.modulate = Color("#99f6e4") if player_id == 1 else Color("#bfdbfe")

	# Body & outfit parts
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Slacks"), style["slacks"])
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Torso"), vest_col)
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Sampin"), trim_col, is_vest)
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Neck"), skin_col)
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Backpack/PackBody"), vest_col.darkened(0.28))
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Backpack/PackFlap"), trim_col)
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Backpack/StrapL"), trim_col)
	_set_mesh_color(root.get_node_or_null("VisualRoot/Body/Backpack/StrapR"), trim_col)

	var safety_vest := root.get_node_or_null("VisualRoot/Body/SafetyVest") as Node3D
	if safety_vest != null:
		safety_vest.visible = is_vest
		if is_vest:
			for c in safety_vest.get_children():
				_set_mesh_color(c, trim_col, true)

	var apron := root.get_node_or_null("VisualRoot/Body/Apron") as Node3D
	if apron != null:
		apron.visible = is_apron
		if is_apron:
			_set_mesh_color(apron.get_node_or_null("ApronFront"), style.get("apron_col", Color("#dc2626")))

	# Feet & rain boots
	for fname in ["FootL", "FootR"]:
		var f := root.get_node_or_null("VisualRoot/Feet/" + fname) as Node3D
		if f == null:
			continue
		var boot := f.get_node_or_null("Boot") as MeshInstance3D
		if boot != null:
			boot.scale = Vector3(1.05, 1.38 if is_rain else 1.0, 1.05)
			boot.position.y = 0.04 if is_rain else 0.0
			_set_mesh_color(boot, style["boot"])
		_set_mesh_color(f.get_node_or_null("ToeCap"), style["boot"])
		_set_mesh_color(f.get_node_or_null("Sole"), style["sole"])

	# Arms & hands
	var sleeve_col := vest_col.lightened(0.08)
	for aname in ["ArmL", "ArmR"]:
		var a := root.get_node_or_null("VisualRoot/" + aname)
		if a == null:
			continue
		_set_mesh_color(a.get_node_or_null("Shoulder"), sleeve_col)
		_set_mesh_color(a.get_node_or_null("Sleeve"), sleeve_col)
		_set_mesh_color(a.get_node_or_null("Hand"), skin_col)

	# Head & ears
	_set_mesh_color(root.get_node_or_null("VisualRoot/HeadGroup/Head"), skin_col)
	_set_mesh_color(root.get_node_or_null("VisualRoot/HeadGroup/EarL"), skin_col.darkened(0.04))
	_set_mesh_color(root.get_node_or_null("VisualRoot/HeadGroup/EarR"), skin_col.darkened(0.04))
	_set_mesh_color(root.get_node_or_null("VisualRoot/HeadGroup/Face/Nose"), skin_col.darkened(0.08))

	# Headwear visibility & colors
	var hw := root.get_node_or_null("VisualRoot/HeadGroup/Headwear")
	if hw == null:
		return
	var show_hair := hat_style != "tudung" and hat_style != "terendak"
	var hair_n := hw.get_node_or_null("Hair") as Node3D
	if hair_n != null:
		hair_n.visible = show_hair
	var ear_l := root.get_node_or_null("VisualRoot/HeadGroup/EarL") as Node3D
	var ear_r := root.get_node_or_null("VisualRoot/HeadGroup/EarR") as Node3D
	if ear_l != null:
		ear_l.visible = hat_style != "tudung"
	if ear_r != null:
		ear_r.visible = hat_style != "tudung"

	for hname in ["Songkok", "Kopiah", "Cap", "SunHat", "Terendak", "Tudung"]:
		var hn := hw.get_node_or_null(hname) as Node3D
		if hn != null:
			hn.visible = false

	match hat_style:
		"terendak":
			var td := hw.get_node_or_null("Terendak") as Node3D
			if td != null:
				td.visible = true
				_set_mesh_color(td.get_node_or_null("Cone"), hat_col)
				_set_mesh_color(td.get_node_or_null("Rim"), hat_trim)
				var isc := td.get_node_or_null("InnerScarf") as Node3D
				if isc != null:
					isc.visible = player_id == 2
		"kopiah":
			var kp := hw.get_node_or_null("Kopiah") as Node3D
			if kp != null:
				kp.visible = true
				_set_mesh_color(kp.get_node_or_null("Cap"), hat_col)
				_set_mesh_color(kp.get_node_or_null("TrimBand"), hat_trim, true)
		"cap", "rainhat":
			var cp := hw.get_node_or_null("Cap") as Node3D
			if cp != null:
				cp.visible = true
				_set_mesh_color(cp.get_node_or_null("Dome"), hat_col)
				_set_mesh_color(cp.get_node_or_null("Visor"), hat_trim)
				_set_mesh_color(cp.get_node_or_null("TopButton"), hat_trim)
		"sunhat":
			var sh := hw.get_node_or_null("SunHat") as Node3D
			if sh != null:
				sh.visible = true
				_set_mesh_color(sh.get_node_or_null("Brim"), hat_col)
				_set_mesh_color(sh.get_node_or_null("Crown"), hat_col)
				_set_mesh_color(sh.get_node_or_null("Ribbon"), hat_trim)
		"tudung":
			var tu := hw.get_node_or_null("Tudung") as Node3D
			if tu != null:
				tu.visible = true
				_set_mesh_color(tu.get_node_or_null("ScarfCrown"), hat_col)
				_set_mesh_color(tu.get_node_or_null("ScarfDrape"), vest_col.lightened(0.12))
				_set_mesh_color(tu.get_node_or_null("BroochPin"), hat_trim, true)
		_:
			var sk := hw.get_node_or_null("Songkok") as Node3D
			if sk != null:
				sk.visible = true
				_set_mesh_color(sk.get_node_or_null("Crown"), hat_col)
				_set_mesh_color(sk.get_node_or_null("GoldBand"), hat_trim, true)


static func _set_mesh_color(node: Node, col: Color, emissive: bool = false, unshaded: bool = false) -> void:
	var mi := node as MeshInstance3D
	if mi == null:
		return
	var mat := mi.material_override as StandardMaterial3D
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.resource_local_to_scene = true
		mi.material_override = mat
	elif not mat.resource_local_to_scene:
		mat = mat.duplicate() as StandardMaterial3D
		mat.resource_local_to_scene = true
		mi.material_override = mat
	mat.albedo_color = col
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		mat.emission_enabled = emissive
		if emissive:
			mat.emission = col
			mat.emission_energy_multiplier = 0.35


func _set_owners_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owners_recursive(child, owner_root)


func _make_box(sz: Vector3, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = _make_mat(color, emissive)
	return mi


func _make_capsule(r: float, h: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = h
	mi.mesh = cm
	mi.material_override = _make_mat(color)
	return mi


func _make_cylinder(top_r: float, bot_r: float, h: float, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = _make_mat(color, emissive)
	return mi


func _make_sphere(r: float, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 12
	mi.mesh = sm
	mi.material_override = _make_mat(color, emissive)
	return mi


func _make_mat(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_local_to_scene = true
	mat.albedo_color = color
	mat.roughness = 0.56
	if color.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.35
	return mat


func _make_unshaded_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_local_to_scene = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	return mat
