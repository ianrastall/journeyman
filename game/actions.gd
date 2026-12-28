extends RefCounted
const MC=preload("res://multiclass.gd")
const R=preload("res://rules.gd")
const D=preload("res://reference.gd")
const A=preload("res://advance.gd")
const SP="Sorcery Points"
const PACT="Pact Magic"
const COST=[0,2,3,5,6,7]
const START=[0,2,3,5,7,9]

static func slot(n):
	return "Spell slot "+str(n)

static func add(out,key,n=1,short=0):
	if n>0: out[key]=[n,short]

static func grant_key(e):
	if e.level==0: return ""
	if e.source=="Circle spells": return "Free circle spell"
	if e.source in ["Magic Initiate","Forest Gnome","Drow","High Elf","Wood Elf","Infernal","Abyssal","Chthonic","Mystic Arcanum","Signature Spells"]: return "Free • "+e.spell
	if e.source=="Always prepared" and e.spell in ["Divine Smite","Find Steed","Hunter’s Mark","Contact Other Plane","Summon Dragon"]: return "Free • "+e.spell
	if e.source=="Invocation" and e.spell=="Water Breathing": return "Free • Water Breathing"
	return ""

static func limits(h):
	var out={}
	var slots=MC.shared(h)
	for i in range(1,10):
		add(out,slot(i),(slots[i-1] if i<=slots.size() else 0)+h.get("bonus_slots",{}).get(i,0))
	var pact=MC.pact(h)
	if pact: add(out,PACT,pact[1],99)
	for p in MC.tracks(h):
		var l=p.level
		var r=A.row(p)
		match p.kind:
			0:
				add(out,"Rage",int(r.Rages),1)
				if l>=14: add(out,"Intimidating Presence")
				if l>=15: add(out,"Persistent Rage")
			1: add(out,"Bardic Inspiration",maxi(1,R.mod(h,5)),99 if l>=5 else 0)
			2:
				if l>=2: add(out,"Channel Divinity • Cleric",int(r["Channel Divinity"]),1)
				if l>=10 and h.get("divine_delay",0)==0: add(out,"Divine Intervention")
			3:
				if l>=2: add(out,"Wild Shape",int(r["Wild Shape"]),1)
				if l>=5: add(out,"Wild Resurgence")
				if l>=6:
					add(out,"Free circle spell")
					add(out,"Natural Recovery")
				if l>=20: add(out,"Nature Magician")
			4:
				add(out,"Second Wind",int(r["Second Wind"]),1)
				if l>=2: add(out,"Action Surge",1+int(l>=17),99)
				if l>=9: add(out,"Indomitable",1+int(l>=13)+int(l>=17))
			5:
				if l>=2:
					add(out,"Focus Points",l,99)
					add(out,"Uncanny Metabolism")
				if l>=6: add(out,"Wholeness of Body",maxi(1,R.mod(h,4)))
			6:
				add(out,"Lay On Hands",5*l)
				if l>=3: add(out,"Channel Divinity • Paladin",int(r["Channel Divinity"]),1)
				if l>=20: add(out,"Holy Nimbus")
			7:
				if l>=10: add(out,"Tireless",maxi(1,R.mod(h,4)))
				if l>=14: add(out,"Nature’s Veil",maxi(1,R.mod(h,4)))
			8:
				if l>=20: add(out,"Stroke of Luck",1,99)
			9:
				add(out,"Innate Sorcery",2)
				if l>=2: add(out,SP,l)
				if l>=5: add(out,"Sorcerous Restoration")
				if l>=14: add(out,"Dragon Wings")
			10:
				if l>=2: add(out,"Magical Cunning")
				if l>=6: add(out,"Dark One’s Own Luck",maxi(1,R.mod(h,5)))
				if l>=14: add(out,"Hurl Through Hell")
			11: add(out,"Arcane Recovery")
		for e in p.magic:
			var k=grant_key(e)
			if not k: continue
			if e.spell=="Summon Dragon" and l<18: continue
			var n=1
			if e.spell=="Hunter’s Mark": n=int(r["Favored Enemy"])
			if e.source=="Forest Gnome": n=A.pb(h)
			add(out,k,n,99 if e.source=="Signature Spells" else 0)
	if h.race==5:
		add(out,"Breath Weapon",A.pb(h))
		if MC.total(h)>=5: add(out,"Draconic Flight")
	if h.race==6 and MC.total(h)>=5: add(out,"Large Form")
	if "Gift of the Protectors" in MC.options(h): add(out,"Gift of the Protectors")
	if h.race==6: add(out,"Giant Ancestry",A.pb(h))
	if h.race==7:
		add(out,"Adrenaline Rush",A.pb(h),99)
		add(out,"Relentless Endurance")
	if "Boon of Fate" in h.all_feats: add(out,"Boon of Fate",1,99)
	return out

