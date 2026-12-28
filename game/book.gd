extends Node2D
const R = preload("res://rules.gd")
var SAVE = "user://roster.dat"
const INK = Color("273b39")
const RED = Color("913f2b")
const GOLD = Color("af884b")
const PAPER = Color("f6ecd4")
var serif = SystemFont.new()
var sans = SystemFont.new()
var ui = Control.new()
var heroes = []
var selected = 0
var h
var tab = 0
var sub = 0
var leaf = 0

var notice = ""
var pending = -1
var saved = true
var fields = {}

func _ready():
	serif.font_names = ["Georgia","Times New Roman"]
	sans.font_names = ["Segoe UI"]
	add_child(ui)
	add_child(gm)
	load_party()
	campaign.discover()
	briefing=not fight.s and not campaign.current.is_empty()
	refresh()
	if "--verify-srd" in OS.get_cmdline_user_args():
		var baseline=Time.get_ticks_usec()
		var ok=campaign.modules.has("observatory-foundation-v1") and campaign.modules.has("copper-drift-v1") and lib.open() and lib.toc.size()==520 and lib.picture(363)!=null
		var sample=R.blank()
		sample.level=20
		R.build(sample,11)
		ok=ok and A.cap(sample)==9 and DB.SPELLS.size()==339 and DB.FEATS.size()==17 and A.pb(sample)==6
		var mixed=R.blank()
		R.build(mixed,4)
		ok=ok and R.add_class(mixed,8)=="" and MC.total(mixed)==2 and Act.left(mixed,"Second Wind")==2
		var sample_battle=Battle.new()
		mixed.alignment=0
		mixed.hero="Test"
		mixed.race=0
		R.refresh(mixed)
		mixed.active=true
		sample_battle.party=[mixed]
		ok=ok and sample_battle.launch(0)=="" and not sample_battle.choices().is_empty()
		print("Release check    ",ok,"   elapsed us ",Time.get_ticks_usec()-baseline)
		get_tree().quit(0 if ok else 2)

func load_party():
	var paths=[SAVE,SAVE+".bak"]
	if SAVE=="user://roster.dat" and not FileAccess.file_exists(SAVE) and not FileAccess.file_exists(SAVE+".bak") and "--verify-srd" not in OS.get_cmdline_user_args():
		var old=OS.get_user_data_dir().get_base_dir().path_join("Party Folio/roster.dat")
		paths.append_array([old,old+".bak"])
	for path in paths:
		if FileAccess.file_exists(path):
			var file = FileAccess.open(path,FileAccess.READ)
			if file:
				var d = file.get_var()
				if d is Dictionary and d.has("heroes") and d.heroes is Array and not d.heroes.is_empty():
					heroes = d.heroes
					fight.s=d.get("battle",{})
					campaign.progress=d.get("progress",{})
					campaign.current=d.get("module","")
					var migrate=heroes.any(func(p): return not p.has("xp"))
					for hero in heroes: R.upgrade(hero)
					selected = clampi(d.get("selected",0),0,heroes.size()-1)
					file.close()
					if ((migrate and path==SAVE) or path not in [SAVE,SAVE+".bak"]) and "--verify-srd" not in OS.get_cmdline_user_args(): store_party()
					break
	if heroes.is_empty(): heroes.append(R.blank())
	h = heroes[selected]
	fight.party=heroes

func store_party():
	saved = false
	var file = FileAccess.open(SAVE+".new",FileAccess.WRITE)
	if not file: return
	file.store_var({"heroes":heroes,"selected":selected,"battle":fight.s,"progress":campaign.progress,"module":campaign.current})
	file.flush()
	if file.get_error()!=OK: return
	file.close()
	var dir = DirAccess.open("user://")
	if dir.file_exists(SAVE) and dir.rename(SAVE,SAVE+".bak")!=OK: return
	saved = dir.rename(SAVE+".new",SAVE)==OK

func _draw():
	draw_rect(Rect2(-2000,-2000,6000,6000),Color("172e30"))
	draw_rect(Rect2(17,19,1326,810),Color("764330"))
	draw_rect(Rect2(24,24,1312,793),GOLD)
	draw_rect(Rect2(26,26,1308,789),PAPER)
	for i in range(36):
		for side in [-1,1]:
			draw_line(Vector2(680+i*side,26),Vector2(680+i*side,814),Color(0.23,0.14,0.07,0.24*pow(1-i/36.0,2)),1)
	for x in [68,727]:
		for y in [86,748]:
			draw_line(Vector2(x,y),Vector2(x+565,y),GOLD,2)

	if reading or fight.s or briefing: return
	for y in [195,299,476,603]:
		draw_line(Vector2(68,y),Vector2(632,y),Color("ccb991"),1)
		draw_colored_polygon(PackedVector2Array([Vector2(344,y),Vector2(350,y-4),Vector2(356,y),Vector2(350,y+4)]),GOLD)
	if h==null or h.kind<0: return
	for x in [243,433]:
		for y in [213,318,402]:
			draw_line(Vector2(x,y),Vector2(x,y+55),Color("d8c7a5"),1)

func label(x,y,w,t,size=22,c=INK,small=false):
	var l = Label.new()
	l.position = Vector2(x,y)
	l.size.x = w
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font",sans if small else serif)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",c)
	l.add_theme_constant_override("line_spacing",1)
	l.text = t
	ui.add_child(l)

func button(x,y,w,t,cb,on=false):
	var b = Button.new()
	b.position = Vector2(x,y)
	b.size = Vector2(w,39)
	b.text = t
	b.clip_text = true
	b.tooltip_text = t
	b.add_theme_font_override("font",sans)
	b.add_theme_font_size_override("font_size",18)
	for state in ["normal","hover","pressed","hover_pressed"]:
		var style = StyleBoxFlat.new()
		style.bg_color = (RED if on else Color("e9dbbd")) if state=="normal" else INK
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_"+state+"_color",INK if state=="normal" and not on else PAPER)
	b.add_theme_color_override("font_color",PAPER if on else INK)
	b.add_theme_color_override("font_focus_color",INK if not on else PAPER)
	b.pressed.connect(cb)
	ui.add_child(b)




func go(t,s=0,l=0):
	class_menu=false
	action_mode=false
	ability_swap=-1
	reset_page()
	viewed=-1
	picking=false
	preview=""
	tab=t
	sub=s
	leaf=l
	pending=-1

	notice=""
	refresh()

func commit(msg=""):
	if not MC.valid(h) and last_valid:
		h=last_valid.duplicate(true)
		heroes[selected]=h
		msg="Change cancelled. A class prerequisite would be lost."
	if R.missing(h)!="": h.active=false
	store_party()
	notice=msg
	pending=-1
	refresh()

func select_hero(i):
	selected=i
	current_class=-1
	h=heroes[i]
	store_party()
	go(0)

func create():
	heroes.append(R.blank())
	select_hero(heroes.size()-1)

func change(key,i):
	if key=="race" and h.race==i: return
	if key=="bg":
		if h.kind<0: return
		if h.bg!=i: R.background(h,i)
		else: h.chosen_bg=true
	elif key=="kind" and h.kind!=i:
		if h.kind>=0 and pending!=i:
			pending=i
			notice="Select again to reset all classes, choices and gear."
			refresh()
			return
		current_class=-1
		R.build(h,i)
	else:
		h[key]=i
		if key=="race" and h.kind>=0: R.refresh(h)
	commit()

func equip(i):
	commit(R.gear(h,i))

func join_party():
	var issue=R.missing(h)
	if issue!="":
		go(0,0,0 if h.kind<0 or h.hero.strip_edges()=="" else (1 if h.race<0 else 2))
		notice=issue
		refresh()
		return
	h.active=not h.active
	store_party()
	go(2,0,selected/6)

func remove():
	if pending!=selected:
		pending=selected
		notice="Press Delete again to erase this character."
		refresh()
		return
	heroes.remove_at(selected)
	if heroes.is_empty(): heroes.append(R.blank())
	select_hero(mini(selected,heroes.size()-1))

func text_edit(key,x,w,placeholder):
	var edit=LineEdit.new()
	edit.position=Vector2(x,270)
	edit.size=Vector2(w,45)
	edit.max_length=22
	edit.placeholder_text=placeholder
	edit.tooltip_text=placeholder
	edit.text=h[key]
	edit.add_theme_font_override("font",serif)
	edit.add_theme_font_size_override("font_size",20)
	edit.add_theme_color_override("font_color",INK)
	edit.add_theme_color_override("caret_color",RED)
	edit.add_theme_color_override("font_placeholder_color",Color("706653"))
	var style=StyleBoxFlat.new()
	style.bg_color=Color("fff8e7")
	style.content_margin_left=10
	style.border_width_bottom=2
	style.border_color=GOLD
	edit.add_theme_stylebox_override("normal",style)
	edit.text_changed.connect(rename_hero.bind(key))
	edit.text_submitted.connect(func(_t): refresh())
	ui.add_child(edit)

func rename_hero(value,key):
	h[key]=value
	if R.missing(h)!="": h.active=false
	store_party()
	fields.title.text=display(h)
	fields.gender.text=h.gender
	fields.issue.text=status()
	fields.save.text=save_text()
	fields.action.text=action_text()

func display(p):
	return p.hero.strip_edges() if p.hero.strip_edges()!="" else "New adventurer"

func status():
	var issue=R.missing(h)
	return issue if issue!="" else ("In party" if h.active else "In reserve")

func action_text():
	return "Finish identity" if R.missing(h)!="" else ("Move to reserve" if h.active else "Join party")

