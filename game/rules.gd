extends RefCounted
const MC=preload("res://multiclass.gd")
const A=preload("res://advance.gd")
const Magic = preload("res://magic.gd")
const CLASSES = ["Barbarian","Bard","Cleric","Druid","Fighter","Monk","Paladin","Ranger","Rogue","Sorcerer","Warlock","Wizard"]
const HIT = [12,8,8,8,10,8,10,10,8,6,8,6]
const GOLD = [75,90,110,50,155,50,150,150,100,50,100,55]
const ARMOR = [2,1,3,2,3,0,3,2,1,0,1,0]
const ARRAY = [[15,13,14,10,12,8],[8,14,12,13,10,15],[14,8,13,10,15,12],[8,12,14,13,15,10],[15,14,13,8,10,12],[12,15,13,10,14,8],[15,10,13,8,12,14],[12,15,13,8,14,10],[12,15,13,14,10,8],[10,13,14,8,12,15],[8,14,13,12,10,15],[8,12,13,15,14,10]]
const AB = ["Strength","Dexterity","Constitution","Intelligence","Wisdom","Charisma"]
const SPECIES = ["Dwarf","Halfling","Human","Elf","Gnome","Dragonborn","Goliath","Orc","Tiefling"]
const BG = ["Acolyte","Criminal","Sage","Soldier"]
const FEAT = ["Magic Initiate (Cleric)","Alert","Magic Initiate (Wizard)","Savage Attacker"]
const ORIGIN = [[3,4,5],[1,2,3],[2,3,4],[0,1,2]]
const PLUS = [[1,1,1],[2,1,0],[2,0,1],[1,2,0],[0,2,1],[1,0,2],[0,1,2]]
const SK = ["Acrobatics","Animal Handling","Arcana","Athletics","Deception","History","Insight","Intimidation","Investigation","Medicine","Nature","Perception","Performance","Persuasion","Religion","Sleight of Hand","Stealth","Survival"]
const SK_AB = [1,4,3,0,5,3,4,5,3,4,3,4,5,5,3,1,1,4]
const TRAIN = [[6,14],[15,16],[2,5],[3,7]]
const POOL = [[1,3,7,10,11,17],[],[5,6,9,13,14],[1,2,6,9,10,11,14,17],[0,1,3,5,6,7,13,11,17],[0,3,5,6,14,16],[3,6,7,9,13,14],[1,3,6,8,10,11,16,17],[0,3,4,6,7,8,11,13,15,16],[2,4,6,7,13,14],[2,4,5,7,8,10,14],[2,5,6,8,9,10,14]]
const D=preload("res://reference.gd")
const ITEMS=D.ITEMS
const PRICE=D.PRICE

const XP=[0,300,900,2700,6500,14000,23000,34000,48000,64000,85000,100000,120000,140000,165000,195000,225000,265000,305000,355000]

static func can_advance(h):
	var n=MC.total(h)
	return h.kind>=0 and n<20 and h.xp>=XP[n]

static func blank():
	return {"xp":0,"extra":{},"level":1,"picks":{},"choices":{},"memory":{},"preparation":{},"gender":"","chosen_bg":false,"alignment":-1,"hero":"","player":"","kind":-1,"race":-1,"bg":-1,"plus":0,"base":[15,14,13,12,10,8],"skills":[],"weapon":-1,"armor":-1,"shield":false,"pack":[],"active":false}

static func base_score(h,i):
	var k = ORIGIN[h.bg].find(i) if h.bg>=0 else -1
	return h.base[i]+(PLUS[h.plus][k] if k>=0 else 0)

static func form(h):
	return A.Beasts.FORMS.get(h.get("effects",{}).get("Wild Shape",""),{})

static func score(h,i):
	if i<3 and form(h): return form(h).scores[i]
	return h.scores[i] if h.has("scores") else base_score(h,i)

static func mod(h,i):
	return floori((score(h,i)-10)/2.0)

static func hp(h):
	var value=HIT[h.kind]
	for part in MC.tracks(h):
		value+=(part.level-int(part.kind==h.kind))*(1+HIT[part.kind]/2)
	return value+MC.total(h)*(floori((h.scores[2]-10)/2.0)+int(h.race==0))+(MC.lv(h,9) if MC.lv(h,9)>=3 else 0)