static func left(h,key):
	return maxi(0,limits(h).get(key,[0])[0]-h.spent.get(key,0))

static func spend(h,key,n=1):
	if n<=0 or left(h,key)<n: return false
	h.spent[key]=h.spent.get(key,0)+n
	return true

static func refund(h,key,n=1):
	h.spent[key]=maxi(0,h.spent.get(key,0)-n)

static func end_effect(h,key):
	h.effects.erase(key)

static func use(h,key):
	if key in h.effects:
		end_effect(h,key)
		return "Ended "+key
	if key=="Rage" and h.armor>=0 and R.rank(R.ITEMS[h.armor])==3: return "Remove heavy armor to Rage."
	if key=="Magical Cunning" and not h.spent.get(PACT,0): return "No Pact slots to recover."
	if not spend(h,key): return "No uses remaining."
	if key=="Rage": h.effects.erase("Concentration")
	if key=="Wild Shape":
		h.effects[key]=MC.options(h).filter(func(x):return x in A.Beasts.FORMS)[0]
		temp(h,MC.lv(h,3))
	if key in ["Rage","Innate Sorcery","Dragon Wings","Draconic Flight","Large Form","Holy Nimbus","Nature’s Veil"]: h.effects[key]=true
	if key=="Magical Cunning":
		var n=MC.pact(h)[1]
		refund(h,PACT,n if MC.lv(h,10)==20 else (n+1)/2)
	if key=="Persistent Rage": refund(h,"Rage",99)
	if key=="Uncanny Metabolism": refund(h,"Focus Points",99)
	if key=="Second Wind": return "Second Wind restores %d HP."%heal(h,randi_range(1,10)+MC.lv(h,4))
	if key=="Wholeness of Body": return "Restored %d HP."%heal(h,maxi(1,roll(1,die(h))+R.mod(h,4)))
	if key=="Uncanny Metabolism": heal(h,MC.lv(h,5)+roll(1,die(h)))
	if key=="Bardic Inspiration": return "Inspiration die   /   "+D.TABLES[1][MC.lv(h,1)-1]["Bardic Die"]
	if key=="Breath Weapon": return "Breath   /   %dd10   /   DC %d"%[1+int(MC.total(h)>=5)+int(MC.total(h)>=11)+int(MC.total(h)>=17),8+R.mod(h,2)+A.pb(h)]
	if key=="Tireless": temp(h,roll(1,8)+R.mod(h,4))
	if key=="Adrenaline Rush": temp(h,A.pb(h))
	if key=="Indomitable": return "Reroll your save with +%d."%MC.lv(h,4)
	if key=="Dark One’s Own Luck": return "Add %d to the roll."%roll(1,10)
	if key=="Relentless Endurance" and not health(h): heal(h,1)
	return key+" used."

static func rest(h,long_rest):
	h.effects={}
	h.recovery={}
	h.rage_attempts=0
	h.resting=not long_rest
	if long_rest:
		h.overchannel=0
		h.prayer=false
		h.divine_delay=maxi(0,h.get("divine_delay",0)-1)
		h.lost=0
		h.temp=0
		h.used_dice={}
		if h.race==2: h.effects["Heroic Inspiration"]=true
		h.spent={}
		h.bonus_slots={}
		return
	var pools=limits(h)
	for key in pools:
		if pools[key][1]: refund(h,key,pools[key][1])
	for key in ["Arcane Recovery","Natural Recovery"]:
		if left(h,key): h.recovery[key]=(MC.lv(h,11 if key=="Arcane Recovery" else 3)+1)/2
	if left(h,"Sorcerous Restoration") and h.spent.get(SP,0):
		spend(h,"Sorcerous Restoration")
		refund(h,SP,MC.lv(h,9)/2)