func save_text():
	return ("Saved locally" if saved else "Save failed") + "     /     %d in party" % heroes.filter(func(p): return p.active).size()

func row(y,items,level,active):
	var w=570.0/items.size()
	for i in range(items.size()):
		var cb=go.bind(i) if level==0 else (go.bind(tab,i) if level==1 else go.bind(tab,sub,i))
		button(727+i*w,y,w-5,items[i],cb,active==i)

func caption(x,y,t,w=560):
	label(x,y,w,t,17,RED,true)

func sheet():
	caption(68,45,"I      /      CHARACTER RECORD",340)
	if h.kind>=0: button(453,35,180,("Gain a level" if R.can_advance(h) else "Level %d   •   XP" % MC.total(h)),go.bind(3),true)
	label(68,100,360,display(h),34,RED)
	fields.title=ui.get_child(-1)
	fields.title.autowrap_mode=TextServer.AUTOWRAP_OFF
	fields.title.clip_text=true
	label(439,115,197,h.gender,18,RED,true)
	fields.gender=ui.get_child(-1)
	fields.gender.autowrap_mode=TextServer.AUTOWRAP_OFF
	fields.gender.clip_text=true
	var identity=[]
	for pair in [[h.race,R.SPECIES],[h.kind,R.CLASSES],[h.bg,R.BG],[h.alignment,R.ALIGN]]:
		if pair[0]>=0: identity.append(pair[1][pair[0]])
	var line="   /   ".join(identity) if identity else "Your character sheet fills in as you choose."
	if h.extra: line=class_list(h)
	label(68,159,565,line,18)
	var identity_label=ui.get_child(-1)
	identity_label.tooltip_text=line
	identity_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	identity_label.clip_text=true
	if h.kind<0:
		label(68,242,545,"Choose a class on the right",30,RED)
		label(68,335,550,"Your class sets your ability scores, background and skills.",21)
		label(68,414,550,"Your gear, class features and spells are ready to use.",19)
		label(68,515,545,"Hit points and armor class update automatically. You can change your gear at any time.",20)
	else:
		stats()
	caption(68,615,status())
	fields.issue=ui.get_child(-1)
	button(68,665,265,action_text(),join_party,true)
	fields.action=ui.get_child(-1)
	button(344,665,289,"+  New character",create)
	caption(68,764,save_text())
	fields.save=ui.get_child(-1)

func identity_page():
	row(208,["Class","Species","Alignment","Background"],2,leaf)
	text_edit("hero",727,211,"Character name")
	text_edit("gender",945,161,"Gender")
	text_edit("player",1113,179,"Player (optional)")
	if leaf==3 and h.kind<0:
		label(727,375,540,"Choose a class first.",23)
		button(727,450,565,"Choose class",go.bind(0,0,0))
		return
	var items=[R.CLASSES,R.SPECIES,R.ALIGN,R.BG][leaf]
	var key=["kind","race","alignment","bg"][leaf]
	caption(727,338,["Hover over a class to learn how it plays.","Hover over a species to learn about its traits.","Choose your character's outlook.","Your past is independent of your alignment."][leaf])
	for i in range(items.size()):
		button(727+(i%3)*190,385+(i/3)*51,185,items[i],change.bind(key,i),h[key]==i)
		if leaf==0: ui.get_child(-1).tooltip_text=items[i]+"\n"+Tips.CLASSES[i]
		if leaf==1: ui.get_child(-1).tooltip_text=items[i]+"\n"+Tips.SPECIES[i]
		if leaf==3: ui.get_child(-1).tooltip_text=Tips.BG[i]
	if leaf==3:
		caption(727,492,"Selected    /    "+R.BG[h.bg]+"    /    "+R.FEAT[h.bg])
		label(727,532,565,Tips.BG[h.bg]+"\nChanging background updates scores, training and origin spells.",17)
	if leaf==1 and h.race==0:
		label(727,562,565,"Dwarven Toughness adds 1 HP automatically.",18)
	if leaf<2:
		button(727,653,565,["Next   /   Species","Next   /   Alignment"][leaf],go.bind(0,0,leaf+1),true)
	else:
		button(727,653,275,"Review equipment",go.bind(1))
		button(1012,653,280,"Level & spells",go.bind(3))

func modify_skill(key,i):
	h.training[key]=i
	R.training(h)
	go(0,2,1)
	commit("Training updated")

func skills():
	row(209,["Bonuses","Choose training"],2,leaf)
	if leaf==1:
		var names=R.SK+DB.TOOLS
		if menu_key:
			caption(727,270,menu_key)
			list_begin(313,648)
			for i in R.skill_choices(h,menu_key):
				item(names[i],modify_skill.bind(menu_key,i),h.proficiencies[menu_key]==i)
			button(727,665,565,"Back to training",go.bind(0,2,1))
			return
		list_begin(270)
		for key in h.proficiencies:
			item(key+"    /    "+names[h.proficiencies[key]],choose_menu.bind(key))
		return
	caption(727,270,"Proficiency %+d    /    Expertise %+d" % [A.pb(h),A.pb(h)*2])
	list_begin(310)
	info("Tools    /    "+", ".join(R.tools(h)))
	info("Saving throws")
	for i in range(6): item("%s    %+d    /    Roll"%[R.AB[i],R.saves(h,i)],roll_test.bind(i,true))
	info("Skills")
	for i in range(18):
		var category="Expertise" if i in R.expert(h) else ("Trained" if i in R.trained(h) else "")
		item("%s     %+d      %s    /    Roll" % [R.SK[i],R.skill_bonus(h,i),category],roll_test.bind(i,false))

func equipment():
	var names=[DB.WEAPONS.keys(),DB.ARMOR.keys()+["Shield"],R.ITEMS.slice(10,17)][sub]
	caption(727,213,"Select again to return an item. Hover for details.")
	list_begin(253,652)
	for name in names:
		var i=R.ITEMS.find(name)
		var on=i in h.pack or i==h.weapon or i==h.armor or (i==9 and h.shield)
		var reason=R.gear(h.duplicate(true),i)
		var data=DB.WEAPONS.get(name,DB.ARMOR.get(name,[]))
		var extra=reason if reason else (data[0] if data else ("+2 AC" if i==9 else ""))
		var description="\n".join(data)
		if name in DB.WEAPONS: description+="\n"+DB.MASTERY[data[2]]
		item(name+"    /    "+R.money(R.PRICE[i])+"    "+extra,equip.bind(i),on,description)
	button(727,670,565,["Next   /   Armor","Next   /   Pack","Review party"][sub],go.bind(1,sub+1) if sub<2 else go.bind(2),true)

func toggle_grant():
	if not h.get("roll",0): h.roll=randi_range(1,10)
	h.grant=not h.get("grant",false)
	if R.funds(h)<-0.001:
		h.grant=true
		commit("Return purchases before removing the allowance.")
	else: commit("Starting gold roll   /   d10 = "+str(h.roll))


func roster():
	var pages=ceili(heroes.size()/6.0)
	leaf=clampi(leaf,0,pages-1)
	caption(727,222,"PARTY & RESERVE       /       %d of %d" % [leaf+1,pages])
	for i in range(leaf*6,mini(heroes.size(),leaf*6+6)):
		var p=heroes[i]
		var y=268+(i%6)*59
		var name_tag=display(p).left(16)+("  /  "+p.player.left(10) if p.player else "")
		button(727,y,335,name_tag,select_hero.bind(i),selected==i)
		var role=R.CLASSES[p.kind] if p.kind>=0 else "Draft"
		label(1074,y+7,220,role+" "+str(MC.total(p))+"   ·   "+("Party" if p.active else ("Draft" if R.missing(p) else "Reserve")),16,INK,true)
	if pages>1:
		button(727,648,155,"Previous",go.bind(2,0,leaf-1))
		button(889,648,155,"Next",go.bind(2,0,leaf+1))
	button(1051,648,241,"Delete selected",remove)

func refresh():
	revision+=1
	if MC.valid(h): last_valid=h.duplicate(true)
	queue_redraw()
	for c in ui.get_children():
		ui.remove_child(c)
		c.queue_free()
	if reading:
		reader()
		return
	if fight.s or briefing:
		battle_page()
		return
	sheet()
	caption(727,45,"II      /      JOURNEYMAN",300)
	button(918,35,162,"Adventures",brief,true)
	button(1090,35,202,"Open SRD 5.2.1",read_srd)
	row(104,["Character","Equipment","Party","Level & spells"],0,tab)
	row(154,[["Identity","Calculations","Training"],["Weapons","Armor","Pack"],["Roster","Summary","Credits"],["Level","Features","Feats","Options","Spells"]][tab],1,sub)
	if tab==2:
		if sub==0: roster()
		elif sub==1:
			var names=[]
			var total=0
			var trained=[]
			for p in heroes:
				if p.active:
					names.append(display(p))
					total+=R.funds(p)
					for i in R.trained(p):
						if R.SK[i] not in trained: trained.append(R.SK[i])
			label(727,225,565,"Expedition party",29,RED)
			label(727,288,565,"%d members     /     %s remaining\n\n" % [names.size(),R.money(total)]+("Combined skill training\n"+", ".join(trained) if names else "Finish a character, then choose Join party."),20)
		else:
			label(727,225,565,FileAccess.get_file_as_string("res://LICENSE.md")+"\n\nLevels 1–20. Multiclass levels share a character sheet. Actions and rests track uses. Combat handles initiative, movement, attacks and recovery.",18)
	elif (tab in [1,3] or sub>0) and (h.kind<0 or h.bg<0):
		label(727,273,565,"Choose a class first.",23)
		button(727,363,565,"Return to identity",go.bind(0,0,0))
	elif tab==3: class_page()
	elif tab==1: equipment()
	elif sub==0: identity_page()
	elif sub==1: abilities()
	else: skills()
	if tab==3 and h.kind>=0:
		button(727,760,277,"Classes   /   "+class_label(track()),open_classes,true)
		button(1015,760,277,"Actions & rests",open_actions)
		if notice:
			fields.issue.text=notice
			fields.issue.tooltip_text=notice
	else:
		caption(727,763,notice if notice else "01     /     "+["Character creation","Equipment","Party management","Class features and spells"][tab])





