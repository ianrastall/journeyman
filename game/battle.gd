extends RefCounted
const R=preload("res://rules.gd")
const M=R.MC
const A=R.A
const D=R.D
const Act=preload("res://actions.gd")
const TITLES=["The copper drift","The flooded gallery","The broken relay"]
const DESCRIPTION=["Clear the abandoned rail line. A small patrol guards the ore carts.","Break through the sluice. Slingers fire across the water while guards close in.","Silence the relay keeper before its shock waves overwhelm the party."]
const WALLS=[[23,33,46,56],[14,24,45,55,37],[22,42,25,45,27,47]]
const MUD=[[],[3,13,23,43,53,63,35,36],[34,35,36]]
var s={}
var party=[]

func pos(i): return Vector2i(i%10,i/10)
func dist(a,b): return maxi(absi(a.x-b.x),absi(a.y-b.y))
func hero(u): return party[u.id] if u.id>=0 else {}
func hp(u): return Act.health(hero(u)) if u.id>=0 else u.hp
func actor(): return s.units[s.turn]
func log_line(t):
	s.log.push_front(t)
	if s.log.size()>160: s.log.pop_back()

func unit(id,title,at,life,defense,init):
	var u={"id":id,"name":title,"at":at,"hp":life,"max":life,"ac":defense,"init":init,"fx":{},"reaction":true,"dead":false,"wins":0,"fails":0,"uid":s.units.size()}
	s.units.append(u)
	return u

func d20(u,adv=false,dis=false):
	var n=randi_range(1,20)
	if adv!=dis:
		n=maxi(n,randi_range(1,20)) if adv else mini(n,randi_range(1,20))
	if n==1 and u.id>=0 and hero(u).race==1: n=randi_range(1,20)
	return n

func launch(index,profile={}):
	var team=[]
	for i in range(party.size()):
		if party[i].active and not R.missing(party[i]): team.append(i)
	if not team: return "Join the party with a completed character first."
	if team.size()>14: return "The gallery fits 14 heroes. Move others to reserve."
	if team.any(func(i):return Act.health(party[i])<=0): return "Rest the party before setting out."
	s={"map":index,"round":0,"turn":-1,"units":[],"log":[],"result":"","walls":WALLS[index].map(pos),"mud":MUD[index].map(pos)}
	var total=0
	for j in range(team.size()):
		var p=party[team[j]]
		total+=M.total(p)
		Act.begin(p)
		p.resting=false
		p.recovery={}
		var u=unit(team[j],p.hero,Vector2i(1-j/7,[3,2,4,1,5,0,6][j%7]),R.hp(p),R.ac(p),0)
		u.init=d20(u,M.lv(p,0)>=7 or M.lv(p,4)>=3)+R.mod(p,1)+(A.pb(p) if "Alert" in p.all_feats else 0)
	var lv=clampi(roundi(float(total)/team.size()),1,20)
	s.level=lv
	s.reward=ceili((R.XP[mini(lv,19)]-R.XP[lv-1])*[0.34,0.5,0.75][index])
	var count=mini(14,team.size()+int(index==1 and team.size()>1))
	count=int(profile.get("count",count))
	s.profile=profile
	for i in range(count):
		var boss=index==2 and i==0
		var sling=not boss and (i+index)%3==1
		var title="Keeper" if boss else ("Slinger" if sling else "Guard")
		var life=5+lv*3+index*2
		if sling: life=life*3/4
		if boss: life+=4+lv*3
		var foe=unit(-1,title+" "+str(i+1),Vector2i(8+i/7,[3,1,5,2,4,0,6][i%7]),life,10+index+lv/3,randi_range(1,20)+int(sling)*2)
		if profile.has("name"): foe.name=profile.name+(" "+str(i+1) if count>1 else "")
		foe.hp=int(profile.get("hp",foe.hp))
		foe.max=foe.hp
		foe.ac=int(profile.get("ac",foe.ac))
		foe.sling=sling
		foe.boss=boss
	s.units.sort_custom(func(a,b):return a.init>b.init or (a.init==b.init and a.uid<b.uid))
	log_line("Initiative   •   "+", ".join(s.units.map(func(u):return u.name+" "+str(u.init))))
	advance()
	return ""

func occupants(p):
	for u in s.units:
		if u.at==p and not u.dead: return u
	return {}

func enemies(u):
	return s.units.filter(func(v):return (u.id<0)!=(v.id<0) and hp(v)>0)

func clear(a,b):
	var n=dist(a,b)
	for i in range(1,n):
		if Vector2i(Vector2(a).lerp(Vector2(b),float(i)/n).round()) in s.walls: return false
	return true

func step_ok(a,b):
	if not Rect2i(0,0,10,7).has_point(b) or b in s.walls or occupants(b): return false
	return not (Vector2i(a.x,b.y) in s.walls and Vector2i(b.x,a.y) in s.walls)

# Weighted shortest paths. Each record stores total cost and its predecessor.
func paths(u,budget):
	var out={u.at:[0,u.at]}
	var queue=[u.at]
	while queue:
		var a=queue.pop_front()
		for offset in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(-1,-1)]:
			var b=a+offset
			var cost=out[a][0]+(2 if b in s.mud else 1)
			if cost>budget or (b in out and out[b][0]<=cost) or not step_ok(a,b): continue
			out[b]=[cost,a]
			queue.append(b)
	return out

func walk(u,p,steps):
	if not p in steps or steps[p][0]>s.moves or p==u.at: return false
	var route=[]
	while p!=u.at:
		route.push_front(p)
		p=steps[p][1]
	for cell in route:
		if not s.free:
			for v in enemies(u):
				if not v.reaction or disabled(v): continue
				if dist(u.at,v.at)<=1 and dist(cell,v.at)>1:
					v.reaction=false
					log_line(v.name+" makes an opportunity attack.")
					strike(v,u,true)
					if hp(u)<=0: return true
		u.at=cell
		s.moves-=2 if cell in s.mud else 1
	return true