static func recover(h,key,n):
	if n<1 or n>5 or n>h.get("recovery",{}).get(key,0) or not h.spent.get(slot(n),0): return false
	if left(h,key): spend(h,key)
	h.recovery[key]-=n
	refund(h,slot(n))
	return true

static func convert(h,key,to):
	var n=MC.pact(h)[0] if key==PACT and MC.pact(h) else int(key.right(1))
	if to==SP and n and h.spent.get(SP,0)>0 and spend(h,key):
		refund(h,SP,n)
		return true
	if to in ["Bardic Inspiration","Wild Shape"] and MC.lv(h,1 if to=="Bardic Inspiration" else 3)>=5 and h.spent.get(to,0) and (to!="Wild Shape" or left(h,to)==0) and spend(h,key):
		refund(h,to)
		return true
	if not to.begins_with("Spell slot "): return false
	n=int(to.right(1))
	if key==SP and n>=1 and n<=5 and MC.lv(h,9)>=START[n] and spend(h,SP,COST[n]): pass
	elif key=="Wild Resurgence" and n==1 and left(h,key) and spend(h,"Wild Shape"): spend(h,key)
	elif key=="Nature Magician" and n%2==0 and left(h,key) and spend(h,"Wild Shape",n/2): spend(h,key)
	else: return false
	h.bonus_slots[n]=h.bonus_slots.get(n,0)+1
	return true

static func cast_menu(h,e):
	var opts={}
	if "Rage" in h.effects: return opts
	if "Wild Shape" in h.effects:
		var material=D.SPELLS[e.spell].get_slice("Components:",1).get_slice("\n",0)
		if MC.lv(h,3)<18 or " GP" in material or "consume" in material: return opts
	var ritual="Ritual" in D.SPELLS[e.spell].get_slice("Range:",0)
	if ritual: opts["Ritual"]=""
	if e.source=="Book only": return opts
	var free=grant_key(e)
	if left(h,free): opts["Free use • "+str(left(h,free))+" left"]=free
	if e.source=="Wild Companion" and left(h,"Wild Shape"): opts["Use Wild Shape"]="Wild Shape"
	if not e.level or e.source=="Spell Mastery" or (e.source=="Invocation" and not free):
		opts["At will"]=""
	if not e.level or e.source in ["Mystic Arcanum","Invocation"]: return opts
	for i in range(e.level,10):
		if left(h,slot(i)): opts["Level %d    /    %d left"%[i,left(h,slot(i))]]=slot(i)
	if left(h,PACT) and MC.pact(h)[0]>=e.level:
		opts["Pact Magic   /   level %d"%MC.pact(h)[0]]=PACT
	return opts

static func cast(h,e,payment):
	if payment not in cast_menu(h,e).values(): return "Unavailable"
	if payment and not spend(h,payment): return "No uses remaining."
	if "Concentration" in D.SPELLS[e.spell].get_slice("Duration:",1).get_slice("\n",0):
		h.effects["Concentration"]=e.spell
	h.recovery={}
	h.resting=false
	var level=e.level
	if payment==PACT: level=MC.pact(h)[0]
	if payment.begins_with("Spell slot"): level=int(payment.right(1))
	if payment and (payment==PACT or payment.begins_with("Spell slot")) and MC.lv(h,2)>=3 and e.spell in ["Cure Wounds","Healing Word","Mass Healing Word","Mass Cure Wounds","Heal","Prayer of Healing","Regenerate"]:
		return "Disciple of Life   /   +%d HP per target"%(2+level)
	return "Cast "+e.spell+("    /    Level "+str(level) if level else "")


static func health(h):
	return maxi(0,R.hp(h)-h.get("lost",0))