func stats():
	for i in range(3):
		var x=68+i*190
		caption(x,214,["HIT POINTS","ARMOR CLASS","PURSE"][i],175)
		label(x,240,180,([("%d/%d"%[Act.health(h),R.hp(h)] if h.get("lost",0) else str(R.hp(h))),str(R.ac(h)),R.money(R.funds(h))][i] if h.kind>=0 else "—"),32)
	for i in range(6):
		var x=68+(i%3)*190
		var y=316+(i/3)*83
		caption(x,y,R.AB[i].to_upper(),180)
		label(x,y+24,180,"%d   (%+d)" % [R.score(h,i),R.mod(h,i)] if h.kind>=0 else "—",24)
	if R.form(h):
		caption(68,493,"WILD SHAPE    /    "+h.effects["Wild Shape"])
		label(68,524,555,R.form(h).speed,18)
		button(68,560,255,"View beast form",show_form)
		button(336,560,290,"Return to normal",end_effect.bind("Wild Shape"))
		return
	caption(68,493,"EQUIPPED")
	label(68,522,565,"   /   ".join([R.ITEMS[h.weapon] if h.weapon>=0 else "Unarmed",R.ITEMS[h.armor] if h.armor>=0 else "Unarmored"])+("   /   Shield" if h.shield else ""),20)
	label(68,557,565,R.attack(h) if h.weapon>=0 else "Choose a weapon under Equipment.",18,INK,true)

const M=preload("res://magic.gd")
const DB=preload("res://reference.gd")
var viewed=-1
var picking=false
var preview=""
var offset=0

func read_page(title,body):
	label(727,210,565,title,20 if title.length()>37 else 25,RED)
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(727,258)
	scroll.size=Vector2(565,388)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	var l=Label.new()
	l.custom_minimum_size.x=535
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font",serif)
	l.add_theme_font_size_override("font_size",19)
	l.add_theme_color_override("font_color",INK)
	l.text=body
	scroll.add_child(l)

func inspect_entry(i,mode=false,page=0,name_=""):
	viewed=i
	picking=mode
	offset=page
	preview=name_
	notice=""
	refresh()

func apply_spell():
	if M.replace_spell(track(),viewed,preview):
		if track().kind==10: R.refresh(h)
		var chosen=preview
		go(3,sub)
		commit(chosen+" saved to "+display(h)+"’s spell list.")

const A=preload("res://advance.gd")
var menu_key=""
var candidate=""
var tier_filter=-1
var lines


func reset_page():
	miracle=""
	targets=[]
	cast_index=-1
	class_menu=false
	viewed=-1
	preview=""
	picking=false
	menu_key=""
	candidate=""
	tier_filter=-1

func list_begin(y=296,end=724):
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(727,y)
	scroll.size=Vector2(567,end-y)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	ui.add_child(scroll)
	lines=VBoxContainer.new()
	lines.custom_minimum_size.x=540
	lines.add_theme_constant_override("separation",6)
	scroll.add_child(lines)

func item(t,cb,on=false,tip=""):
	button(0,0,540,t,cb,on)
	var btn=ui.get_child(-1)
	btn.custom_minimum_size=Vector2(540,40)
	btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
	btn.text="   "+t
	btn.tooltip_text=wrap_tip(tip if tip else t)
	ui.remove_child(btn)
	lines.add_child(btn)

func info(t):
	label(0,0,540,t,17,RED,true)
	var node=ui.get_child(-1)
	node.custom_minimum_size.x=540
	ui.remove_child(node)
	lines.add_child(node)

const MC=preload("res://multiclass.gd")
var current_class=-1
var class_menu=false
var ability_swap=-1
var last_valid={}

func track():
	return h.extra.get(current_class,h)

func class_label(p):
	return R.CLASSES[p.kind]+" "+str(p.level)

func class_list(hero):
	var names=[]
	for p in MC.tracks(hero): names.append(class_label(p))
	return " / ".join(names)

func switch_class(c):
	current_class=c
	go(3,sub)

func open_classes():
	action_mode=false
	class_menu=true
	pending=-1
	notice=""
	refresh()

func add_class(c):
	if not R.can_advance(h): return
	var reason=R.add_class(h,c)
	if reason:
		notice=reason
		refresh()
		return
	switch_class(c)
	commit("Added "+class_label(track()))

func remove_class(c):
	if pending!=c:
		pending=c
		notice="Select Remove again to drop "+class_label(h.extra[c])+"."
		refresh()
		return
	var msg=R.resize(h,c,0)
	if not msg: current_class=-1
	commit(msg)

func classes_page():
	caption(727,212,"Total level %d of 20    /    %s" % [MC.total(h),MC.dice(h)])
	list_begin(254,646)
	for p in MC.tracks(h):
		item(class_label(p)+("     •     Starting class" if p.kind==h.kind else "")+"     /     Edit",switch_class.bind(p.kind),track().kind==p.kind)
	if not R.can_advance(h):
		info("Earn more XP in combat to add a class." if MC.total(h)<20 else "Level 20 reached.")
	else: info("Add a class    /    Required ability scores")
	for c in range(12):
		if MC.lv(h,c): continue
		var reason=MC.req(h,c)
		var result="Needs "+reason if reason else "Add level 1"
		if MC.total(h)>=20: result="At level cap"
		if R.can_advance(h):
			item(R.CLASSES[c]+"     /     "+MC.requirement(c)+"     •     "+result,add_class.bind(c))
		else: info(R.CLASSES[c]+"     /     "+MC.requirement(c))
	button(727,663,273,"Adjust abilities",go.bind(0,1))
	button(1012,663,280,"Back",go.bind(3,sub))

func change_level(n):
	var p=track()
	if not R.can_advance(h) or n!=p.level+1: return
	var reason=R.resize(h,p.kind,n)
	commit(reason if reason else class_list(h))

func swap_base(i):
	if ability_swap<0:
		ability_swap=i
		notice="Select another ability to exchange their base scores."
		refresh()
		return
	var old=h.base[i]
	h.base[i]=h.base[ability_swap]
	h.base[ability_swap]=old
	ability_swap=-1
	R.refresh(h)
	commit()

func abilities():
	caption(727,223,"Swap any two base scores    /    Origin and feats stay fixed")
	for i in range(6):
		var y=269+49*i
		button(727,y,247,R.AB[i]+"    "+str(h.base[i]),swap_base.bind(i),ability_swap==i)
		label(990,y+5,301,"Origin +%d    Other +%d    = %d"%[R.base_score(h,i)-h.base[i],R.score(h,i)-R.base_score(h,i),R.score(h,i)],17,INK,true)
	caption(727,584,"Level %d    /    %s    /    %d HP"%[MC.total(h),MC.dice(h),R.hp(h)])
	button(727,657,565,"Manage classes",open_classes_from_identity)

func open_classes_from_identity():
	go(3)
	open_classes()