func push(u,v,n):
	var dir=(v.at-u.at).sign()
	for i in n:
		if not step_ok(v.at,v.at+dir): break
		v.at+=dir

func disabled(u):
	return hp(u)<=0 or "Stunned" in u.fx or "Asleep" in u.fx or "Paralyzed" in u.fx

func effect(u,key,n=1,owner=-1,dc=0):
	u.fx[key]={"turns":n,"owner":owner,"dc":dc}

func stop_focus(u):
	for v in s.units:
		for key in v.fx.keys():
			if v.fx[key].owner==u.uid: v.fx.erase(key)
	if u.id>=0: hero(u).effects.erase("Concentration")

func aura(u):
	var best=0
	for v in s.units:
		if v.id<0 or disabled(v): continue
		var pal=M.lv(hero(v),6)
		if pal>=6 and dist(u.at,v.at)<=(6 if pal>=18 else 2):
			best=maxi(best,maxi(1,R.mod(hero(v),5)))
	return best

func inspiring(u,score,dc):
	if score<dc and "Inspired" in u.fx:
		var boost=Act.roll(1,u.fx.Inspired.dc)
		u.fx.erase("Inspired")
		log_line("Bardic Inspiration adds %d."%boost)
		score+=boost
	return score

func check(u,stat,dc,reason):
	var p=hero(u)
	var adv=("Dodge" in u.fx and stat==1) or (p and ((stat==1 and M.lv(p,0)>=2) or (stat==0 and "Rage" in p.effects) or (p.race==4 and stat>=3)))
	var bonus=s.level/4+int(u.get("boss",false))*2
	if p:
		bonus=R.saves(p,stat)+aura(u)-(maxi(1,R.mod(p,5)) if M.lv(p,6)>=6 else 0)
	var dis=stat==1 and ("Prone" in u.fx or "Restrained" in u.fx)
	var score=d20(u,adv,dis)+bonus
	if "Bless" in u.fx: score+=Act.roll(1,4)
	if "Bane" in u.fx: score-=Act.roll(1,4)
	score=inspiring(u,score,dc)
	if p and score<dc and Act.spend(p,"Indomitable"):
		score=d20(u)+bonus+M.lv(p,4)
		log_line(u.name+" uses Indomitable.")
	elif p and score<dc and M.lv(p,5)>=14 and Act.spend(p,"Focus Points"):
		score=d20(u)+bonus
		log_line(u.name+" uses Disciplined Survivor.")
	if disabled(u) and stat in [0,1]: score=0
	log_line("%s  •  %s %d vs %d  •  %s"%[u.name,reason,score,dc,"saved" if score>=dc else "failed"])
	return score>=dc

func ac(u):
	var base=R.ac(hero(u)) if u.id>=0 else u.ac
	if "Mage Armor" in u.fx: base=maxi(base,13+R.mod(hero(u),1))
	return base+5*int("Shield" in u.fx)+2*int("Shield of Faith" in u.fx)

func damage(u,v,n,kind,attack=false,crit=false):
	if n<=0 or v.dead: return
	var p=hero(v)
	var physical=kind in ["Piercing","Slashing","Bludgeoning"]
	if p:
		if attack and v.reaction and M.lv(p,5)>=3 and (physical or M.lv(p,5)>=13):
			v.reaction=false
			n=maxi(0,n-Act.roll(1,10)-R.mod(p,1)-M.lv(p,5))
			log_line(v.name+" deflects the attack.")
		elif attack and v.reaction and M.lv(p,8)>=5:
			v.reaction=false
			n/=2
			log_line(v.name+" uses Uncanny Dodge.")
		if (physical and "Rage" in p.effects) or (kind=="Poison" and p.race==0) or ("Superior Defense" in p.effects and kind!="Force"): n/=2
		if n<=0: return
		var before=hp(v)
		var focus=p.effects.get("Concentration","")
		var overflow=n-before-p.get("temp",0)
		Act.hurt(p,n)
		if hp(v)==0:
			if overflow>=v.max: v.dead=true
			elif before and Act.spend(p,"Relentless Endurance"): Act.heal(p,1)
			elif before and "Rage" in p.effects and M.lv(p,0)>=11: log_line(Act.technique(p,"Relentless Rage"))
			elif not before:
				v.wins=0
				v.fails+=2 if crit else 1
			if not hp(v):
				p.effects.erase("Wild Shape")
				p.effects.erase("Rage")
		if focus and (not p.effects.has("Concentration") or (not (M.lv(p,7)>=13 and focus=="Hunter’s Mark") and not check(v,2,clampi(n/2,10,30),"Concentration"))):
			stop_focus(v)
			log_line(v.name+" loses "+focus+".")
	else:
		v.hp=maxi(0,v.hp-n)
		v.dead=not v.hp
		if v.dead:
			for ally in s.units:
				if ally.id>=0 and M.lv(hero(ally),10)>=3 and (ally.uid==u.uid or dist(ally.at,v.at)<=2) and hp(ally):
					Act.temp(hero(ally),M.lv(hero(ally),10)+R.mod(hero(ally),5))
	v.fx.erase("Asleep")
	log_line("%s deals %d %s to %s  •  %d HP"%[u.name,n,kind,v.name,hp(v)])
	if v.fails>=3: v.dead=true
	if v.dead: log_line(v.name+" falls.")
	elif not hp(v): log_line(v.name+" is unconscious.")