static func heal(h,amount):
	var before=health(h)
	h.lost=maxi(0,R.hp(h)-before-maxi(0,amount))
	return health(h)-before

static func temp(h,amount):
	h.temp=maxi(h.get("temp",0),amount)

static func hurt(h,amount):
	var shield=mini(h.get("temp",0),amount)
	h.temp=h.get("temp",0)-shield
	h.lost=mini(R.hp(h),h.get("lost",0)+amount-shield)
	if health(h)==0:
		h.effects.erase("Concentration")
		if not MC.lv(h,0) or MC.lv(h,0)<11: h.effects.erase("Rage")
	var warning=""
	if "Concentration" in h.effects and not (MC.lv(h,7)>=13 and h.effects.Concentration=="Hunter’s Mark"): warning="   /   Concentration DC %d"%clampi(amount/2,10,30)
	return "HP %d of %d"%[health(h),R.hp(h)]+warning

static func hit_dice(h):
	var result={}
	for part in MC.tracks(h):
		var d=R.HIT[part.kind]
		result[d]=result.get(d,0)+part.level
	return result

static func roll(n,die):
	var amount=0
	for j in range(n): amount+=randi_range(1,die)
	return amount

static func die(h):
	return int(D.TABLES[5][MC.lv(h,5)-1]["Martial Arts"].get_slice("d",1))

static func begin(h):
	h.effects.erase("Cunning Strike")
	h.effects.erase("Reckless Attack")
	h.effects.erase("Free Metamagic")
	if MC.lv(h,1)>=18: refund(h,"Bardic Inspiration",maxi(0,2-left(h,"Bardic Inspiration")))
	if MC.lv(h,5)>=15: refund(h,"Focus Points",maxi(0,4-left(h,"Focus Points")))
	if MC.lv(h,3)==20 and not left(h,"Wild Shape"): refund(h,"Wild Shape")
	if MC.lv(h,4)>=10: h.effects["Heroic Inspiration"]=true

static func techniques(h):
	var result={}
	var pal="Channel Divinity • Paladin"
	var cleric="Channel Divinity • Cleric"
	for p in MC.tracks(h):
		var n=p.level
		match p.kind:
			0:
				if n>=2: result["Reckless Attack"]=["",0]
				if n>=11 and health(h)==0 and "Rage" in h.effects: result["Relentless Rage"]=["",0]
				if n>=14 and not left(h,"Intimidating Presence"): result["Intimidating Presence"]=["Rage",1]
			1:
				if n>=3: result["Cutting Words"]=["Bardic Inspiration",1]
				if n>=14: result["Peerless Skill"]=["Bardic Inspiration",1]
			2:
				if n>=2:
					result["Divine Spark"]=[cleric,1]
					result["Turn Undead"]=[cleric,1]
				if n>=3: result["Preserve Life"]=[cleric,1]
			3:
				for form in p.choices.values():
					if form in A.Beasts.FORMS: result["Shape • "+form]=["Wild Shape",1]
				if n>=3: result["Land’s Aid"]=["Wild Shape",1]
				if n>=14: result["Nature’s Sanctuary"]=["Wild Shape",1]
			4:
				if n>=9 and h.weapon>=0 and R.ITEMS[h.weapon] in MC.options(h):
					for mastery in ["Push","Sap","Slow"]: result["Tactical Master • "+mastery]=["",0]
				if n>=2: result["Tactical Mind"]=["Second Wind",1]
				if n>=18 and health(h)>0 and 2*health(h)<=R.hp(h): result["Heroic Rally"]=["",0]
			5:
				if n>=2:
					for name in ["Flurry of Blows","Patient Defense","Step of the Wind"]: result[name]=["Focus Points",1]
				if n>=3: result["Redirect Attack"]=["Focus Points",1]
				if n>=5: result["Stunning Strike"]=["Focus Points",1]
				if n>=14: result["Disciplined Survivor"]=["Focus Points",1]
				if n>=17: result["Quivering Palm"]=["Focus Points",4]
				if n>=18: result["Superior Defense"]=["Focus Points",3]
			6:
				result["Cure Poison"]=["Lay On Hands",5]
				if n>=3:
					result["Divine Sense"]=[pal,1]
					result["Sacred Weapon"]=[pal,1]
				if n>=9: result["Abjure Foes"]=[pal,1]
				if n>=14: result["Restoring Touch"]=["Lay On Hands",5]
				if n>=20 and not left(h,"Holy Nimbus"): result["Holy Nimbus"]=[slot(5),1]
			8:
				if n>=5:
					for name in ["Poison","Trip","Withdraw"]: result[name]=["Sneak dice",1]
				if n>=9: result["Stealth Attack"]=["Sneak dice",1]
				if n>=14:
					result["Daze"]=["Sneak dice",2]
					result["Knock Out"]=["Sneak dice",6]
					result["Obscure"]=["Sneak dice",3]
			9:
				if n>=7 and not left(h,"Innate Sorcery"): result["Innate Sorcery"]=[SP,2]
				if n>=14 and not left(h,"Dragon Wings"): result["Dragon Wings"]=[SP,3]
				for opt in p.choices.values():
					if opt in D.OPTIONS[A.META]:
						var cost=int(D.OPTIONS[A.META][opt].split("Cost: ")[1].left(1))
						result[opt]=[SP,0 if n==20 and "Innate Sorcery" in h.effects and not "Free Metamagic" in h.effects else cost]
			10:
				if n>=3: result["Dark One’s Blessing"]=["",0]
				if n>=14 and not left(h,"Hurl Through Hell"): result["Hurl Through Hell"]=[PACT,1]
				if "Eldritch Smite" in p.choices.values(): result["Eldritch Smite"]=[PACT,1]
			11:
				if n>=14: result["Overchannel"]=["",0]
	return result