func level_page():
	var n=MC.total(h)
	label(727,212,565,R.CLASSES[track().kind]+"    /    Level "+str(track().level),27,RED)
	button(1038,207,254,"Multiclass   /   %d of 20"%MC.total(h),open_classes,true)
	caption(727,258,DB.SUBS[track().kind] if track().level>=3 else DB.SUBS[track().kind]+" unlocks at level 3")
	label(727,301,565,"%d XP"%h.xp+("    /    Level cap" if n==20 else "    /    %d for level %d"%[R.XP[n],n+1]),25)
	var bar=ProgressBar.new()
	bar.position=Vector2(727,350)
	bar.size=Vector2(564,10)
	bar.show_percentage=false
	for key in ["background","fill"]:
		var paint=StyleBoxFlat.new()
		paint.bg_color=INK if key=="fill" else Color("d8c7a5")
		bar.add_theme_stylebox_override(key,paint)
	bar.max_value=1 if n==20 else R.XP[n]-R.XP[n-1]
	bar.value=1 if n==20 else h.xp-R.XP[n-1]
	ui.add_child(bar)
	if R.can_advance(h):
		button(727,388,324,"Advance "+R.CLASSES[track().kind]+" to "+str(track().level+1),change_level.bind(track().level+1),true)
		button(1063,388,229,"Other class",open_classes)
	elif n<20: label(727,384,565,"Win encounters with the active party to earn XP.",19)
	else: label(727,384,565,"You have reached level 20.",19)
	caption(727,451,"Proficiency %+d     /     %s" % [A.pb(h),MC.slots_text(h)])
	list_begin(492,720)
	info(MC.dice(h)+"    /    "+A.row(track())["Class Features"])
	for field in A.row(track()):
		if field.is_valid_int() or field in ["Level","Class Features","Proficiency Bonus"]: continue
		info(field+"    "+A.row(track())[field])
	if track().kind==6: info("Lay On Hands    %d HP" % (track().level*5))
	if track().kind==1: info("Bardic Inspiration    %d uses" % maxi(1,R.mod(h,5)))
	if track().kind==4: info("Second Wind    1d10 + %d HP" % track().level)
	info("Attacks per Attack action    %d" % MC.attacks(h))
	if track().kind==11: info("Arcane Recovery    %d slot levels" % ceili(track().level/2.0))
	if track().kind==8: info("Expertise    "+", ".join(R.expert(h).map(func(i):return R.SK[i])))
	if h.race==5: info("Breath weapon    %dd10    /    DC %d" % [1+int(MC.total(h)>=5)+int(MC.total(h)>=11)+int(MC.total(h)>=17),8+R.mod(h,2)+A.pb(h)])
	if h.race==0: info("Dwarven Toughness    +%d HP" % MC.total(h))
	var adv=MC.lv(h,0)>=7 or MC.lv(h,4)>=3
	info("Initiative    %+d" % (R.mod(h,1)+(A.pb(h) if "Alert" in h.all_feats else 0))+("    /    Advantage" if adv else ""))
	if track().kind==4 and track().level>=3: info("Critical hit    /    "+("18–20" if track().level>=15 else "19–20"))
	if track().kind==10 and "Thirsting Blade" in track().choices.values(): info("Pact weapon attacks    "+str(MC.attacks(h,true)))
	if track().kind==6 and track().level>=6: info("Aura of Protection    +%d to saves"%maxi(1,R.mod(h,5)))
	if track().kind==9 and track().level>=3: info("Draconic Resilience    +%d HP"%track().level)
	if track().kind==7: info("Hunter’s Mark    "+("1d10" if track().level==20 else "1d6"))
	if track().kind in [2,3] and track().level>=7:
		var choice=track().choices.get("Blessed Strikes",track().choices.get("Elemental Fury",""))
		info(choice+"    /    "+("%+d cantrip damage"%R.mod(h,4) if choice=="Potent Spellcasting" else ("2d8" if track().level>=(14 if track().kind==2 else 15) else "1d8")))
	info("Speed    %d feet"%speed())
	for entry in derived_traits(): info(entry)

func open_feature(j):
	viewed=j
	refresh()

func features():
	var data=DB.FEATURES[track().kind]
	if viewed>=0:
		var f=data[viewed]
		read_page(f[1],("Level %d    /    " % f[0])+(DB.SUBS[track().kind] if f[3] else R.CLASSES[track().kind])+"\n\n"+f[2])
		button(727,666,565,"Back to features",go.bind(3,1,leaf))
		return
	row(211,["Class","Subclass","Species"],2,leaf)
	if leaf==2:
		if h.race<0:
			button(727,340,565,"Choose species",go.bind(0,0,1))
			return
		list_begin(270)
		info(DB.SPECIES[R.SPECIES[h.race]])
		return
	if leaf==1:
		label(727,268,565,DB.SUBS[track().kind],25,RED)
		if track().level<3:
			label(727,332,545,"This subclass unlocks when you earn level 3 in this class.",20)
			button(727,465,565,"View progress",go.bind(3))
			return
	else:
		caption(727,271,"Level %d    /    %s    /    Proficiency %+d" % [track().level,R.CLASSES[track().kind],A.pb(h)])
	list_begin(316)
	for j in range(data.size()-1,-1,-1):
		var f=data[j]
		if int(f[3])!=leaf or f[0]>track().level: continue
		item("%02d     /     %s" % [f[0],f[1]],open_feature.bind(j),f[0]==track().level)

func choose_menu(key,value=""):
	menu_key=key
	candidate=value
	refresh()

func point_names(points):
	if not points: return ""
	if points.size()==2 and points[0]==points[1]: return R.AB[points[0]]+" +2"
	return "   /   ".join(points.map(func(i): return R.AB[i]+" +1"))

func feat_info(name):
	if name=="Blessed Warrior": return "Prepare two Cleric cantrips using Charisma."
	if name=="Druidic Warrior": return "Prepare two Druid cantrips using Wisdom."
	return DB.FEATS[A.feat_key(name)]

func set_feat(points):
	track().picks[menu_key]={"name":candidate,"points":points}
	R.refresh(h)
	var chosen=candidate
	reset_page()
	commit(chosen+" selected")

func feats():
	var details=track().advancement
	if not menu_key:
		caption(727,222,"Origin, fighting styles and advancement")
		list_begin(265)
		if track().kind==h.kind: item("Background    /    "+h.feats[0],choose_menu.bind("Background",h.feats[0]))
		for key in details:
			var f=details[key]
			var text=key+"    /    "+f.name
			if f.name==A.ASI: text=key+"    /    "+point_names(f.points)
			item(text,choose_menu.bind(key),false,feat_info(f.name).left(230))
		if track().level<4: info("More feats become available at level 4.")
		return
	if not candidate:
		caption(727,218,menu_key+"    /    Select a feat to review")
		list_begin(261,649)
		for name in details[menu_key].menu:
			item(name,choose_menu.bind(menu_key,name),details[menu_key].name==name)
		button(727,668,565,"Back to feats",choose_menu.bind(""))
		return
	if menu_key=="Background":
		read_page(candidate,feat_info(candidate))
		button(727,667,265,"Back to feats",choose_menu.bind(""))
		button(1002,667,290,"Change background",go.bind(0,0,3))
		return
	var choices=A.increments(candidate,details[menu_key].before,A.PRIORITY[track().kind])
	read_page(candidate,feat_info(candidate))
	ui.get_child(-1).size.y=192
	caption(727,463,"Apply this feat" if not choices[0] else "Choose the ability increase to apply")
	list_begin(500,652)
	for points in choices:
		item(point_names(points) if points else "Take "+candidate,set_feat.bind(points))
	button(727,668,565,"Back to choices",choose_menu.bind(menu_key))

func choose_option(name):
	track().choices[menu_key]=name
	R.refresh(h)
	reset_page()
	commit(name+" selected")

func options_page():
	if menu_key=="form" and R.form(h):
		read_page(h.effects["Wild Shape"],R.form(h).text)
		button(727,666,565,"Back",go.bind(3,3))
		return
	if not menu_key:
		caption(727,220,"Class and species choices")
		list_begin(265)
		for key in track().choices:
			item(key+"    /    "+track().choices[key],choose_menu.bind(key))
		if track().choices.is_empty(): info("No additional choices at this level. See Features for your active abilities.")
		return
	if candidate:
		var body=DB.OPTIONS[A.INV].get(candidate.get_slice(" • ",0),DB.OPTIONS[A.META].get(candidate,""))
		if menu_key in ["Draconic Ancestry","Giant Ancestry","Gnomish Lineage","Elven Lineage","Fiendish Legacy"]:
			body=DB.SPECIES[R.SPECIES[h.race]]
		if candidate in A.Beasts.FORMS: body=A.Beasts.FORMS[candidate].text
		if candidate in DB.WEAPONS:
			var w=DB.WEAPONS[candidate]
			body=w[2]+"    /    "+w[0]+"\n\n"+DB.MASTERY[w[2]]
		if not body:
			for f in DB.FEATURES[track().kind]:
				if candidate in f[2]: body=f[2]
		if menu_key=="Fiendish Resilience": body="You have Resistance to "+candidate+" damage until you change this selection after a Short or Long Rest."
		if menu_key.begins_with("Instrument") or menu_key in ["Gaming set","Monk tool"]: body="Gain proficiency with "+candidate+". You can review all tool proficiencies under Character → Training."
		if not body: body="This choice changes your granted spells."
		read_page(candidate,body)
		button(727,666,220,"Back",choose_menu.bind(menu_key))
		button(957,666,335,"Select",choose_option.bind(candidate),true)
		return
	caption(727,215,menu_key+"    /    Eligible choices")
	list_begin(259,652)
	for opt in A.option_menu(track(),menu_key):
		item(opt,choose_menu.bind(menu_key,opt),track().choices[menu_key]==opt)
	button(727,666,565,"Back",choose_menu.bind(""))

func filter_spells(n):
	tier_filter=n
	refresh()

func tiers(entries,y):
	var levels=[-1]
	for n in range(10):
		if n in entries: levels.append(n)
	if tier_filter not in levels: tier_filter=-1
	var w=570.0/levels.size()
	for j in range(levels.size()):
		var i=levels[j]
		button(727+j*w,y,w-4,"All" if i<0 else ("C" if i==0 else str(i)),filter_spells.bind(i),i==tier_filter)

func spell_detail():
	var e=track().magic[viewed]
	var options=M.choices(track(),viewed)
	if picking and not preview:
		caption(727,214,"Replace "+e.spell+"    /    C = cantrip")
		tiers(options.map(func(n):return M.tier(n)),251)
		list_begin(305,650)
		var current=M.names(track())
		for name in options:
			var n=M.tier(name)
			if tier_filter>=0 and n!=tier_filter: continue
			var suffix="    •    in book" if name in current else ""
			item(("C" if not n else str(n))+"    /    "+name+suffix,inspect_entry.bind(viewed,true,0,name))
		button(727,666,565,"Cancel",inspect_entry.bind(viewed))
		return
	var spell=preview if preview else e.spell
	var detail=DB.SPELLS[spell]
	if not preview:
		var note=e.source+"    /    "+spell_effects(e)
		if e.source=="Always prepared" and spell=="Hunter’s Mark": note+="    /    "+A.row(track())["Favored Enemy"]+" free casts"
		if e.source=="Magic Initiate" and e.level: note+="    /    One free cast per Long Rest"
		if e.source=="Mystic Arcanum": note+="    /    Once per Long Rest"
		if e.source=="Forest Gnome" and e.level: note+="    /    %d free casts" % A.pb(h)
		detail=note+"\n\n"+detail
	read_page(spell,detail)
	if preview:
		button(727,666,165,"Back",inspect_entry.bind(viewed,true))
		button(902,666,390,"Replace "+e.spell,apply_spell,true)
	else:
		button(727,666,160,"Back",go.bind(3,4))
		button(900,666,168,"Adventures",brief,true)
		if options.size(): button(1080,666,212,"Change spell",inspect_entry.bind(viewed,true))
		else: caption(1080,673,"Granted",210)