func death_save(u):
	if u.dead or hp(u) or u.wins>=3: return
	var roll=d20(u)
	if roll==20: Act.heal(hero(u),1)
	elif roll==1: u.fails+=2
	elif roll+aura(u)+(Act.roll(1,4) if "Bless" in u.fx else 0)>=10: u.wins+=1
	else: u.fails+=1
	u.dead=u.fails>=3
	log_line("%s  •  death save %d  •  %d successes, %d failures"%[u.name,roll,u.wins,u.fails])
	if u.dead: log_line(u.name+" falls.")
	if u.wins>=3: log_line(u.name+" stabilizes.")

func finish(result):
	if not s or s.result: return
	s.result=result
	for u in s.units:
		if u.id<0: continue
		var p=hero(u)
		stop_focus(u)
		for key in p.effects.keys():
			if key!="Heroic Inspiration": p.effects.erase(key)
		if result=="Victory":
			p.xp+=s.reward if not s.has("quest") else 0
			if R.can_advance(p): log_line(p.hero+" can gain a level.")
		if hp(u)==0:
			Act.heal(p,1)
			log_line("The rescue crew brings "+u.name+" back to camp at 1 HP.")
	log_line(result+("   •   %d XP per hero"%s.reward if result=="Victory" else "   •   No XP earned"))

func complete():
	if not s.result:
		if not s.units.any(func(u):return u.id>=0 and hp(u)>0): finish("Defeat")
		elif not s.units.any(func(u):return u.id<0 and hp(u)>0): finish("Victory")
	return not s.result.is_empty()

func speed(u):
	if "Restrained" in u.fx: return 0
	var n=R.speed(hero(u))/5 if u.id>=0 else 5
	if "Longstrider" in u.fx: n+=2
	if "Slow" in u.fx: n-=2
	if "Frost" in u.fx: n-=2
	return maxi(0,n)

func advance():
	while not complete():
		s.turn=(s.turn+1)%s.units.size()
		if s.turn==0:
			s.round+=1
			log_line("Round "+str(s.round))
		var u=actor()
		if u.dead: continue
		var p=hero(u)
		if p:
			death_save(u)
			if hp(u):
				u.wins=0
				u.fails=0
			p.effects.erase("Reckless Attack")
			p.effects.erase("Cunning Strike")
		if hp(u)<=0: continue
		u.reaction=true
		s.merge({"action":true,"bonus":true,"moves":speed(u),"free":false,"slot":false,"hits":0,"surge":false,"used":[]},true)
		if p:
			for name in u.get("timers",{}).keys():
				u.timers[name]-=1
				if u.timers[name]<=0:
					p.effects.erase(name)
					u.timers.erase(name)
					log_line(u.name+"   •   "+name+" ends.")
		if "Heroism" in u.fx and p: Act.temp(p,u.fx.Heroism.dc)
		if "Prone" in u.fx and s.moves:
			s.moves/=2
			u.fx.erase("Prone")
		for key in u.fx.keys():
			var f=u.fx[key]
			if key in ["Burning","Acid","Entangled"]:
				damage(u,u,Act.roll(f.dc,6),"Acid" if key=="Acid" else ("Piercing" if key=="Entangled" else "Fire"))
			if key in ["Asleep","Paralyzed","Restrained","Entangled"] and f.turns<11 and check(u,4 if key in ["Asleep","Paralyzed"] else 0,f.dc,key):
				u.fx.erase(key)
			else:
				f.turns-=1
				if f.turns<=0: u.fx.erase(key)
		if not hp(u) or disabled(u): continue
		if p:
			if M.lv(p,4)>=18 and hp(u)<=u.max/2: Act.heal(p,maxi(1,5+R.mod(p,2)))
			return
		enemy_turn(u)


func weapon(u,unarmed=false):
	var p=hero(u)
	var w={"name":"Unarmed strike","dice":0,"die":4,"kind":"Bludgeoning","mod":1,"hit":0,"range":1,"long":1,"master":"","finesse":false,"pact":false,"str":true}
	if not p:
		w.merge({"name":"Sling" if u.sling else "Pick","hit":3+s.level/3,"dice":1+s.level/7,"die":4 if u.sling else 6,"mod":s.level/3,"range":6 if u.sling else 1,"long":12 if u.sling else 1},true)
		for key in ["hit","die"]:
			if key in s.profile: w[key]=int(s.profile[key])
		if "bonus" in s.profile: w.mod=int(s.profile.bonus)
		return w
	if R.form(p):
		var regex=RegEx.new()
		regex.compile("Melee Attack Roll: \\+(\\d+), reach (\\d+) ft\\. Hit: \\d+ \\((\\d+)d(\\d+)(?: ([+-]) (\\d+))?\\) (\\w+)")
		var found=regex.search(R.form(p).text)
		if found:
			w.merge({"name":p.effects["Wild Shape"],"hit":int(found.get_string(1)),"range":int(found.get_string(2))/5,"dice":int(found.get_string(3)),"die":int(found.get_string(4)),"mod":int(found.get_string(6))*(-1 if found.get_string(5)=="-" else 1),"kind":found.get_string(7)},true)
			w.long=w.range
			return w
	var m=R.mod(p,0)
	var opts=M.options(p)
	if p.weapon>=0 and not unarmed and not R.form(p):
		w.name=R.ITEMS[p.weapon]
		var data=D.WEAPONS[w.name]
		w.kind=data[0].get_slice(" ",1)
		w.dice=int(data[0].get_slice("d",0))
		w.die=int(data[0].get_slice(" ",0).get_slice("d",1))
		if "Versatile" in data[1] and not p.shield: w.die=int(data[1].get_slice("1d",1).get_slice(")",0))
		if data[2] and w.name in opts: w.master=data[2]
		if "Reach" in data[1]: w.range=2
		w.long=w.range
		if "Ranged" in data[3]:
			m=R.mod(p,1)
			w.str=false
			w.range=int(data[1].get_slice("Range ",1).get_slice("/",0))/5
			w.long=int(data[1].get_slice("/",1).get_slice(";",0).get_slice(")",0))/5
			if "Archery" in p.all_feats: w.hit+=2
		elif "Pact of the Blade" in opts:
			w.pact=true
			m=maxi(m,R.mod(p,5))
		w.finesse="Finesse" in data[1] or w.range>2
		w.mod=0
		if "Sacred Weapon" in p.effects and w.range<=2: w.hit+=maxi(1,R.mod(p,5))
	if R.martial_arts(p):
		if w.dice==0 or Act.die(p)>w.die:
			w.mod=0
			w.die=Act.die(p)
			w.dice=1
	if (w.finesse or R.martial_arts(p)) and R.mod(p,1)>m: m=R.mod(p,1)
	w.str=w.str and m==R.mod(p,0)
	w.hit+=m+A.pb(p)
	w.mod+=m
	if "Rage" in p.effects and w.str: w.mod+=int(D.TABLES[0][M.lv(p,0)-1]["Rage Damage"])
	return w

