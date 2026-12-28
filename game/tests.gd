extends SceneTree
const R=preload("res://rules.gd")
func _initialize():
	call_deferred("run")

func run():
	check_magic()
	for c in range(12):
		var a=R.blank()
		R.build(a,c)
		a.hero="Check"
		a.race=1
		a.alignment=4
		assert(R.missing(a)=="" and a.weapon>=0 and R.funds(a)>=0 and a.pack.size()>=2)
		a.erase("alignment")
		a.active=true
		R.upgrade(a)
		assert(a.alignment==4 and a.active)
	var start=Time.get_ticks_usec()
	for c in range(12):
		for bg in range(4):
			var h=R.blank()
			h.kind=c
			h.bg=bg
			h.race=2
			h.base=R.ARRAY[c].duplicate()
			h.hero="Test"
			h.alignment=0
			h.skills=R.pool(h).slice(0,R.limit(h))
			assert(R.missing(h)=="")
			for j in range(7):
				h.plus=j
				var n=0
				for i in range(6): n+=R.score(h,i)
				assert(n==75)
			for item in range(17):
				var gp=R.funds(h)
				if R.gear(h,item)=="":
					assert(R.funds(h)==gp-R.PRICE[item])
					R.gear(h,item)
					assert(R.funds(h)==gp)
	print("48 builds / 336 distributions / 816 gear checks in ",Time.get_ticks_usec()-start," us")
	var b=load("res://book.tscn").instantiate()
	b.SAVE="user://test-%d.dat" % Time.get_ticks_usec()
	root.add_child(b)
	assert(b.heroes.size()==1 and b.h.hero=="")
	b.rename_hero("Alva","hero")
	b.change("kind",4)
	b.change("race",0)
	b.change("alignment",0)
	assert(R.missing(b.h)=="" and b.h.weapon==3)
	assert(b.saved and R.ac(b.h)==19 and R.hp(b.h)==13)
	b.equip(4)
	assert(b.h.weapon==3)
	b.join_party()
	assert(b.h.active)
	b.create()
	b.rename_hero("Elm","hero")
	b.change("kind",1)
	b.change("race",4)
	b.change("alignment",7)
	b.load_party()
	assert(b.selected==1 and b.h.base[0]==8 and b.h.alignment==7 and b.heroes[0].active and b.heroes[0].armor==8 and b.heroes[1].armor==5)
	for t in range(4):
		for s in range(5 if t==3 else 3):
			for l in range(3 if t==0 else 1):
				b.go(t,s,l)
				await process_frame
				for node in b.ui.get_children():
					if node is Button and node.size.y>42: print("tall button ",node.text,node.size)
					if node is Label and node.position.y<748 and node.position.y+node.size.y>748: print("overflow ",node.text.left(30))
	b.remove()
	b.remove()
	assert(b.heroes.size()==1 and b.h.hero=="Alva")
	spell_ui(b)
	var dir=DirAccess.open("user://")
	dir.remove(b.SAVE)
	dir.remove(b.SAVE+".bak")
	var ranger=R.blank()
	R.build(ranger,7)
	ranger.bg=1
	ranger.alignment=0
	ranger.erase("chosen_bg")
	ranger.erase("gender")
	R.upgrade(ranger)
	assert(ranger.bg==3 and ranger.alignment==0 and ranger.weapon==3)
	R.background(ranger,1)
	R.upgrade(ranger)
	assert(ranger.bg==1)
	assert(b.lib.open() and b.lib.toc.size()==520)
	b.lib.find_pages("Tiefling")
	assert(b.lib.matches.size()>0)
	b.read_srd(78)
	await process_frame
	b.resize_book()
	b.search_book("364")
	assert(b.lib.page==363)
	b.exit_srd()
	print("PASS")
	quit()


func check_magic():
	var count=0
	var M=R.Magic
	for c in range(12):
		for race in range(9):
			var a=R.blank()
			a.race=race
			R.build(a,c)
			assert(M.Ref.FEATURES[c].size()>=2)
			for i in range(a.magic.size()):
				var e=a.magic[i]
				assert(M.Ref.SPELLS.has(e.spell),e.spell)
				if e.list:
					assert(M.names(a).count(e.spell)==1)
					assert(e.spell in M.Ref.LISTS[e.list][e.level],e.spell)
				var opts=M.choices(a,i)
				if not e.list: assert(opts.is_empty())
				for name_ in opts:
					var copy=a.duplicate(true)
					assert(M.replace_spell(copy,i,name_))
					assert(copy.magic[i].spell==name_)
					assert(copy.magic.size()==a.magic.size())
					assert(not M.replace_spell(copy,i,name_))
					count+=1
			a.erase("magic")
			R.upgrade(a)
			assert(a.has("magic"))
	print("108 class/species builds and ",count," spell replacements passed")

func spell_ui(b):
	b.create()
	b.change("kind",11)
	b.change("race",4)
	b.go(3,4)
	var pos=R.Magic.names(b.h).find("Magic Missile")
	b.inspect_entry(pos,true)
	b.inspect_entry(pos,true,0,"Detect Magic")
	b.apply_spell()
	b.load_party()
	pos=R.Magic.names(b.h).find("Detect Magic")
	assert(b.h.magic[pos].source=="Prepared")
	assert(b.h.magic[R.Magic.names(b.h).find("Magic Missile")].source=="Book only")
	b.go(3,4)
	b.inspect_entry(pos,true,0,"Burning Hands")
	b.apply_spell()
	b.load_party()
	assert("Burning Hands" in R.Magic.names(b.h))
	assert(b.heroes[0].magic.is_empty())
	b.remove()
	b.remove()