static func unarmored(h):
	var results={"Unarmored":10+mod(h,1)}
	if MC.lv(h,0): results["Barbarian"]=10+mod(h,1)+mod(h,2)
	if MC.lv(h,5) and not h.shield: results["Monk"]=10+mod(h,1)+mod(h,4)
	if MC.lv(h,9)>=3: results["Draconic"]=10+mod(h,1)+mod(h,5)
	return results

static func ac(h):
	if form(h):
		var base=form(h).ac
		if MC.lv(h,5): base=maxi(base,10+mod(h,1)+mod(h,4))
		if MC.lv(h,0): base=maxi(base,10+mod(h,1)+mod(h,2))
		if MC.lv(h,9)>=3: base=maxi(base,10+mod(h,1)+mod(h,5))
		return base
	var d = mod(h,1)
	var value = 10+d
	if h.armor>=0:
		var name=ITEMS[h.armor]
		value=int(D.ARMOR[name][0].get_slice(" ",0))
		if rank(name)==1: value+=d
		if rank(name)==2: value+=mini(2,d)
	else:
		var options=unarmored(h)
		value=options.get(h.get("ac_method",""),options.values().max())
	return value+2*int(h.shield)+int("Defense" in h.get("all_feats",h.get("feats",[])) and h.armor>=0)

static func funds(h):
	var gp = (GOLD[h.kind] if h.kind>=0 else 0)+(50 if h.bg>=0 else 0)
	if h.get("grant",false) and MC.total(h)>=5:
		gp+=(500+25*h.roll) if MC.total(h)<=10 else ((5000 if MC.total(h)<=16 else 20000)+250*h.roll)
	for i in h.pack+[h.weapon,h.armor,9 if h.shield else -1]:
		if i>=0: gp -= PRICE[i]
	return snappedf(gp,0.01)

static func limit(h):
	return {1:3,7:3,8:4}.get(h.kind,2)

static func pool(h):
	var options = range(18) if h.kind==1 else POOL[h.kind].duplicate()
	for i in TRAIN[h.bg]: options.erase(i)
	return options

static func missing(h):
	if h.hero.strip_edges().is_empty(): return "Name your character"
	if h.kind<0: return "Choose a class"
	if h.race<0: return "Choose a species"
	if h.alignment<0: return "Choose an alignment"
	if h.skills.size()<limit(h): return "Choose %d more class skills" % (limit(h)-h.skills.size())
	return ""

static func gear(h,i):
	var name=ITEMS[i]
	var old=-1
	var new_slot=""
	if name in D.WEAPONS:
		if not proficient(h,name): return "Requires training"
		if h.shield and two_handed(i): return "Remove shield"
		old=h.weapon
		new_slot="weapon"
	elif name in D.ARMOR:
		if armor_rank(h)<rank(name): return "Requires training"
		old=h.armor
		new_slot="armor"
	elif i==9:
		if not MC.shields(h): return "Requires training"
		if two_handed(h.weapon): return "Two hands full"
		if h.shield: old=9
	elif i in h.pack: old=i
	var cost=PRICE[i] if i!=old else 0
	var short=cost-funds(h)-(PRICE[old] if old>=0 else 0)
	if short>0.001: return "Short "+money(short)
	if new_slot:
		h[new_slot]=-1 if old==i else i
		if h.has("effects"):
			if new_slot=="weapon": h.effects.erase("Sacred Weapon")
			if new_slot=="armor" and h.armor>=0 and rank(name)==3: h.effects.erase("Rage")
	elif i==9: h.shield=not h.shield
	elif old==i: h.pack.erase(i)
	else: h.pack.append(i)
	return ""

static func rank(name):
	return ["","Light Armor","Medium Armor","Heavy Armor"].find(D.ARMOR[name][3])

static func two_handed(i):
	return i>=0 and "Two-Handed" in D.WEAPONS[ITEMS[i]][1]

static func proficient(h,name):
	var w=D.WEAPONS[name]
	if "Simple" in w[3]: return true
	var opts=MC.options(h)
	if MC.lv(h,0) or MC.lv(h,4) or MC.lv(h,6) or MC.lv(h,7) or "Protector" in opts or "Warden" in opts: return true
	if h.kind==8 and ("Light" in w[1] or "Finesse" in w[1]): return true
	if "Pact of the Blade" in opts and "Melee" in w[3]: return true
	return h.kind==5 and "Light" in w[1] and "Melee" in w[3]