func payment(p,name):
	for track in M.tracks(p):
		for e in track.magic:
			if e.spell!=name: continue
			for label in Act.cast_menu(p,e):
				var key=Act.cast_menu(p,e)[label]
				if label=="Ritual" or (actor().id>=0 and is_same(hero(actor()),p) and s.slot and is_slot(key)): continue
				return [e,key]
	return []

func is_slot(key):
	return key==Act.PACT or key.begins_with("Spell slot")

func roll_hit(u,v,bonus,ranged,advantage=false):
	var p=hero(u)
	var q=hero(v)
	var near=dist(u.at,v.at)<=1
	var adv=advantage or disabled(v) or "Restrained" in v.fx or ("Prone" in v.fx and near) or "Faerie Fire" in v.fx or "Guided" in v.fx or ("Vex" in v.fx and v.fx.Vex.dc==u.uid) or (q and "Reckless Attack" in q.effects)
	var dis="Sap" in u.fx or "Dodge" in v.fx or "Restrained" in u.fx or ("Prone" in v.fx and not near) or (ranged and enemies(u).any(func(t):return dist(u.at,t.at)==1 and not disabled(t)))
	u.fx.erase("Sap")
	v.fx.erase("Guided")
	if "Vex" in v.fx and v.fx.Vex.dc==u.uid: v.fx.erase("Vex")
	var die=d20(u,adv,dis)
	var score=die+bonus
	if "Bless" in u.fx: score+=Act.roll(1,4)
	if "Bane" in u.fx: score-=Act.roll(1,4)
	var threshold=20
	if p and M.lv(p,4)>=3 and s.get("weapon_roll",false): threshold=18 if M.lv(p,4)>=15 else 19
	var critical=die>=threshold
	if not critical and die>1: score=inspiring(u,score,ac(v))
	if q and not critical and die!=1 and score>=ac(v):
		if v.reaction and score<ac(v)+5:
			var pay=payment(q,"Shield")
			if pay:
				v.reaction=false
				Act.cast(q,pay[0],pay[1])
				if actor().uid==v.uid and is_slot(pay[1]): s.slot=true
				effect(v,"Shield")
				log_line(v.name+" casts Shield as a reaction.")
		if score>=ac(v):
			for bard in s.units:
				if bard.id<0 or not bard.reaction or disabled(bard) or M.lv(hero(bard),1)<3 or not clear(bard.at,u.at): continue
				if Act.spend(hero(bard),"Bardic Inspiration"):
					bard.reaction=false
					var reduction=Act.roll(1,int(D.TABLES[1][M.lv(hero(bard),1)-1]["Bardic Die"].get_slice("d",1)))
					score-=reduction
					log_line(bard.name+" uses Cutting Words  −"+str(reduction))
					break
	var hit=critical or (score>=ac(v) and die!=1)
	if hit and near and disabled(v): critical=true
	log_line("%s → %s   •   %d vs AC %d   •   %s"%[u.name,v.name,score,ac(v),"critical" if critical else ("hit" if hit else "miss")])
	return [hit,critical,adv and not dis,dis and not adv]