static func sneak(h):
	var amount=(MC.lv(h,8)+1)/2
	for cost in h.effects.get("Cunning Strike",{}).values(): amount-=cost
	return amount

static func technique(h,name):
	var data=techniques(h).get(name,[])
	if not data: return "Feature unavailable."
	var cost=data[1]
	if data[0]=="Sneak dice":
		var chosen=h.effects.get("Cunning Strike",{})
		if chosen.size()>=(2 if MC.lv(h,8)>=11 else 1) or name in chosen or sneak(h)<cost: return "Start a new strike or choose a cheaper effect."
		chosen[name]=cost
		h.effects["Cunning Strike"]=chosen
		return "%s   /   %dd6 left   /   DC %d"%[name,sneak(h),8+A.pb(h)+R.mod(h,1)]
	if cost and not spend(h,data[0],cost): return "Insufficient "+data[0]
	if name.begins_with("Tactical Master • "): h.effects["Tactical Master"]=name.get_slice(" • ",1)
	if name.begins_with("Shape • "):
		h.effects["Wild Shape"]=name.get_slice(" • ",1)
		temp(h,MC.lv(h,3))
	if name in ["Sacred Weapon","Superior Defense","Innate Sorcery","Dragon Wings","Holy Nimbus","Reckless Attack","Nature’s Sanctuary","Divine Sense"]: h.effects[name]=true
	if name in D.OPTIONS[A.META] and not cost: h.effects["Free Metamagic"]=true
	match name:
		"Relentless Rage":
			var dc=10+h.get("rage_attempts",0)*5
			h.rage_attempts=h.get("rage_attempts",0)+1
			var save=randi_range(1,20)+R.saves(h,2)
			if save>=dc: heal(h,2*MC.lv(h,0))
			else: h.effects.erase("Rage")
			return "Constitution %d vs DC %d   /   %d HP"%[save,dc,health(h)]
		"Divine Spark": return "%dd8 %+d healing or damage"%[1+int(MC.lv(h,2)>=7)+int(MC.lv(h,2)>=13)+int(MC.lv(h,2)>=18),R.mod(h,4)]
		"Preserve Life": return "Distribute %d HP among Bloodied targets."%(5*MC.lv(h,2))
		"Land’s Aid": return "%dd6 damage and healing"%(2+int(MC.lv(h,3)>=10)+int(MC.lv(h,3)>=14))
		"Tactical Mind": return "Add %d. Return the use if the check still fails."%randi_range(1,10)
		"Heroic Rally": heal(h,5+R.mod(h,2))
		"Flurry of Blows": return "%d unarmed strikes"%(3 if MC.lv(h,5)>=10 else 2)
		"Patient Defense":
			if MC.lv(h,5)>=10: temp(h,roll(2,die(h)))
		"Stunning Strike","Quivering Palm": return "%s   /   DC %d"%[name,8+A.pb(h)+R.mod(h,4)]
		"Dark One’s Blessing": temp(h,maxi(1,MC.lv(h,10)+R.mod(h,5)))
		"Eldritch Smite": return "Add %dd8 Force damage."%(1+MC.pact(h)[0])
		"Overchannel":
			h.overchannel=h.get("overchannel",0)+1
			return "Maximum damage." if h.overchannel==1 else "Maximum damage. Take %dd12 Necrotic per spell level."%h.overchannel
	return name+" applied."