static func martial_arts(h):
	if not MC.lv(h,5) or h.armor>=0 or h.shield: return false
	if h.weapon<0: return true
	var w=D.WEAPONS[ITEMS[h.weapon]]
	return "Melee" in w[3] and ("Simple" in w[3] or "Light" in w[1])

static func money(value):
	return str(roundi(value))+" gp" if is_equal_approx(float(roundi(value)),float(value)) else "%.2f gp"%value

static func attack(h):
	var name=ITEMS[h.weapon]
	var data=D.WEAPONS[name]
	var ranged="Ranged" in data[3]
	var m=mod(h,1 if ranged else 0)
	if martial_arts(h) or "Finesse" in data[1]: m=maxi(m,mod(h,1))
	if "Pact of the Blade" in MC.options(h) and not ranged: m=maxi(m,mod(h,5))
	var hit=m+A.pb(h)+2*int(ranged and "Archery" in h.all_feats)
	var damage=data[0]
	if martial_arts(h):
		var die=D.TABLES[5][MC.lv(h,5)-1]["Martial Arts"]
		if int(die.split("d")[1])>int(damage.get_slice(" ",0).get_slice("d",1)): damage=die+" "+damage.get_slice(" ",1)
	var effects=h.get("effects",{})
	if "Sacred Weapon" in effects and not ranged: hit+=maxi(1,mod(h,5))
	var extra=0
	if "Rage" in effects and MC.lv(h,0) and m==mod(h,0) and not ranged: extra=int(D.TABLES[0][MC.lv(h,0)-1]["Rage Damage"])
	var result="%+d to hit   •   %s %+d" % [hit,damage,m+extra]
	if MC.lv(h,6)>=11 and not ranged: result+=" +1d8 Radiant"
	if name in MC.options(h): result+="   •   "+effects.get("Tactical Master",data[2])
	if "Heavy" in data[1] and score(h,1 if ranged else 0)<13: result+="   •   Disadvantage"
	return result

static func saves(h,i):
	var known=i in [[0,2],[1,5],[4,5],[3,4],[0,2],[0,1],[4,5],[0,1],[1,3],[2,5],[4,5],[3,4]][h.kind]
	if MC.lv(h,5)>=14: known=true
	if MC.lv(h,8)>=15 and i in [4,5]: known=true
	var aura=maxi(1,mod(h,5)) if MC.lv(h,6)>=6 else 0
	var value=mod(h,i)+int(known)*A.pb(h)
	if form(h) and form(h).saves[i]>floori((form(h).scores[i]-10)/2.0): value=maxi(value,form(h).saves[i])
	return value+aura


const ALIGN = ["Lawful Good","Neutral Good","Chaotic Good","Lawful Neutral","Neutral","Chaotic Neutral","Lawful Evil","Neutral Evil","Chaotic Evil"]
const BACK = [3,0,0,2,3,0,3,3,2,0,2,2]
const KIT = [[3,9],[0,5],[1,7,9,16],[1,5,9],[3,8,9],[0],[3,8,9,16],[3,7,9],[2,6],[0,15],[0,5,15],[0,15]]
const PICKS = [[11,17],[13,12,4],[9,13],[11,17],[11,17],[0,6],[13,6],[11,17,10],[8,11,0,4],[13,4],[4,7],[8,6]]

static func train(h):
	for i in PICKS[h.kind]+pool(h):
		if h.skills.size()>=limit(h): break
		if i in pool(h) and i not in h.skills: h.skills.append(i)

static func armor_rank(h):
	return MC.armor(h)

static func build(h,c):
	A.init(h)
	h.kind=c
	h.lost=0
	h.temp=0
	h.used_dice={}
	h.overchannel=0
	h.resting=false
	h.extra={}
	h.spent={}
	h.bonus_slots={}
	h.recovery={}
	h.effects={}
	h.training={}
	h.remembered={}
	h.grant=false
	h.picks={}
	h.choices={}
	h.memory={}
	h.preparation={}
	if not h.get("chosen_bg",false): h.bg=BACK[c]
	h.base=ARRAY[c].duplicate()
	h.plus=0
	h.skills=[]
	train(h)
	h.weapon=-1
	h.magic=[]
	h.armor=-1
	h.shield=false
	h.pack=[]
	for i in KIT[c]+[10,11]: gear(h,i)
	refresh(h)