func spell_library():
	var replaceable={}
	for i in range(track().magic.size()):
		for spell in M.choices(track(),i):
			if not replaceable.has(spell): replaceable[spell]=[]
			replaceable[spell].append(i)
	if candidate:
		if menu_key=="target":
			label(727,218,565,candidate,23,RED)
			caption(727,264,"Which spell should it replace?")
			list_begin(306,650)
			for index in replaceable.get(candidate,[]):
				var e=track().magic[index]
				item(e.spell+"    /    "+e.source,confirm_replacement.bind(index))
			button(727,666,565,"Back to description",choose_menu.bind("",candidate))
		else:
			read_page(candidate,DB.SPELLS[candidate])
			button(727,666,235,"Back to spells",choose_menu.bind(""))
			button(972,666,320,"Choose what to replace",choose_menu.bind("target",candidate),true)
		return
	button(727,209,270,"My spells",go.bind(3,4))
	button(1007,209,285,"Available swaps",go.bind(3,4,1),true)
	caption(727,267,"Choose a replacement    /    C = cantrip")
	var spells=replaceable.keys()
	spells.sort()
	tiers(spells.map(func(n):return M.tier(n)),303)
	list_begin(356)
	if not spells: info("All spells in this build are fixed grants.")
	for n in range(10):
		if tier_filter>=0 and tier_filter!=n: continue
		for spell in spells:
			if M.tier(spell)!=n: continue
			var source="    •    in book" if spell in M.names(track()) else ""
			item(("C" if n==0 else str(n))+"    /    "+spell+source,choose_menu.bind("",spell))

func confirm_replacement(index):
	viewed=index
	preview=candidate
	apply_spell()



func spell_page():
	if cast_index>=0:
		payment_page()
		return
	if viewed>=0:
		spell_detail()
		return
	if not track().magic:
		label(727,258,565,"No spells granted by this build.",22)
		button(727,350,565,"Review feats",go.bind(3,2))
		return
	if leaf==1:
		spell_library()
		return
	button(727,209,270,"My spells",go.bind(3,4),true)
	button(1007,209,285,"Available swaps",go.bind(3,4,1))
	var ability=M.ABILITY[track().kind]
	if ability<0:
		ability=3
		for i in [4,5]:
			if R.mod(h,i)>R.mod(h,ability): ability=i
	var bonus=R.mod(h,ability)+A.pb(h)
	var innate=int(track().kind==9 and "Innate Sorcery" in h.effects)
	caption(727,260,"%s    /    Spell attack %+d    /    Save DC %d" % [R.AB[ability],bonus,8+bonus+innate])
	label(727,293,565,MC.slots_text(h),18)
	tiers(track().magic.map(func(e):return e.level),335)
	list_begin(386)
	for n in range(10):
		if tier_filter>=0 and tier_filter!=n: continue
		for i in range(track().magic.size()):
			var e=track().magic[i]
			if e.level==n:
				item(("C" if n==0 else str(n))+"    /    "+e.spell+"    •    "+e.source,inspect_entry.bind(i))

func class_page():
	if class_menu:
		classes_page()
		return
	if action_mode:
		action_page()
		return
	match sub:
		0: level_page()
		1: features()
		2: feats()
		3: options_page()
		4: spell_page()


const Tips=preload("res://tips.gd")
var lib=preload("res://library.gd").new()
var reading=false
var search_input

func read_srd(n=-1):
	if not lib.open():
		notice="Could not open the SRD archive."
		refresh()
		return
	reading=true
	lib.index_mode=false
	if n>=0:
		lib.page=clampi(n,0,363)
		if not lib.zoom and lib.page==363: lib.page=362
	refresh()

func exit_srd():
	reading=false
	refresh()

func search_book(term):
	lib.find_pages(term)
	read_srd(lib.page)

func next_match(step):
	if search_input.text.strip_edges()!=lib.query:
		search_book(search_input.text)
	elif lib.matches.size():
		lib.hit=posmod(lib.hit+step,lib.matches.size())
		read_srd(lib.matches[lib.hit])

func resize_book():
	lib.zoom=not lib.zoom
	read_srd(lib.page)

func contents(n):
	lib.index_mode=true
	lib.index_start=clampi(n,0,((lib.toc.size()-1)/24)*24)
	refresh()

func reader():
	button(48,36,133,"Back to party",exit_srd,true)
	button(189,36,103,"Contents",contents.bind(0))
	search_input=LineEdit.new()
	search_input.position=Vector2(304,36)
	search_input.size=Vector2(302,39)
	search_input.placeholder_text="Search text or page number"
	search_input.text=lib.query
	search_input.text_submitted.connect(search_book)
	ui.add_child(search_input)
	button(614,36,85,"Find",next_match.bind(1))
	var status="SRD 5.2.1"
	if lib.query: status="%d of %d hits" % [lib.hit+1 if lib.matches.size() else 0,lib.matches.size()]
	caption(715,44,status,178)
	button(876,36,100,"Prior hit",next_match.bind(-1))
	button(984,36,100,"Next hit",next_match.bind(1))
	button(1092,36,216,"Original PDF",lib.pdf)
	if lib.index_mode:
		for j in range(24):
			var i=lib.index_start+j
			if i>=lib.toc.size(): break
			var item=lib.toc[i]
			button(64+(j/12)*660,105+(j%12)*53,567,"%d    /    %s" % [int(item[2]),item[1]],read_srd.bind(int(item[2])-1),item[0]<=2)
		button(68,760,175,"Previous",contents.bind(lib.index_start-24))
		caption(279,768,"Contents    /    %d of %d" % [lib.index_start/24+1,ceili(lib.toc.size()/24.0)],330)
		button(1100,760,190,"Next",contents.bind(lib.index_start+24))
		return
	var step=1 if lib.zoom else 2
	for j in range(step):
		var picture=TextureRect.new()
		picture.texture=lib.picture(lib.page+j)
		picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if lib.zoom:
			var scroll=ScrollContainer.new()
			scroll.position=Vector2(65,92)
			scroll.size=Vector2(1230,650)
			picture.custom_minimum_size=Vector2(1188,1566)
			scroll.add_child(picture)
			ui.add_child(scroll)
		else:
			picture.position=Vector2(95+658*j,92)
			picture.size=Vector2(513,650)
			ui.add_child(picture)
	button(68,760,160,"Previous",read_srd.bind(maxi(0,lib.page-step)))
	caption(258,769,"SRD 5.2.1    /    Page %d of 364" % (lib.page+1),350)
	button(730,760,192,"Two pages" if lib.zoom else "Zoom in",resize_book)
	button(1100,760,190,"Next",read_srd.bind(lib.page+step))





func wrap_tip(text):
	var out=""
	var width=0
	for word in text.split(" "):
		if width+word.length()>54:
			out+="\n"
			width=0
		out+=word+" "
		width+=word.length()+1
		if "\n" in word: width=word.get_slice("\n",1).length()
	return out
const Act=preload("res://actions.gd")
var action_mode=false
var action_tab=0
var cast_index=-1

func open_actions(index=0):
	if menu_key=="form": menu_key=""
	action_mode=true
	class_menu=false
	action_tab=index
	notice=""
	refresh()

func use_resource(key):
	commit(Act.use(h,key))

func undo_resource(key):
	Act.refund(h,key)
	h.effects.erase(key)
	commit("Returned one use of "+key)

func convert(key,to):
	commit("Converted "+key+" to "+to if Act.convert(h,key,to) else "Cannot make this exchange.")

func recover(key,n):
	commit("Recovered a level %d slot"%n if Act.recover(h,key,n) else "No eligible slot.")

func do_rest(long_rest):
	if menu_key=="form": menu_key=""
	Act.rest(h,long_rest)
	action_tab=2 if not long_rest else 0
	commit("Long rest completed." if long_rest else "Short rest completed.")

func end_effect(key):
	if key=="Wild Shape" and menu_key=="form": menu_key=""
	Act.end_effect(h,key)
	commit("Ended "+key)