func strike(u,v,reaction=false,unarmed=false,smite=false):
	var p=hero(u)
	var w=weapon(u,unarmed)
	if reaction and w.range>2:
		if p: w=weapon(u,true)
		else: w.range=1
	var ranged=w.range>2 and not reaction
	var reckless=p and w.str and "Reckless Attack" in p.effects
	if dist(u.at,v.at)>w.range: effect(u,"Sap")
	s.weapon_roll=true
	var roll=roll_hit(u,v,w.hit,ranged,reckless)
	s.weapon_roll=false
	if not roll[0]:
		if w.master=="Graze": damage(u,v,maxi(0,w.mod),w.kind)
		return
	var times=2 if roll[1] else 1
	var base=Act.roll(w.dice*times,w.die)
	if p and "Savage Attacker" in p.all_feats and "Savage" not in s.used:
		base=maxi(base,Act.roll(w.dice*times,w.die))
		s.used.append("Savage")
	var amount=base+w.mod
	if p:
		var flank=s.units.any(func(ally):return ally.id>=0 and ally.uid!=u.uid and not disabled(ally) and dist(ally.at,v.at)==1)
		if M.lv(p,8) and w.finesse and (roll[2] or (flank and not roll[3])) and ("Sneak" not in s.used or reaction):
			var extra=Act.roll(Act.sneak(p)*times,6)
			log_line("Sneak Attack   +"+str(extra))
			amount+=extra
			s.used.append("Sneak")
		if M.lv(p,6)>=11 and not ranged: amount+=Act.roll(times,8)
		if smite and s.bonus:
			var pay=payment(p,"Divine Smite")
			if pay:
				s.bonus=false
				Act.cast(p,pay[0],pay[1])
				var tier=cost_level(p,pay[0],pay[1])
				if is_slot(pay[1]): s.slot=true
				amount+=Act.roll(times*(tier+1),8)
				log_line("Divine Smite   •   level "+str(tier))
		if reckless and "Rage" in p.effects and M.lv(p,0)>=3 and "Frenzy" not in s.used:
			amount+=Act.roll(times*int(D.TABLES[0][M.lv(p,0)-1]["Rage Damage"]),6)
			s.used.append("Frenzy")
		if "Divine Strike" in M.options(p) and "Divine Strike" not in s.used:
			amount+=Act.roll(times*(1+int(M.lv(p,2)>=14)),8)
			s.used.append("Divine Strike")
		if "Primal Strike" in M.options(p) and "Primal Strike" not in s.used:
			amount+=Act.roll(times*(1+int(M.lv(p,3)>=15)),8)
			s.used.append("Primal Strike")
		amount+=mark_bonus(u,v,times)
	damage(u,v,amount,w.kind,true,roll[1])
	if v.dead: return
	if p and M.lv(p,5)>=5 and R.martial_arts(p) and not reaction and "Stun" not in s.used and Act.spend(p,"Focus Points"):
		s.used.append("Stun")
		if not check(v,2,8+A.pb(p)+R.mod(p,4),"Stunning Strike"): effect(v,"Stunned",2)
		else:
			effect(v,"Slow")
			effect(v,"Guided",2)
	match w.master:
		"Push": push(u,v,2)
		"Slow","Sap": effect(v,w.master,2)
		"Vex": effect(v,"Vex",2,-1,u.uid)
		"Topple":
			if not check(v,2,8+w.hit,"Topple"): effect(v,"Prone",2)
		"Cleave":
			if "Cleave" not in s.used:
				for other in enemies(u):
					if dist(other.at,v.at)<=1 and dist(other.at,u.at)<=w.range:
						s.used.append("Cleave")
						if roll_hit(u,other,w.hit,false)[0]: damage(u,other,Act.roll(w.dice,w.die),w.kind,true)
						break
	if not p and hp(v) and v.reaction and not disabled(v):
		var pay=payment(hero(v),"Hellish Rebuke")
		if pay:
			v.reaction=false
			Act.cast(hero(v),pay[0],pay[1])
			var n=Act.roll(1+cost_level(hero(v),pay[0],pay[1]),10)
			if check(u,1,8+A.pb(hero(v))+R.mod(hero(v),5),"Hellish Rebuke"): n/=2
			damage(v,u,n,"Fire")

func mark_bonus(u,v,times):
	for key in ["Hex","Hunter’s Mark"]:
		if key in v.fx and v.fx[key].owner==u.uid:
			return Act.roll(times,10 if key=="Hunter’s Mark" and M.lv(hero(u),7)==20 else 6)
	return 0

func enemy_turn(u):
	var targets=enemies(u)
	if not targets: return
	var reach=6 if u.sling else 1
	var best=9999
	var dest=u.at
	var victim=targets[0]
	var routes=paths(u,30)
	for v in targets:
		for cell in routes:
			var distance=dist(cell,v.at)
			if distance>reach or not clear(cell,v.at): continue
			var cost=routes[cell][0]*5+mini(10,hp(v))+(20 if u.sling and distance==1 else 0)
			if cost<best:
				best=cost
				dest=cell
				victim=v
	var dash=routes[dest][0]>s.moves
	if dash: s.moves+=speed(u)
	while routes[dest][0]>s.moves: dest=routes[dest][1]
	walk(u,dest,routes)
	if not hp(u): return
	if dash:
		log_line(u.name+" dashes toward "+victim.name+".")
		return
	if u.boss and s.round%3==2:
		log_line("The keeper discharges the relay.")
		for v in targets:
			if dist(u.at,v.at)>4 or not clear(u.at,v.at): continue
			var n=Act.roll(1+s.level/4,6)
			var saved=check(v,1,11+s.level/3,"Shock wave")
			var evade=M.lv(hero(v),5)>=7 or M.lv(hero(v),8)>=7
			if saved: n/=2
			if evade: n=0 if saved else n/2
			damage(u,v,n,"Lightning")
			if not saved: push(u,v,2)
	elif dist(u.at,victim.at)<=reach and clear(u.at,victim.at):
		strike(u,victim)
		if hp(u) and hp(victim) and s.level>=6: strike(u,victim)
	else: effect(u,"Dodge")