static func background(h,i,explicit=true):
	h.bg=i
	h.chosen_bg=explicit
	h.plus=0
	h.skills=[]
	train(h)
	refresh(h)

static func raw(h):
	return range(6).map(func(i): return base_score(h,i))

static func refresh(h):
	if h.kind<0: return
	var scores=raw(h)
	var feats=[]
	var levels=0
	var parts=MC.tracks(h)
	for p in parts:
		p.prior=feats.duplicate()
		p.preceding=levels
		p.style_access=MC.lv(h,4)>0 or MC.lv(h,6)>=2 or MC.lv(h,7)>=2
		p.spell_access=MC.shared(h).size()>0
		if p.kind==10 and not p.has("magic"): p.magic=[]
		A.normalize(p)
		p.advancement=A.resolve(p,scores)
		scores=p.scores.duplicate()
		levels+=p.level
		feats.append_array(p.feats)
		Magic.build(p,CLASSES)
		Magic.restore_book(p)
	h.scores=scores
	if form(h) and h.effects["Wild Shape"] not in MC.options(h): h.effects.erase("Wild Shape")
	h.all_feats=feats
	if not h.has("training"): h.training={}
	training(h)
	if not MC.shields(h): h.shield=false
	if h.armor>=0 and armor_rank(h)<rank(ITEMS[h.armor]): h.armor=-1
	if h.weapon>=0 and not proficient(h,ITEMS[h.weapon]): h.weapon=-1


static func upgrade(h):
	for key in ["spent","effects","recovery","bonus_slots"]:
		if not h.has(key): h[key]={}
	if not h.has("extra"): h.extra={}
	A.init(h)
	if not h.has("xp"): h.xp=XP[clampi(MC.total(h)-1,0,19)]
	if not h.has("gender"): h.gender=""
	if not h.has("preparation"): h.preparation={}
	if not h.has("alignment"): h.alignment=4 if h.active else -1
	if not h.has("chosen_bg"):
		h.chosen_bg=false
		if h.bg==1 and h.kind in [5,7,8]:
			h.bg=BACK[h.kind]
			h.skills=[]
	if h.kind<0: return
	if h.bg<0:
		build(h,h.kind)
		return
	train(h)
	if h.has("magic") and h.magic.size() and not h.magic[0].has("key"):
		var counts={}
		for e in h.magic:
			if not e.list: continue
			var prefix="spell"
			if e.source=="Class": prefix="can"
			if e.source=="Magic Initiate": prefix="init"+e.list
			var key=prefix+str(counts.get(prefix,0))
			if e.source=="High Elf": key="elf"
			h.memory[key]=e.spell
			counts[prefix]=counts.get(prefix,0)+1
	refresh(h)

static func skill_groups(h):
	var groups={}
	for j in range(limit(h)): groups["Class skill "+str(j+1)]=pool(h)
	if h.race==3: groups["Keen Senses"]=[11,6,17]
	if h.race==2: groups["Skillful"]=range(18)
	for c in h.get("extra",{}):
		if c in [1,7,8]: groups[CLASSES[c]+" skill"]=range(18) if c==1 else POOL[c].duplicate()
	if MC.lv(h,0)>=3: groups["Primal Knowledge"]=POOL[0].duplicate()
	if MC.lv(h,1)>=3:
		for j in range(3): groups["College of Lore "+str(j+1)]=range(18)
	for j in range(3*h.all_feats.count("Skilled")): groups["Skilled "+str(j+1)]=range(18+D.TOOLS.size())
	return groups

static func training(h):
	var result={}
	var used=TRAIN[h.bg].duplicate()
	var groups=skill_groups(h)
	for key in groups:
		var opts=groups[key].filter(func(i):return i not in used)
		if not opts: continue
		var selection=h.training.get(key,-1)
		if selection not in opts and key.begins_with("Class skill"):
			var j=int(key.right(1))-1
			if h.skills.size()>j: selection=h.skills[j]
		if selection not in opts: selection=opts[0]
		result[key]=selection
		used.append(selection)
	var count=2*int(MC.lv(h,1)>=2)+2*int(MC.lv(h,1)>=9)
	count+=int(MC.lv(h,7)>=2)+2*int(MC.lv(h,7)>=9)
	count+=2*int(MC.lv(h,8)>=1)+2*int(MC.lv(h,8)>=6)
	var possible=(result.values()+TRAIN[h.bg]).filter(func(i):return i<18)
	for j in range(-int(MC.lv(h,11)>=2),count):
		var key="Expertise • Scholar" if j<0 else "Expertise "+str(j+1)
		var eligible=possible if j>=0 else possible.filter(func(i):return i in [2,5,8,9,10,14])
		if not eligible: continue
		var pick=h.training.get(key,-1)
		if pick not in eligible: pick=eligible[0]
		result[key]=pick
		possible.erase(pick)
	h.proficiencies=result