func action_page():
	if miracle:
		intervention_page()
		return
	for i in range(4):
		button(727+i*142,207,136,["Resources","Exchange","Rest","Defense"][i],open_actions.bind([0,1,2,4][i]),action_tab==[0,1,2,4][i])
	list_begin(264,654)
	var pools=Act.limits(h)
	if action_tab==0:
		info("Resources are spent automatically when you act.")
		for key in pools:
			info("%d / %d    %s"%[Act.left(h,key),pools[key][0],key])
		if not pools: info("No limited-use pools at this level.")
	elif action_tab==1:
		info("Spend a spell slot or turn class resources into slots.")
		for key in pools:
			if not key.begins_with("Spell slot ") and key!=Act.PACT: continue
			if not Act.left(h,key): continue
			if MC.lv(h,9)>=2: item(key+"   →   Sorcery Points",convert.bind(key,Act.SP))
			if MC.lv(h,1)>=5: item(key+"   →   Inspiration",convert.bind(key,"Bardic Inspiration"))
			if MC.lv(h,3)>=5: item(key+"   →   Wild Shape",convert.bind(key,"Wild Shape"))
		for n in range(1,6):
			if MC.lv(h,9)>=Act.START[n]:
				item("%d Sorcery Points   →   Level %d slot"%[Act.COST[n],n],convert.bind(Act.SP,Act.slot(n)))
		if MC.lv(h,3)>=5: item("Wild Resurgence   →   Level 1 slot",convert.bind("Wild Resurgence",Act.slot(1)))
		if MC.lv(h,3)==20:
			for n in range(1,5): item("%d Wild Shape   →   Level %d slot"%[n,2*n],convert.bind("Nature Magician",Act.slot(n*2)))
		if lines.get_child_count()==1: info("No exchanges available for this build.")
	elif action_tab==4:
		info("HP %d / %d    •    Temporary HP %d"%[Act.health(h),R.hp(h),h.get("temp",0)])
		if health_forms(): info("Unarmored Defense    /    Select one calculation")
		if health_forms():
			for method in R.unarmored(h):
				item(method+"    /    Base AC "+str(R.unarmored(h)[method]),set_defense.bind(method),h.get("ac_method","")==method)
			item("Use best available AC",set_defense.bind(""))
	else:
		item("Complete a Short Rest",do_rest.bind(false))
		item("Complete a Long Rest",do_rest.bind(true))
		if h.get("resting",false):
			var dice=Act.hit_dice(h)
			for d in dice:
				var left=dice[d]-h.get("used_dice",{}).get(d,0)
				if left>0: item("Spend a d%d Hit Die    /    %d left"%[d,left],use_hit_die.bind(d))
		for key in h.get("recovery",{}):
			info(key+"   /   %d slot levels remaining"%h.recovery[key])
			for n in range(1,mini(6,h.recovery[key]+1)):
				if h.spent.get(Act.slot(n),0): item("Recover level %d slot"%n,recover.bind(key,n))
		info("A Long Rest restores daily pools and removes temporary slots.")
	button(727,668,565,"Back to class",go.bind(3,sub))

func payment_page():
	var e=track().magic[cast_index]
	label(727,214,565,e.spell,24,RED)
	list_begin(273,648)
	var opts=Act.cast_menu(h,e)
	if e.spell in Act.HEALING:
		info("Select healing targets or leave empty to track only.")
		for i in range(heroes.size()):
			var target=heroes[i]
			if i==selected or target.active:
				item(display(target)+"    /    %d of %d HP"%[Act.health(target),R.hp(target)],toggle_target.bind(i),i in targets)
		info("Choose a casting method")
	if not opts:
		info("No available casts. Check spell preparation, uses, Rage and Wild Shape.")
	for title in opts: item(title,finish_cast.bind(opts[title]))
	button(727,666,565,"Cancel",start_cast.bind(-1))

func start_cast(index):
	targets=[]
	cast_index=index
	refresh()

func finish_cast(payment):
	var entry=track().magic[cast_index]
	var result=Act.healing(h,track().kind,entry,payment,targets.map(func(i):return heroes[i])) if entry.spell in Act.HEALING else Act.cast(h,entry,payment)
	targets=[]
	cast_index=-1
	commit(result)




func initiative():
	Act.begin(h)
	var roll=randi_range(1,20)
	if MC.lv(h,4)>=3 or MC.lv(h,0)>=7: roll=maxi(roll,randi_range(1,20))
	commit("Initiative    "+str(roll+R.mod(h,1)+(A.pb(h) if "Alert" in h.all_feats else 0)))

func next_turn():
	for key in ["Cunning Strike","Reckless Attack","Free Metamagic","Tactical Master"]: h.effects.erase(key)
	commit("New turn")

func use_technique(key):
	commit(Act.technique(h,key))

func health_forms():
	return h.armor<0 and R.unarmored(h).size()>1

func set_defense(method):
	h.ac_method=method
	commit()

func adjust_hp(amount):
	commit(Act.hurt(h,-amount) if amount<0 else "Regained %d HP."%Act.heal(h,amount))

func lay_hands(amount):
	if not Act.spend(h,"Lay On Hands",amount): commit("Not enough healing points.")
	else: adjust_hp(amount)

func use_hit_die(d):
	if not h.has("used_dice"): h.used_dice={}
	if Act.health(h)>=R.hp(h):
		commit("Already at maximum HP.")
		return
	h.used_dice[d]=h.used_dice.get(d,0)+1
	adjust_hp(maxi(0,randi_range(1,d)+R.mod(h,2)))
func show_form():
	go(3,3)
	current_class=3
	menu_key="form"
	refresh()

func speed(): return R.speed(h)

func spell_effects(e):
	var p=track()
	var l=MC.total(h)
	var n=1+int(l>=5)+int(l>=11)+int(l>=17)
	var desc=DB.SPELLS[e.spell]
	var mods=[]
	var ability=MC.ability(h,p.kind)
	var bonus=A.pb(h)+R.mod(h,ability)
	var innate="Innate Sorcery" in h.effects and p.kind==9 and e.source in ["Class","Prepared","Always prepared"]
	mods.append("Attack %+d   DC %d"%[bonus,8+bonus+int(innate)])
	if innate: mods.append("Advantage on spell attacks")
	if e.spell=="Eldritch Blast": mods.append("%d beams, 1d10 each"%n)
	elif e.spell=="True Strike" and n>1: mods.append("+%dd6 Radiant"%(n-1))
	elif e.spell=="Shillelagh": mods.append(["1d8","1d10","1d12","2d6"][n-1])
	elif e.spell=="Spare the Dying": mods.append("%d feet"%(15*(1<<(n-1))))
	elif "Cantrip Upgrade. The damage increases by 1d" in desc:
		mods.append("%dd%s"%[n,desc.get_slice("The damage increases by 1d",1).get_slice(" ",0)])
	if "Agonizing Blast • "+e.spell in p.choices.values(): mods.append("%+d damage"%R.mod(h,5))
	if "Repelling Blast • "+e.spell in p.choices.values(): mods.append("Push up to 10 feet")
	if "Eldritch Spear • "+e.spell in p.choices.values(): mods.append("+%d feet range"%(30*p.level))
	if e.source=="Class" and "Potent Spellcasting" in p.choices.values(): mods.append("%+d cantrip damage"%R.mod(h,4))
	if p.kind==11 and p.level>=10 and "Evocation" in desc.get_slice("\n",0): mods.append("%+d to one damage roll"%R.mod(h,3))
	if p.kind==9 and p.level>=6 and p.choices.get("Elemental Affinity","Fire") in desc: mods.append("%+d to one matching damage roll"%R.mod(h,5))
	if e.spell=="Hunter’s Mark" and MC.lv(h,7)==20: mods.append("1d10 per hit")
	if e.spell=="Divine Smite" and MC.lv(h,6)>=15: mods.append("Smite of Protection")
	return "    •    ".join(mods)

func derived_traits():
	var p=track()
	var l=p.level
	var out=[]
	var dc=8+A.pb(h)+R.mod(h,MC.ability(h,p.kind))
	match p.kind:
		0:
			if "Rage" in h.effects:
				out.append("Rage    /    Physical resistance, no casting or concentration")
				if l>=3 and "Reckless Attack" in h.effects: out.append("Frenzy    /    +%dd6 on the first Strength hit"%int(A.row(p)["Rage Damage"]))
				if l>=6: out.append("Immune to Charmed and Frightened")
			if l>=9: out.append("Brutal Strike    /    %dd10"%(2 if l>=17 else 1))
			if l>=18: out.append("Minimum Strength check or save    %d"%R.score(h,0))
		1:
			if l>=2: out.append("Jack of All Trades    +%d on untrained skills"%(A.pb(h)/2))
		2:
			if l>=3: out.append("Disciple of Life    +2 plus spell slot level to healing")
			if l>=5: out.append("Sear Undead    %dd8 Radiant"%maxi(1,R.mod(h,4)))
			if l>=17: out.append("Supreme Healing    /    Maximum healing dice with slots")
		3:
			if l>=2: out.append("Wild Shape    /    CR "+("1/4" if l<4 else ("1/2" if l<8 else "1"))+"   •   %d temporary HP"%l)
			if l>=10: out.append("Nature’s Ward    /    "+{"Arid":"Fire","Polar":"Cold","Temperate":"Lightning","Tropical":"Poison"}[p.choices["Circle land"]]+" resistance")
		4:
			if l>=9: out.append("Indomitable    /    +%d on the reroll"%l)
			if l>=18: out.append("Survivor    /    +%d HP while Bloodied"%(5+R.mod(h,2)))
		5:
			out.append("Unarmed strike    /    %s %+d"%[A.row(p)["Martial Arts"] if R.martial_arts(h) else "1",maxi(R.mod(h,0),R.mod(h,1)) if R.martial_arts(h) else R.mod(h,0)])
			if l>=2: out.append("Focus DC    %d"%(8+A.pb(h)+R.mod(h,4)))
			if l>=3: out.append("Deflect    1d10 + %d damage"%(l+R.mod(h,1)))
			if l>=4: out.append("Slow Fall    /    Reduce by %d"%(5*l))
		6:
			if l>=6: out.append("Aura radius    %d feet"%(30 if l>=18 else 10))
			if l>=10: out.append("Aura of Courage    /    Frightened immunity")
			if "Holy Nimbus" in h.effects: out.append("Holy Nimbus   /   %d Radiant"%(A.pb(h)+R.mod(h,5)))
		7:
			if l>=6 and (h.armor<0 or R.rank(R.ITEMS[h.armor])!=3): out.append("Climb and Swim    %d feet"%speed())
			if l>=13: out.append("Damage cannot end Hunter’s Mark concentration")
			if l>=17: out.append("Advantage on attacks against the marked target")
			if l>=18: out.append("Blindsight    30 feet")
		8:
			if l>=5: out.append("Cunning Strike    /    DC %d    /    %dd6 remaining"%[8+A.pb(h)+R.mod(h,1),Act.sneak(h)])
			if l>=7: out.append("Reliable Talent    /    Minimum trained die roll 10")
			if l>=17: out.append("Thief’s Reflexes    /    Second turn at initiative −10")
		9:
			if l>=6: out.append("Resistance    /    "+p.choices["Elemental Affinity"])
			if "Innate Sorcery" in h.effects: out.append("Innate Sorcery    /    +1 spell DC and attack Advantage")
		10:
			if l>=3: out.append("Dark One’s Blessing    %d temporary HP"%maxi(1,l+R.mod(h,5)))
			if l>=10: out.append("Resistance    /    "+p.choices["Fiendish Resilience"])
		11:
			if l>=6: out.append("Sculpt Spells    /    Protect 1 + spell level creatures")
			if l>=10: out.append("Empowered Evocation    %+d to one damage roll"%R.mod(h,3))
	if M.ABILITY[p.kind]>=0: out.append("Class spell save DC    %d"%(dc+int(p.kind==9 and "Innate Sorcery" in h.effects)))
	return out