# Attack, saving throw or automatic hit, base dice, die size, extra dice per slot,
# damage type, range in squares, area radius, half on save.
const HARM={
	"Fire Bolt":[-1,1,10,0,"Fire",24,0,false],
	"Ray of Frost":[-1,1,8,0,"Cold",12,0,false],
	"Chill Touch":[-1,1,10,0,"Necrotic",1,0,false],
	"Shocking Grasp":[-1,1,8,0,"Lightning",1,0,false],
	"Poison Spray":[-1,1,12,0,"Poison",6,0,false],
	"Produce Flame":[-1,1,8,0,"Fire",12,0,false],
	"Sorcerous Burst":[-1,1,8,0,"Fire",24,0,false],
	"Eldritch Blast":[-1,1,10,0,"Force",24,0,false],
	"Acid Splash":[1,1,6,0,"Acid",12,1,false],
	"Sacred Flame":[1,1,8,0,"Radiant",12,0,false],
	"Vicious Mockery":[4,1,6,0,"Psychic",12,0,false],
	"Thunderclap":[2,1,6,0,"Thunder",1,1,false],
	"Magic Missile":[-2,3,4,1,"Force",24,0,false],
	"Guiding Bolt":[-1,4,6,1,"Radiant",24,0,false],
	"Inflict Wounds":[2,2,10,1,"Necrotic",1,0,true],
	"Chromatic Orb":[-1,3,8,1,"Thunder",18,0,false],
	"Burning Hands":[1,3,6,1,"Fire",3,-1,true],
	"Thunderwave":[2,2,8,1,"Thunder",3,-1,true],
	"Dissonant Whispers":[4,3,6,1,"Psychic",12,0,true],
	"Ray of Sickness":[-1,2,8,1,"Poison",12,0,false],
	"Scorching Ray":[-1,2,6,0,"Fire",24,0,false],
	"Acid Arrow":[-1,4,4,1,"Acid",18,0,false],
	"Shatter":[2,3,8,1,"Thunder",12,2,true],
	"Fireball":[1,8,6,1,"Fire",30,4,true],
	"Lightning Bolt":[1,8,6,1,"Lightning",20,-2,true],
	"Blight":[2,8,8,1,"Necrotic",6,0,true],
	"Ice Storm":[1,6,8,1,"Cold",60,4,true],
	"Cone of Cold":[2,8,8,1,"Cold",12,-1,true],
	"Flame Strike":[1,10,6,1,"Radiant",12,2,true],
	"Disintegrate":[1,10,6,3,"Force",12,0,false],
	"Harm":[2,14,6,0,"Necrotic",12,0,true],
	"Chain Lightning":[1,10,8,0,"Lightning",30,0,true],
	"Finger of Death":[2,7,8,0,"Necrotic",12,0,true],
	"Sunburst":[2,12,6,0,"Radiant",30,12,true],
	"Power Word Kill":[-2,12,12,0,"Psychic",12,0,false]
}
const HEALS=["Healing Word","Mass Healing Word","Cure Wounds","Mass Cure Wounds","Heal","Power Word Heal","Spare the Dying"]
const FRIENDLY=["Bless","Shield of Faith","Mage Armor","False Life","Heroism","Longstrider"]
const CONTROL={"Hex":-1,"Hunter’s Mark":-1,"Bane":5,"Faerie Fire":1,"Entangle":0,"Sleep":4,"Hold Person":4,"Hold Monster":4,"Command":4}
const REACTIVE=["Shield","Hellish Rebuke","Divine Smite"]
func cost_level(p,e,key):
	if key==Act.PACT: return M.pact(p)[0]
	if is_slot(key): return int(key.right(1))
	return e.level

func scale(p):
	var n=M.total(p)
	return 1+int(n>=5)+int(n>=11)+int(n>=17)

func area(u,v,radius,reach):
	var out=[v]
	if radius==0: return out
	var line=Vector2(v.at-u.at).normalized()
	for t in s.units:
		if t.dead or t.uid==v.uid: continue
		if radius>0:
			if dist(t.at,v.at)<=radius and clear(v.at,t.at): out.append(t)
		elif t.uid!=u.uid and dist(u.at,t.at)<=reach and clear(u.at,t.at):
			var offset=Vector2(t.at-u.at)
			if radius==-1 and line.dot(offset.normalized())>=0.84: out.append(t)
			if radius==-2 and absf(line.cross(offset))<0.55 and line.dot(offset)>0: out.append(t)
	return out

func affected(u,v,name,tier,c):
	var group=[v]
	var limit=1
	if name in HARM:
		var a=HARM[name]
		group=area(u,v,a[6],a[5])
		if c==11 and M.lv(hero(u),11)>=6 and D.SPELLS[name].begins_with("Evocation"):
			var protect=1+tier
			for t in group.duplicate():
				if protect and t.id>=0:
					group.erase(t)
					protect-=1
		if name=="Chain Lightning": limit=4+tier-6
	elif name in ["Sleep","Faerie Fire","Entangle"]:
		group=area(u,v,1 if name=="Sleep" else 2,12)
		if name=="Sleep": group=group.filter(func(t):return t.id<0)
		if name=="Entangle": group.erase(u)
	elif name in ["Bless","Bane"]: limit=tier+2
	elif name in ["Hold Person","Hold Monster"]: limit=tier-(1 if name=="Hold Person" else 4)
	elif name.begins_with("Mass "): limit=6
	if limit>1:
		for t in s.units:
			if group.size()>=limit: break
			if t.uid==v.uid or t.dead or (t.id<0)!=(v.id<0): continue
			var origin=v if name in ["Chain Lightning","Mass Cure Wounds"] else u
			if dist(t.at,origin.at)<= (12 if name=="Mass Healing Word" else 6) and clear(origin.at,t.at): group.append(t)
	return group