static func trained(h):
	var result=TRAIN[h.bg].duplicate()
	for i in h.proficiencies.values():
		if i<18 and i not in result: result.append(i)
	return result

static func expert(h):
	var result=[]
	for key in h.proficiencies:
		if key.begins_with("Expertise"): result.append(h.proficiencies[key])
	return result

static func skill_choices(h,key):
	var is_expert=key.begins_with("Expertise")
	var options=trained(h) if is_expert else skill_groups(h)[key].duplicate()
	if key=="Expertise • Scholar": options=options.filter(func(i): return i in [2,5,8,9,10,14])
	if not is_expert:
		for i in TRAIN[h.bg]: options.erase(i)
	for other in h.proficiencies:
		if other!=key and other.begins_with("Expertise")==is_expert: options.erase(h.proficiencies[other])
	return options


static func skill_bonus(h,i):
	var value=mod(h,SK_AB[i])
	if MC.lv(h,0)>=3 and "Rage" in h.get("effects",{}) and i in [0,7,11,16,17]: value=maxi(value,mod(h,0))
	if i in trained(h): value+=A.pb(h)*(2 if i in expert(h) else 1)
	elif MC.lv(h,1)>=2: value+=A.pb(h)/2
	if ("Thaumaturge" in MC.options(h) and i in [2,14]) or ("Magician" in MC.options(h) and i in [2,10]):
		value+=maxi(1,mod(h,4))
	if form(h): value=maxi(value,form(h).skills.get(SK[i],value))
	return value

static func add_class(h,c):
	if c<0 or c>=12 or MC.lv(h,c): return "Class already selected."
	if MC.total(h)>=20: return "Reduce a class level first. Total level is capped at 20."
	var need=MC.req(h,c)
	if need: return "Requires "+need+". Use Adjust abilities."
	h.extra[c]=MC.part(c)
	refresh(h)
	return ""

static func resize(h,c,n):
	if n<0 or (c==h.kind and n==0) or not MC.lv(h,c): return "Invalid class level."
	if MC.total(h)-MC.lv(h,c)+n>20: return "Total character level cannot exceed 20."
	var copy=h.duplicate(true)
	if c==copy.kind: copy.level=n
	elif n==0: copy.extra.erase(c)
	else: copy.extra[c].level=n
	refresh(copy)
	if funds(copy)<-0.001: return "Return purchases before reducing starting gold."
	if not MC.valid(copy): return "A required ability would fall below 13."
	if n<MC.lv(h,c):
		copy.effects={}
		copy.recovery={}
	h.merge(copy,true)
	return ""


static func tools(h):
	var known=[]
	if h.bg in [0,2]: known.append("Calligrapher’s Supplies")
	if h.bg==1 or MC.lv(h,8): known.append("Thieves’ Tools")
	if h.kind==3: known.append("Herbalism Kit")
	for p in MC.tracks(h):
		for key in p.choices:
			if key.begins_with("Instrument") or key in ["Monk tool","Gaming set"]: known.append(p.choices[key])
	for i in h.proficiencies.values():
		if i>=18: known.append(D.TOOLS[i-18])
	return known

static func speed(h):
	if form(h): return int(form(h).speed.get_slice(" ",0))
	var result=35 if h.race==6 or "Wood Elf" in MC.options(h) else 30
	var heavy=h.armor>=0 and rank(ITEMS[h.armor])==3
	if not heavy:
		if MC.lv(h,0)>=5: result+=10
		if MC.lv(h,7)>=6: result+=10
	if h.armor<0 and not h.shield and MC.lv(h,5)>=2:
		result+=int(D.TABLES[5][MC.lv(h,5)-1]["Unarmored Movement"].get_slice(" ",0))
	if heavy and int(D.ARMOR[ITEMS[h.armor]][1])>score(h,0): result-=10
	if "Large Form" in h.effects: result+=10
	return result