var targets=[]
var miracle=""

func toggle_target(i):
	var name=track().magic[cast_index].spell
	var cap=6 if name.begins_with("Mass ") else (5 if name=="Prayer of Healing" else 1)
	if i in targets: targets.erase(i)
	elif cap==1: targets=[i]
	elif targets.size()<cap: targets.append(i)
	refresh()

func roll_test(i,is_save):
	commit(Act.check(h,i,is_save))

func show_miracles(name):
	miracle=name
	refresh()

func invoke():
	var note=Act.intervention(h,miracle)
	miracle=""
	commit(note)

func intervention_page():
	if miracle=="list":
		caption(727,215,"Divine Intervention   /   Choose a spell")
		list_begin(265,652)
		for n in range(6):
			for spell in DB.LISTS.Cleric[n]:
				if "Casting Time: Reaction" not in DB.SPELLS[spell]: item(str(n)+"    /    "+spell,show_miracles.bind(spell))
		if MC.lv(h,2)==20: item("Wish",show_miracles.bind("Wish"))
		button(727,669,565,"Back",show_miracles.bind(""))
	else:
		read_page(miracle,DB.SPELLS[miracle])
		button(727,669,270,"Back",show_miracles.bind("list"))
		button(1011,669,280,"Invoke",invoke,true)


const Battle=preload("res://battle.gd")
var fight=Battle.new()
var campaign=preload("res://campaign.gd").new()
var briefing=false
var combat_tab=0
var intent={}
var moving={}
var retreating=false
var lead_id=-1
var quest_log=false
var gm=preload("res://local_gm.gd").new()
var gm_proposal=-1
var gm_message=""
var revision=0
var asking=false

func ask_gm():
	asking=true
	gm_message=""
	gm_proposal=-1
	quest_log=false
	refresh()

func submit_intent(text):
	if gm.busy or not text.strip_edges(): return
	var actions={}
	for i in campaign.room().actions.size():
		if campaign.available(i): actions[i]=campaign.room().actions[i].label
	gm_message="Consulting the local GM…"
	gm_proposal=-1
	refresh()
	var request_id=revision
	var proposed=await gm.suggest(text,campaign.room().name,actions)
	if revision!=request_id: return
	gm_proposal=proposed
	gm_message="Select Confirm to take this action."
	if proposed==-2: gm_message="The local model is offline. Use Choices to continue."
	elif proposed<0: gm_message="No matching action. Rephrase or choose from Choices."
	refresh()

func gm_panel():
	var entry=LineEdit.new()
	entry.position=Vector2(727,183)
	entry.size=Vector2(565,48)
	entry.placeholder_text="Describe what you want to do"
	entry.max_length=400
	entry.add_theme_font_size_override("font_size",18)
	entry.text_submitted.connect(submit_intent)
	ui.add_child(entry)
	button(727,255,565,"Ask local GM",func():submit_intent(entry.text))
	label(727,340,556,gm_message,20,RED)
	if gm_proposal>=0:
		label(727,421,560,campaign.room().actions[gm_proposal].label,21)
		button(727,530,565,"Confirm",adventure_action.bind(gm_proposal),true)
	label(727,610,558,"Optional local model on port 18081. It can suggest available choices. You confirm each action before the rules engine resolves it.",18)

func show_choices():
	asking=false
	quest_log=false
	refresh()

func brief():
	asking=false
	briefing=true
	campaign.discover()
	notice=""
	quest_log=false
	refresh()

func book_return():
	briefing=false
	go(2)

func camp():
	asking=false
	for p in heroes:
		if p.active: Act.rest(p,true)
	notice="The party completes a Long Rest."
	store_party()
	refresh()

func leader():
	if lead_id<0 or lead_id>=heroes.size() or not heroes[lead_id].active:
		lead_id=heroes.find_custom(func(p):return p.active)
	return heroes[lead_id] if lead_id>=0 else {}

func next_lead():
	asking=false
	for i in range(1,heroes.size()+1):
		var k=(lead_id+i)%heroes.size()
		if heroes[k].active:
			lead_id=k
			break
	refresh()

func open_modules():
	campaign.current=""
	brief()

func play_module(key):
	if not leader():
		notice="Complete a character and choose Join party first."
		refresh()
		return
	campaign.start(key)
	notice=""
	quest_log=false
	store_party()
	refresh()

func module_folder():
	OS.shell_open(ProjectSettings.globalize_path("user://modules"))

func adventure_action(i):
	asking=false
	if not leader() or not campaign.available(i): return
	var a=campaign.room().actions[i]
	if a.has("battle"):
		start_fight(int(a.battle.map),i,a.battle)
		return
	if campaign.resolve(i,heroes,leader()): store_party()
	notice=""
	refresh()

func journal_toggle():
	asking=false
	quest_log=not quest_log
	refresh()

func short_label(x,y,w,value,size=19,color=INK):
	label(x,y,w,value,size,color,true)
	var l=ui.get_child(-1)
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	l.clip_text=true
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	l.tooltip_text=wrap_tip(value)

func preview_map():
	var base=Vector2(99,275)
	var panel=Panel.new()
	panel.position=base-Vector2(13,13)
	panel.size=Vector2(501,235)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("e9dab9")
	style.border_color=GOLD
	style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel",style)
	ui.add_child(panel)
	for i in range(3):
		var x=int(base.x)+161*i
		var y=int(base.y)
		for cell in range(70):
			var tile=ColorRect.new()
			tile.position=Vector2(x+15*(cell%10),y+20+15*(cell/10))
			tile.size=Vector2(14,14)
			tile.color=INK if cell in Battle.WALLS[i] else (Color("88a7a3") if cell in Battle.MUD[i] else Color("f7edd5"))
			if cell in [31,38]: tile.color=RED if cell==38 else Color("33806b")
			ui.add_child(tile)
		short_label(x,y+137,157,["Copper drift","Flooded gallery","Broken relay"][i],16,RED)
		short_label(x,y+165,154,["Patrol","Skirmish","Keeper"][i],15)

func adventure_page():
	var lead=leader()
	var active=heroes.filter(func(p):return p.active)
	caption(68,45,"I      /      JOURNEYMAN")
	button(442,35,191,"Character book",book_return)
	caption(727,45,"II      /      ADVENTURES")
	button(1105,35,187,"Long rest",camp)
	if not campaign.current:
		label(68,114,560,"Expedition ledger",34,RED)
		label(68,179,550,"Choose an adventure on the facing page, or practice combat on one of the three maps below.",21)
		preview_map()
		label(68,530,560,"The party",26,RED)
		label(68,578,550,(", ".join(active.map(func(p):return p.hero)) if active else "Open the character book, finish an identity and choose Join party.").left(170),19)
		label(727,111,560,"Adventure modules",29,RED)
		list_begin(172,488)
		for key in campaign.modules:
			var story=campaign.modules[key]
			var state=campaign.progress.get(key,{})
			item(story.title+"   /   "+("Completed" if state.get("done",false) else ("Resume" if state else "Start")),play_module.bind(key),false,story.objective)
			info(story.objective)
		if campaign.errors: info("Skipped invalid or duplicate files   •   "+", ".join(campaign.errors))
		caption(727,507,"PRACTICE     /     Repeatable encounters with XP")
		for i in 3:
			button(727,550+i*52,565,Battle.TITLES[i],start_fight.bind(i))
			ui.get_child(-1).tooltip_text=wrap_tip(Battle.DESCRIPTION[i])
		button(727,759,265,"Open module folder",module_folder)
		button(1003,759,289,"Reload modules",brief)
	else:
		var st=campaign.state()
		var room=campaign.room()
		short_label(68,110,563,st.story.title,23,RED)
		short_label(68,167,563,room.name,30)
		label(68,235,558,room.text.left(345),21)
		caption(68,455,"OBJECTIVE   /   "+("Complete" if st.done else "In progress"))
		label(68,502,555,st.story.objective.left(199),20)
		short_label(68,626,555,"Party   /   "+", ".join(active.map(func(p):return p.hero)),17)
		button(727,111,181,"Choices",show_choices,not quest_log and not asking)
		button(916,111,181,"Journal",journal_toggle,quest_log)
		button(1105,111,187,"Local GM",ask_gm,asking)
		if asking: gm_panel()
		else: list_begin(179,725)
		if asking: pass
		elif not quest_log:
			if st.done: info("Adventure complete. Your party keeps its progress and rewards.")
			elif not lead: info("Join the party in the character book to continue.")
			else:
				for i in room.actions.size():
					if not campaign.available(i): continue
					var a=room.actions[i]
					var detail=""
					if a.has("check"): detail="   /   %s %+d"%[a.check,R.skill_bonus(lead,R.SK.find(a.check))]
					if a.has("battle"): detail="   /   Combat"
					item(a.label+detail,adventure_action.bind(i),a.has("battle"))
			info("Latest entry")
			info(st.history[0])
			for p in active:
				if R.can_advance(p): info(p.hero+" can gain a level in the character book.")
		else:
			info(room.text)
			info(st.story.objective)
			for message in st.history: info(message+"\n")
		button(727,759,565,"All adventures",open_modules)
	if lead: button(68,685,565,"Acting hero   /   "+lead.hero+("     •     Switch" if active.size()>1 else ""),next_lead,true)
	else: button(68,685,565,"Choose your party",book_return,true)
	short_label(68,761,565,notice if notice else save_text(),17,RED)