func cast_spell(u,v,a):
	var p=hero(u)
	var e=a.entry
	var name=e.spell
	var pay=a.key
	var tier=cost_level(p,e,pay)
	var extra=tier-e.level
	var caster=a.caster
	var ability=R.mod(p,M.ability(p,caster))
	var bonus=ability+A.pb(p)
	var innate=caster==9 and "Innate Sorcery" in p.effects
	var dc=8+bonus+int(innate)
	var group=affected(u,v,name,tier,caster)
	if is_slot(pay): s.slot=true
	if name in HEALS and name!="Spare the Dying":
		log_line(Act.healing(p,caster,e,pay,group.map(hero)))
		return
	var focus="Concentration" in D.SPELLS[name].get_slice("Duration:",1).get_slice("\n",0)
	if focus: stop_focus(u)
	log_line(Act.cast(p,e,pay))
	var owner=u.uid if focus else -1
	for t in group:
		if name=="Spare the Dying": t.wins=3
		elif name=="False Life": Act.temp(p,Act.roll(2,4)+4+5*extra)
		elif name in FRIENDLY:
			effect(t,name,10 if focus else 999,owner,ability)
			if name=="Heroism": Act.temp(hero(t),ability)
		elif name in CONTROL:
			if CONTROL[name]>=0 and check(t,CONTROL[name],dc,name): continue
			var status={"Sleep":"Asleep","Entangle":"Restrained","Hold Person":"Paralyzed","Hold Monster":"Paralyzed","Command":"Stunned"}.get(name,name)
			effect(t,status,2 if name=="Command" else (999 if CONTROL[name]<0 else 11),owner,dc)
			log_line(t.name+"   •   "+status)
		elif name in HARM:
			var data=HARM[name]
			var beams=scale(p) if name=="Eldritch Blast" else (3+extra if name=="Scorching Ray" else 1)
			for beam in beams:
				if t.dead: break
				var dice=data[1]+extra*data[3]
				if not tier and name!="Eldritch Blast": dice*=scale(p)
				var crit=false
				var saved=false
				if data[0]==-1:
					var hit=roll_hit(u,t,bonus,data[5]>1,innate)
					if not hit[0]:
						if not tier and caster==11 and M.lv(p,11)>=3: damage(u,t,Act.roll(dice,data[2])/2,data[4])
						elif name=="Acid Arrow": damage(u,t,Act.roll(dice,4)/2,"Acid")
						continue
					crit=hit[1]
				elif data[0]>=0: saved=check(t,data[0],dc,name)
				var n=Act.roll(dice*(2 if crit else 1),data[2])
				if data[0]==-1: n+=mark_bonus(u,t,2 if crit else 1)
				if not tier and ("Agonizing Blast • "+name in M.options(p) or (caster in [2,3] and "Potent Spellcasting" in M.options(p))): n+=ability
				if caster==11 and M.lv(p,11)>=10 and "Evocation" in D.SPELLS[name].get_slice("\n",0) and beam==0: n+=ability
				if name=="Magic Missile": n+=dice
				if name=="Disintegrate": n+=40
				if name=="Finger of Death": n+=30
				if name=="Power Word Kill" and hp(t)<=100: n=hp(t)
				if saved: n=n/2 if data[7] or (not tier and caster==11 and M.lv(p,11)>=3) else 0
				if data[0]==1 and data[7] and t.id>=0 and (M.lv(hero(t),5)>=7 or M.lv(hero(t),8)>=7): n=0 if saved else n/2
				damage(u,t,n,data[4],data[0]==-1,crit)
				if not saved and not t.dead:
					if "Repelling Blast • "+name in M.options(p): push(u,t,2)
					match name:
						"Guiding Bolt": effect(t,"Guided",2)
						"Ray of Frost": effect(t,"Frost")
						"Vicious Mockery","Ray of Sickness": effect(t,"Sap",2)
						"Shocking Grasp": t.reaction=false
						"Thunderwave": push(u,t,2)
						"Dissonant Whispers":
							if t.reaction:
								t.reaction=false
								push(u,t,speed(t))
						"Acid Arrow": effect(t,"Acid",1,-1,2+extra)


func option(title,cost="action",aim="self",reach=0,tab=0):
	return {"title":title,"cost":cost,"aim":aim,"reach":reach,"tab":tab,"label":title}

func choices():
	var out=[]
	if not s or s.result: return out
	var u=actor()
	var p=hero(u)
	var w=weapon(u)
	if s.action or s.hits:
		var attack=option("Attack","hit","enemy",w.long)
		attack.label=w.name+"   •   %+d hit   /   %d ft"%[w.hit,w.long*5]
		out.append(attack)
		if s.bonus and w.range<=2 and payment(p,"Divine Smite"):
			out.append(option("Attack with Divine Smite","hit","enemy",w.long))
	if s.action:
		out.append(option("Dash"))
		out.append(option("Dodge"))
		out.append(option("Disengage"))
		if s.units.any(func(v):return v.id>=0 and not v.dead and not hp(v)): out.append(option("Stabilize","action","down",1))
	if s.bonus:
		if R.martial_arts(p): out.append(option("Unarmed strike","bonus","enemy",1))
		if M.lv(p,8)>=2 or M.lv(p,5)>=2:
			out.append(option("Quick disengage","bonus"))
			out.append(option("Quick dash","bonus"))
		for key in ["Second Wind","Rage","Bardic Inspiration","Lay On Hands","Innate Sorcery","Wholeness of Body","Adrenaline Rush","Large Form","Tireless"]:
			if key in p.effects or not Act.left(p,key): continue
			if key=="Rage" and p.armor>=0 and R.rank(R.ITEMS[p.armor])==3: continue
			if key in ["Second Wind","Wholeness of Body"] and hp(u)==u.max: continue
			var a=option(key,"bonus")
			if key=="Lay On Hands":
				a.aim="injured"
				a.reach=1
			if key=="Bardic Inspiration":
				a.aim="other"
				a.reach=12
			out.append(a)
	if s.action and Act.left(p,"Breath Weapon"): out.append(option("Breath Weapon","action","enemy",3))
	if not s.action and not s.surge and Act.left(p,"Action Surge"): out.append(option("Action Surge","free"))
	var tech=Act.techniques(p)
	for key in tech:
		if key in p.effects or (tech[key][1] and Act.left(p,tech[key][0])<tech[key][1]): continue
		if key=="Reckless Attack" and s.action: out.append(option(key,"free"))
		if key=="Divine Spark" and s.action: out.append(option(key,"action","any",6))
		if key=="Land’s Aid" and s.action: out.append(option(key,"action","enemy",12))
		if key=="Sacred Weapon" and s.action: out.append(option(key,"free"))
		if not s.bonus: continue
		if key=="Flurry of Blows": out.append(option(key,"bonus","enemy",1))
		if key in ["Patient Defense","Step of the Wind","Superior Defense"] or (key.begins_with("Shape • ") and not R.form(p)): out.append(option(key,"bonus"))
	if "Rage" in p.effects: out.append(option("End Rage","free"))
	if R.form(p) and s.bonus: out.append(option("Leave Wild Shape","bonus"))
	if not s.bonus and (not s.action or s.surge): return out
	for track in M.tracks(p):
		for e in track.magic:
			var name=e.spell
			if name not in HARM and name not in FRIENDLY and name not in CONTROL and name not in HEALS: continue
			var desc=D.SPELLS[name]
			var cost="bonus" if "Bonus Action" in desc.get_slice("Range:",0) and name!="Produce Flame" else "action"
			if not s[cost] or (cost=="action" and s.surge): continue
			var range_text=desc.get_slice("Range: ",1).get_slice("\n",0)
			var reach=HARM[name][5] if name in HARM else (1 if range_text=="Touch" else int(range_text.get_slice(" ",0))/5)
			if name=="Spare the Dying": reach=3*(1<<(scale(p)-1))
			var aim="ally" if name in FRIENDLY or name in HEALS else "enemy"
			if name=="False Life": aim="self"
			if name=="Spare the Dying": aim="down"
			if name=="Mage Armor" and not s.units.any(func(v):return v.id>=0 and hero(v).armor<0): continue
			var menu=Act.cast_menu(p,e)
			for label in menu:
				var key=menu[label]
				if label=="Ritual" or (s.slot and is_slot(key)): continue
				var a=option(name,cost,aim,reach,1)
				a.merge({"key":key,"entry":e,"caster":track.kind})
				a.label=name+"    /    "+label
				if M.tracks(p).size()>1: a.label+="    •    "+R.CLASSES[track.kind]
				out.append(a)
	return out