const HEALING=["Cure Wounds","Healing Word","Heal","Mass Cure Wounds","Mass Healing Word","Prayer of Healing","Power Word Heal"]
static func healing(h,c,e,payment,targets):
	var message=cast(h,e,payment)
	if message=="Unavailable" or targets.is_empty(): return message
	var level=e.level
	if payment==PACT: level=MC.pact(h)[0]
	elif payment.begins_with("Spell slot"): level=int(payment.right(1))
	var paid=payment==PACT or payment.begins_with("Spell slot")
	var cleric=MC.lv(h,2)
	var value=R.mod(h,MC.ability(h,c))
	var n=2*level
	var sides=8
	match e.spell:
		"Healing Word": sides=4
		"Mass Healing Word":
			n=level-1
			sides=4
		"Mass Cure Wounds": n=level
		"Heal":
			value=70+(level-6)*10
			n=0
		"Prayer of Healing":
			n=level
			value=0
		"Power Word Heal":
			value=99999
			n=0
	value+=n*sides if cleric>=17 else roll(n,sides)
	if paid and cleric>=3: value+=2+level
	var amount=0
	var other=false
	for p in targets:
		if e.spell=="Prayer of Healing":
			if p.get("prayer",false): continue
			rest(p,false)
			p.prayer=true
		amount+=heal(p,value)
		if not is_same(p,h): other=true
	if other and paid and cleric>=6: amount+=heal(h,level+2)
	return "%s   /   %d HP restored"%[e.spell,amount]

static func check(h,i,save=false):
	var ability=i if save else R.SK_AB[i]
	var adv=false
	if "Rage" in h.effects:
		if not save and MC.lv(h,0)>=3 and i in [0,7,11,16,17] and R.mod(h,0)>=R.mod(h,ability): ability=0
		if ability==0: adv=true
	if save and i==1 and MC.lv(h,0)>=2: adv=true
	if not save and i==3 and MC.lv(h,4)>=3: adv=true
	var die_roll=roll(1,20)
	if adv: die_roll=maxi(die_roll,roll(1,20))
	if not save and MC.lv(h,8)>=7 and i in R.trained(h): die_roll=maxi(10,die_roll)
	var value=die_roll+(R.saves(h,i) if save else R.skill_bonus(h,i))
	if ability==0 and MC.lv(h,0)>=18: value=maxi(value,R.score(h,0))
	return "%s    /    d20 %d    /    Total %d"%[R.AB[i] if save else R.SK[i],die_roll,value]

static func intervention(h,spell):
	if "Rage" in h.effects or "Wild Shape" in h.effects: return "Cannot cast in this form."
	if h.get("divine_delay",0)>0 or not spend(h,"Divine Intervention"): return "Divine Intervention is unavailable."
	if spell=="Wish": h.divine_delay=roll(2,4)
	if "Concentration" in D.SPELLS[spell].get_slice("Duration:",1).get_slice("\n",0): h.effects.Concentration=spell
	return "Divine Intervention   /   "+spell
