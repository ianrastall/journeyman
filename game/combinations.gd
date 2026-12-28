extends SceneTree
const R=preload("res://rules.gd")
const MC=preload("res://multiclass.gd")
const A=preload("res://advance.gd")
const Act=preload("res://actions.gd")
const M=preload("res://magic.gd")
func hero(c,l):
	var p=R.blank()
	p.level=l
	R.build(p,c)
	p.base=[13,13,13,13,13,13]
	R.refresh(p)
	return p

func _initialize():
	var t=Time.get_ticks_usec()
	var count=0
	for i in range(12):
		for j in range(12):
			if i==j: continue
			var p=hero(i,5)
			assert(R.add_class(p,j)=="")
			assert(R.resize(p,j,5)=="")
			assert(MC.total(p)==10 and A.pb(p)==4)
			assert(R.hp(p)==R.HIT[i]+4*(R.HIT[i]/2+1)+5*(R.HIT[j]/2+1)+10*R.mod(p,2)+5*int(9 in [i,j]))
			assert(R.ac(p)>=10)
			assert(MC.attacks(p)<=2)
			assert(R.resize(p,j,16)!="")
			var pools=Act.limits(p)
			for k in pools:
				assert(Act.spend(p,k))
				assert(Act.left(p,k)==pools[k][0]-1)
			Act.rest(p,true)
			for side in MC.tracks(p):
				assert(side.magic.filter(func(e):return e.source=="Prepared").size()==int(A.row(side).get("Prepared Spells",0)))
				for e in side.magic:
					Act.cast_menu(p,e)
			var saved=bytes_to_var(var_to_bytes(p))
			R.upgrade(saved)
			assert(saved.scores==p.scores and saved.extra[j].magic==p.extra[j].magic)
			assert(R.resize(saved,j,0)=="")
			assert(MC.total(saved)==5)
			count+=1
	print(count," ordered pairs passed in ",Time.get_ticks_usec()-t)
	var ranger=hero(7,4)
	assert(not R.add_class(ranger,9))
	assert(not R.resize(ranger,9,3))
	assert(MC.shared(ranger)==[4,3,2])
	assert(A.cap(ranger)==1 and A.cap(ranger.extra[9])==2)
	var fighter=hero(4,11)
	assert(not R.add_class(fighter,6))
	assert(not R.resize(fighter,6,5))
	assert(MC.attacks(fighter)==3)
	assert(MC.dice(fighter)=="16d10")
	assert(not R.add_class(fighter,7))
	assert(not R.resize(fighter,7,3))
	assert(MC.shared(fighter)==[4,3,2])
	var mage=hero(11,5)
	assert(not R.add_class(mage,10))
	assert(not R.resize(mage,10,3))
	assert(MC.shared(mage)==[4,3,2] and MC.pact(mage)==[2,2])
	var missile=mage.magic.filter(func(e):return e.spell=="Magic Missile")[0]
	assert(Act.cast(mage,missile,Act.PACT)!="Unavailable")
	assert(Act.cast(mage,missile,Act.slot(2))!="Unavailable")
	Act.rest(mage,false)
	assert(Act.left(mage,Act.PACT)==2 and Act.left(mage,Act.slot(2))==2)
	assert(Act.recover(mage,"Arcane Recovery",2))
	assert(Act.left(mage,Act.slot(2))==3)
	assert(not R.add_class(mage,0))
	mage.effects.Concentration="Hex"
	Act.use(mage,"Rage")
	assert(not mage.effects.has("Concentration") and not Act.cast_menu(mage,missile))
	var sorc=hero(9,6)
	assert(Act.convert(sorc,Act.SP,Act.slot(3)))
	assert(Act.left(sorc,Act.SP)==1)
	assert(Act.convert(sorc,Act.slot(3),Act.SP))
	assert(Act.left(sorc,Act.SP)==4)
	var a=hero(5,3)
	assert(not R.add_class(a,0))
	assert(not R.add_class(a,9))
	assert(not R.resize(a,9,3))
	assert(R.ac(a)==10+R.mod(a,1)+maxi(R.mod(a,5),maxi(R.mod(a,4),R.mod(a,2))))
	var fresh=R.blank()
	R.build(fresh,4)
	assert(R.add_class(fresh,11)!="")
	assert(MC.total(fresh)==1)
	print("Interactions PASS")
	quit()