func valid(a,v):
	var u=actor()
	if not v or v.dead or dist(u.at,v.at)>a.reach or not clear(u.at,v.at): return false
	if a.title=="Mage Armor" and v.id>=0 and hero(v).armor>=0: return false
	match a.aim:
		"enemy": return v.id<0
		"any": return true
		"ally": return v.id>=0
		"injured": return v.id>=0 and hp(v)<v.max
		"other": return v.id>=0 and v.uid!=u.uid and hp(v)>0
		"down": return v.id>=0 and not hp(v) and v.wins<3
	return v.uid==u.uid

func perform(a,v):
	if not s or s.result or v not in s.units or a not in choices() or not valid(a,v): return false
	var u=actor()
	var p=hero(u)
	var name=a.title
	log_line(u.name+"   •   "+name)
	if a.cost in ["action","bonus"]: s[a.cost]=false
	if a.cost=="hit":
		if not s.hits:
			s.action=false
			s.hits=M.attacks(p,weapon(u).pact)
			if R.form(p) and "Multiattack." in R.form(p).text: s.hits=maxi(s.hits,2)
		s.hits-=1
		strike(u,v,false,false,name!="Attack")
	elif a.tab==1: cast_spell(u,v,a)
	else:
		match name:
			"Dash","Quick dash": s.moves+=speed(u)
			"Disengage","Quick disengage": s.free=true
			"Dodge": effect(u,"Dodge")
			"Stabilize":
				if Act.roll(1,20)+R.skill_bonus(p,9)>=10: v.wins=3
				log_line("Stabilized." if v.wins==3 else "Medicine check failed.")
			"Action Surge":
				Act.spend(p,name)
				s.action=true
				s.surge=true
			"Unarmed strike": strike(u,v,false,true)
			"Flurry of Blows":
				Act.technique(p,name)
				for i in (3 if M.lv(p,5)>=10 else 2):
					if hp(v) and dist(u.at,v.at)<=1: strike(u,v,false,true)
			"Step of the Wind","Patient Defense":
				Act.technique(p,name)
				s.free=true
				if name=="Step of the Wind": s.moves+=speed(u)
				else: effect(u,"Dodge")
			"Lay On Hands":
				var amount=mini(Act.left(p,name),v.max-hp(v))
				Act.spend(p,name,amount)
				log_line(v.name+" regains %d HP."%Act.heal(hero(v),amount))
			"Bardic Inspiration":
				Act.spend(p,name)
				effect(v,"Inspired",999,-1,int(D.TABLES[1][M.lv(p,1)-1]["Bardic Die"].get_slice("d",1)))
			"Divine Spark":
				Act.technique(p,name)
				var l=M.lv(p,2)
				var n=Act.roll(1+int(l>=7)+int(l>=13)+int(l>=18),8)+R.mod(p,4)
				if v.id>=0: log_line("Restored %d HP."%Act.heal(hero(v),n))
				else: damage(u,v,n/2 if check(v,2,8+A.pb(p)+R.mod(p,4),name) else n,"Radiant")
			"Breath Weapon","Land’s Aid":
				var breath=name=="Breath Weapon"
				if breath: Act.spend(p,name)
				else: Act.technique(p,name)
				var l=M.lv(p,3)
				var n=Act.roll(scale(p),10) if breath else Act.roll(2+int(l>=10)+int(l>=14),6)
				for t in area(u,v,-1 if breath else 2,3):
					if not breath and t.id>=0: continue
					var save=check(t,1 if breath else 2,8+A.pb(p)+R.mod(p,2 if breath else 4),name)
					damage(u,t,n/2 if save else n,"Fire" if breath else "Necrotic")
				if not breath: Act.heal(p,n)
			"End Rage": p.effects.erase("Rage")
			"Leave Wild Shape": p.effects.erase("Wild Shape")
			_:
				if name=="Rage": stop_focus(u)
				if name in ["Rage","Innate Sorcery","Superior Defense","Sacred Weapon","Large Form"]:
					if not u.has("timers"): u.timers={}
					u.timers[name]=100 if name in ["Rage","Large Form"] else 10
				if name=="Adrenaline Rush": s.moves+=speed(u)
				log_line(Act.technique(p,name) if name in Act.techniques(p) else Act.use(p,name))
	for t in s.units:
		if t.id>=0 and hp(t)>0:
			t.fails=0
			t.wins=0
	if not complete() and disabled(u): advance()
	return true
