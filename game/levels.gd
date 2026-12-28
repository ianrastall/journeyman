extends SceneTree
const R=preload("res://rules.gd")
const A=preload("res://advance.gd")
const D=preload("res://reference.gd")
func _initialize():
	var start=Time.get_ticks_usec()
	for c in range(12):
		var h=R.blank()
		h.race=2
		R.build(h,c)
		for l in range(1,21):
			h.level=l
			R.refresh(h)
			var r=A.row(h)
			assert(A.pb(h)==int(r["Proficiency Bonus"]))
			assert(R.hp(h)>0 and R.ac(h)>0)
			var prep=h.magic.filter(func(e):return e.source=="Prepared")
			if prep.size()!=int(r.get("Prepared Spells","0")): print("Wrong count ",c," ",l," ",prep.size()," vs ",r)
			assert(prep.size()==int(r.get("Prepared Spells","0")))
			for e in h.magic:
				assert(e.level==R.Magic.tier(e.spell))
			if c==11:
				var count=h.magic.filter(func(e):return e.source in ["Prepared","Book only","Spell Mastery","Signature Spells"]).size()
				assert(count==4+2*l+(A.cap(h) if l>=3 else 0))
		print(R.CLASSES[c]," ",h.feats," ",h.choices," spells ",h.magic.size())
	print("PASS 240 rows ",Time.get_ticks_usec()-start)
	var seen={}
	var feats={}
	var options={}
	var selections=0
	for c in range(12):
		var h=R.blank()
		h.race=2
		h.level=20
		R.build(h,c)
		var detail=A.resolve(h,R.raw(h))
		for key in detail:
			for name in detail[key].menu:
				feats[A.feat_key(name)]=1
				var copy=h.duplicate(true)
				copy.picks[key]={"name":name,"points":[]}
				R.refresh(copy)
				assert(name in copy.feats)
				selections+=1
		for key in h.choices:
			for name in A.option_menu(h,key):
				var copy=h.duplicate(true)
				copy.choices[key]=name
				R.refresh(copy)
				assert(name in copy.choices.values())
				options[name]=1
		for j in range(h.magic.size()):
			var e=h.magic[j]
			seen[e.spell]=true
			for spell in R.Magic.choices(h,j): seen[spell]=true
		h.grant=true
		h.roll=5
		h.shield=false
		for i in range(D.ITEMS.size()):
			var copy=h.duplicate(true)
			if R.gear(copy,i)=="":
				assert(R.funds(copy)>=0)
				assert(R.ac(copy)>0)
				if copy.weapon>=0: assert(R.attack(copy)!="")
		for spell in R.Magic.names(h): assert(spell in D.SPELLS)
	for name in D.SPELLS:
		if name not in seen: print("Not seen ",name)
	for name in D.FEATS:
		if name not in feats: print("No feat ",name)
	print("Reachable spells ",seen.size()," / feat variations ",selections)
	assert(seen.size()==D.SPELLS.size())
	assert(D.FEATS.keys().all(func(n):return n in feats))


	print("Coverage PASS")
	quit()