func start_fight(index,quest=-1,profile={}):
	notice=fight.launch(index,profile)
	if notice:
		refresh()
		return
	if quest>=0:
		fight.s.quest=quest
		fight.s.reward=int(campaign.room().actions[quest].get("xp",0))
		fight.s.lead=lead_id
	combat_update()

func combat_update():
	if fight.s.result and fight.s.has("quest") and not fight.s.get("settled",false):
		if fight.s.result=="Victory":
			campaign.resolve(fight.s.quest,heroes,heroes[fight.s.lead],true)
		else: campaign.state().history.push_front(fight.s.result+"   /   You regroup at camp.")
		fight.s.settled=true
	store_party()
	battle_tab(2 if fight.s.result else 0)

func battle_tab(index):
	combat_tab=index
	intent={}
	retreating=false
	notice=""
	refresh()

func leave_field():
	if fight.s.result:
		fight.s={}
		briefing=true
		quest_log=false
		store_party()
		battle_tab(0)
	elif retreating:
		fight.finish("Retreat")
		combat_update()
	else:
		retreating=true
		notice="Retreat now? The party will earn no XP."
		refresh()

func end_round():
	if not fight.s or fight.s.result: return
	fight.advance()
	combat_update()

func pick_act(a):
	if a.aim=="self":
		if fight.perform(a,fight.actor()): combat_update()
		return
	intent=a
	notice="Choose a highlighted target."
	refresh()

func board_click(cell):
	if not fight.s or fight.s.result: return
	var v=fight.occupants(cell)
	if intent:
		if fight.perform(intent,v): combat_update()
		else:
			notice="Choose a highlighted target in range and in sight."
			refresh()
	elif not v and fight.walk(fight.actor(),cell,moving):
		if not fight.complete() and fight.disabled(fight.actor()): fight.advance()
		combat_update()
	elif v:
		notice=v.name+"   •   %d HP   /   AC %d"%[fight.hp(v),fight.ac(v)]
		refresh()

func token(u):
	return ("P" if u.id>=0 else "E")+str(u.uid+1 if u.id>=0 else u.uid+1-fight.party.filter(func(p):return p.active).size())

func describe_unit(u):
	var statuses=u.fx.keys()
	if u.id>=0: statuses.append_array(fight.hero(u).effects.keys())
	if not fight.hp(u) and not u.dead: statuses.append("Stable" if u.wins>=3 else "Down")
	return "%s   %s   •   %d/%d HP   AC %d"%[token(u),u.name,fight.hp(u),u.max,fight.ac(u)]+("   /   "+", ".join(statuses) if statuses else "")

func board():
	var s=fight.s
	var u=fight.actor()
	moving=fight.paths(u,s.moves) if not s.result and not intent else {}
	for i in range(70):
		var at=fight.pos(i)
		var v=fight.occupants(at)
		var selected_tile=v and v.uid==u.uid and not s.result
		var legal=intent and fight.valid(intent,v)
		var fill=Color("e8d8b6")
		var word=""
		var tip="Out of reach"
		if at in s.walls:
			fill=Color("645847")
			word="◆"
			tip="Stone   •   Blocks movement and sight"
		elif v:
			fill=Color("31675e") if v.id>=0 else RED
			if not fight.hp(v): fill=Color("857c6d")
			word=token(v)+"\n"+str(fight.hp(v))
			tip=describe_unit(v)
		else:
			if at in s.mud:
				fill=Color("a8bfbd")
				tip="Water   •   Double movement cost"
			if at in moving:
				fill=Color("c4d8ca") if at not in s.mud else Color("87b5b8")
				word="·" if at not in s.mud else "≈"
				tip="Move   /   %d ft"%(moving[at][0]*5)
		button(69+at.x*56,174+at.y*56,54,word,board_click.bind(at),true)
		var b=ui.get_child(-1)
		b.size=Vector2(54,54)
		b.add_theme_font_size_override("font_size",16)
		b.tooltip_text=wrap_tip(tip)
		var style=b.get_theme_stylebox("normal")
		style.bg_color=fill
		style.set_corner_radius_all(12 if v else 2)
		if selected_tile or legal:
			style.set_border_width_all(4)
			style.border_color=Color("ffcd55") if legal else Color("e6b464")
		if not v and at not in s.walls: b.add_theme_color_override("font_color",INK)

func battle_page():
	if not fight.s:
		adventure_page()
		return
	var s=fight.s
	var u=fight.actor()
	caption(68,45,"I      /      "+(campaign.room().name if s.has("quest") else Battle.TITLES[s.map]).to_upper(),389)
	button(467,35,166,"Return" if s.result else ("Confirm" if retreating else "Retreat"),leave_field)
	short_label(68,103,565,s.result if s.result else "Round %d     /     %s"%( [s.round,u.name]),27,RED)
	board()
	short_label(68,580,565,"P   Party      E   Enemy      ·   Move      ≈   Water      ◆   Stone",17)
	for i in mini(3,s.log.size()): short_label(68,631+i*33,565,s.log[i],17,RED if i==0 else INK)
	short_label(68,763,565,notice if notice else ("Autosaved    /    Each square is 5 ft" if saved else "Save failed"),17,RED)
	caption(727,45,"II      /      ENCOUNTER")
	if s.result:
		label(727,111,565,s.result,30,RED)
		label(727,169,565,"Each hero earns %d XP."%s.reward if s.result=="Victory" else "No XP earned. The party returns to camp.",20)
		list_begin(230,730)
		for p in heroes:
			if p.active: info("%s    /    %d XP"%[p.hero,p.xp]+("    •    Level available" if R.can_advance(p) else ""))
		for t in s.log: info(t)
		button(727,759,565,"Continue adventure" if s.has("quest") else "Return to camp",leave_field,true)
		return
	short_label(727,105,565,describe_unit(u),20)
	short_label(727,151,565,"%d ft left    /    %s    /    %s"%[s.moves*5,"Action ready" if s.action else ("%d attacks left"%s.hits if s.hits else "Action spent"),"Bonus ready" if s.bonus else "Bonus spent"],17,RED)
	for i in 4: button(727+i*143,201,136,["Actions","Spells","Log","Initiative"][i],battle_tab.bind(i),combat_tab==i)
	list_begin(266,726)
	if intent:
		info(intent.title+"   /   Range %d ft"%(intent.reach*5))
		var found=false
		for t in s.units:
			if not fight.valid(intent,t): continue
			found=true
			item(describe_unit(t),board_click.bind(t.at),true)
			if intent.tab==1:
				var targets_in_area=fight.affected(u,t,intent.title,fight.cost_level(fight.hero(u),intent.entry,intent.key),intent.caster)
				if targets_in_area.size()>1: info("Affects   /   "+", ".join(targets_in_area.map(func(other):return other.name)))
		if not found: info("No valid target in sight and range. Cancel to move or choose another action.")
	elif combat_tab==2:
		for t in s.log: info(t)
	elif combat_tab==3:
		for t in s.units: info(str(t.init)+"    /    "+describe_unit(t)+("    •    Out" if t.dead else ""))
	else:
		var actions=fight.choices()
		for a in actions:
			if a.tab!=combat_tab: continue
			var tag={"hit":"Attack","action":"Action","bonus":"Bonus","free":"Free"}[a.cost]
			item(tag+"    /    "+a.label,pick_act.bind(a),a.cost=="hit",DB.SPELLS[a.title] if a.tab else "")
		if not lines.get_child_count(): info("No spells ready for this turn." if combat_tab else "Move or end your turn.")
		if combat_tab==1: info("Only supported combat spells with an available cost appear here. Shield and Hellish Rebuke react automatically.")
		elif s.moves: info("Select a dotted square to move. Leaving an enemy’s reach can trigger an attack.")
	button(727,759,274,"Cancel" if intent else "View order",battle_tab.bind(combat_tab if intent else 3))
	button(1012,759,280,"End turn",end_round,true)
