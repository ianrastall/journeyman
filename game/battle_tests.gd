extends SceneTree
const Battle=preload("res://battle.gd")
const R=Battle.R
const Act=Battle.Act
func member(c,n=1):
	var p=R.blank()
	p.hero=R.CLASSES[c]
	p.level=n
	p.xp=R.XP[n-1]
	p.alignment=0
	p.race=c%9
	R.build(p,c)
	p.active=true
	return p

func _initialize():
	seed(6789)
	var start=Time.get_ticks_usec()
	var legacy=member(4,8)
	legacy.erase("xp")
	R.upgrade(legacy)
	assert(legacy.xp==34000 and not R.can_advance(legacy))
	var count=0
	for n in [1,5,20]:
		for c in 12:
			var b=Battle.new()
			b.party=[member(c,n)]
			assert(b.launch(c%3)=="")
			var p=b.party[0]
			for turn in 50:
				if b.s.result: break
				var u=b.actor()
				var v=b.enemies(u)[0]
				var actions=b.choices()
				if turn==0:
					for entry in actions:
						var trial=Battle.new()
						trial.s=b.s.duplicate(true)
						trial.party=b.party.duplicate(true)
						var target=trial.actor()
						var enemy=trial.enemies(target)[0]
						enemy.at=target.at+Vector2i.RIGHT
						if entry.aim in ["other","down","injured"]: continue
						var picked=target if entry.aim in ["self","ally"] else enemy
						if not trial.valid(entry,picked):
							assert(false,"Unexpected invalid target "+entry.title)
							continue
						assert(trial.perform(entry,picked),entry.title+" "+p.hero)
						count+=1
				if not b.valid(actions[0],v):
					var steps=b.paths(u,b.s.moves)
					var dest=u.at
					for tile in steps:
						if b.dist(tile,v.at)<b.dist(dest,v.at): dest=tile
					b.walk(u,dest,steps)
				if b.complete(): break
				for swing in 4:
					if b.s.result or not b.hp(u) or b.actor()!=u: break
					var ok=false
					for a in b.choices():
						if (a.cost=="hit" or a.tab==1) and a.aim=="enemy" and b.valid(a,v):
							ok=b.perform(a,v)
							break
					if not ok: break
				if not b.s.result: b.advance()
			assert(b.s.result)
			var xp=p.xp
			b.finish("Victory")
			assert(p.xp==xp)
	var book=preload("res://campaign.gd").new()
	book.discover("user://module-tests")
	assert(book.modules.size()==2)
	assert(not book.valid({"format":1,"rooms":{}}))
	book.start("observatory-foundation-v1")
	assert(not book.available(2))
	var team=[member(1)]
	assert(not book.resolve(2,team,team[0],true))
	assert(book.resolve(1,team,team[0]))
	assert(not book.available(2))
	assert(book.resolve(0,team,team[0]))
	assert(not book.available(0))
	print("Combat PASS   36 battles, ",count," action checks in ",Time.get_ticks_usec()-start," us")
	quit()
