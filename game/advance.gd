extends RefCounted
const Beasts=preload("res://beasts.gd")
const MC=preload("res://multiclass.gd")
const D=preload("res://reference.gd")
const PRIORITY=[0,5,4,4,0,1,0,1,1,5,5,3]
const STYLES=["Defense","Archery","Great Weapon Fighting","Two-Weapon Fighting"]
const ORIGINS=["Alert","Magic Initiate • Cleric","Magic Initiate • Druid","Magic Initiate • Wizard","Savage Attacker","Skilled"]
const BG=["Magic Initiate • Cleric","Alert","Magic Initiate • Wizard","Savage Attacker"]
const ASI="Ability Score Improvement"
const META="Metamagic Options"
const INV="Eldritch Invocation Options"
const INSTRUMENTS=["Lute","Flute","Drum","Bagpipes","Dulcimer","Horn","Lyre","Pan Flute","Shawm","Viol"]
const LANDS=["Arid","Polar","Temperate","Tropical"]

static func init(h):
	if not h.has("level"): h.level=1
	if not h.has("picks"): h.picks={}
	if not h.has("choices"): h.choices={}
	if not h.has("memory"): h.memory={}

static func row(h):
	return D.TABLES[h.kind][h.level-1]

static func pb(h):
	return 2+(MC.total(h)-1)/4

static func slots(h):
	var r=row(h)
	var result=[]
	if h.kind==10:
		return [int(r["Slot Level"]),int(r["Spell Slots"])]
	for n in range(1,10):
		if int(r.get(str(n),"0"))>0: result.append(int(r[str(n)]))
	return result

static func cap(h):
	return slots(h)[0] if h.kind==10 else slots(h).size()

static func slot_text(h):
	if h.kind==10: return "%d Pact slots at level %d" % [slots(h)[1],cap(h)]
	return "Slots    "+ "  /  ".join(slots(h).map(func(x):return str(x))) if cap(h)>0 else "No class slots"

static func feat_key(name):
	return name.split(" • ")[0]

static func feat_slots(h):
	var result=[]
	if h.race==2: result.append("Human")
	for opt in h.choices.values():
		if opt.begins_with("Lessons of the First Ones"): result.append("Lessons "+opt.right(1))
	for n in range(1,h.level+1):
		var f=D.TABLES[h.kind][n-1]["Class Features"]
		if "Fighting Style" in f: result.append("Style "+str(n))
		if h.kind==4 and n==7: result.append("Style 7")
		if "Ability Score Improvement" in f or n==19: result.append("Level "+str(n))
	return result

static func feat_menu(h,key,prior,scores):
	var opts=ORIGINS.duplicate()
	if key.begins_with("Style"):
		opts=STYLES.duplicate()
		if h.kind==6: opts.append("Blessed Warrior")
		if h.kind==7: opts.append("Druidic Warrior")
	elif key.begins_with("Level"):
		opts.push_front(ASI)
		if maxi(scores[0],scores[1])>=13: opts.append("Grappler")
		if h.get("style_access",h.kind in [4,6,7]): opts.append_array(STYLES)
		if key=="Level 19" or int(key.split(" ")[1])+h.get("preceding",0)>=19:
			for feat in D.FEATS:
				if feat.begins_with("Boon") and (feat!="Boon of Spell Recall" or h.get("spell_access",h.kind in [1,2,3,6,7,9,11])): opts.append(feat)
	if key.begins_with("Lessons"):
		opts=opts.filter(func(feat):return feat_key(feat) not in h.get("lesson_keys",[]))
	for old in prior:
		if old not in [ASI,"Skilled"]: opts.erase(old)
	if not opts: opts.append("Skilled")
	return opts

static func increments(name,scores,primary):
	var opts=[]
	if name==ASI:
		for i in range(6):
			for j in range(i,6):
				if scores[i]<20 and scores[j]<20 and (i!=j or scores[i]<19): opts.append([i,j])
	elif name=="Grappler" or name.begins_with("Boon"):
		var allowed=range(6)
		if name in ["Grappler","Boon of Irresistible Offense"]: allowed=[0,1]
		if name=="Boon of Spell Recall": allowed=[3,4,5]
		for i in allowed:
			if scores[i]<(20 if name=="Grappler" else 30): opts.append([i])
	if opts.is_empty(): opts.append([])
	var order=[primary,2,1,4,0,3,5]
	var best=-1
	var choice=opts[0]
	for option in opts:
		var weight=0
		for stat in option: weight+=10-order.find(stat)
		if weight>best:
			best=weight
			choice=option
	opts.erase(choice)
	opts.push_front(choice)
	return opts

static func resolve(h,base):
	var scores=base.duplicate()
	var feats=[] if h.get("secondary",false) else [BG[h.bg]]
	var details={}
	h.lesson_keys=[]
	for key in feat_slots(h):
		var opts=feat_menu(h,key,h.get("prior",[])+feats,scores)
		var pref=h.picks.get(key,{})
		var name=pref.get("name","")
		if name not in opts:
			name="Boon of Fate" if key=="Level 19" and "Boon of Fate" in opts else opts[0]
		var allocations=increments(name,scores,PRIORITY[h.kind])
		var points=pref.get("points",[])
		if points not in allocations: points=allocations[0]
		details[key]={"name":name,"points":points,"menu":opts,"before":scores.duplicate()}
		if key.begins_with("Lessons"): h.lesson_keys.append(feat_key(name))
		feats.append(name)
		for i in points: scores[i]+=1
	if h.level==20 and h.kind in [0,5]:
		for i in ([0,2] if h.kind==0 else [1,4]): scores[i]=mini(25,scores[i]+4)
	h.scores=scores
	h.feats=feats
	return details

static func option_groups(h):
	var out={}
	var c=h.kind
	var l=h.level
	if c in [0,4,6,7,8]:
		var arms=[]
		if h.weapon>=0 and not (c==0 and "Ranged" in D.WEAPONS[D.ITEMS[h.weapon]][3]): arms.append(D.ITEMS[h.weapon])
		for name in D.WEAPONS:
			var data=D.WEAPONS[name]
			if c==0 and "Ranged" in data[3]: continue
			if c==8 and "Martial" in data[3] and "Finesse" not in data[1] and "Light" not in data[1]: continue
			if name not in arms: arms.append(name)
		for j in range(int(row(h).get("Weapon Mastery","2"))): out["Mastery "+str(j+1)]=arms
	if c==2:
		out["Divine Order"]=["Protector","Thaumaturge"]
		if l>=7: out["Blessed Strikes"]=["Divine Strike","Potent Spellcasting"]
	if c==3:
		if l>=2:
			var animals=["Rat","Riding Horse","Spider","Wolf"]
			for animal in Beasts.FORMS:
				if Beasts.FORMS[animal].unlock<=l and animal not in animals: animals.append(animal)
			for j in range(4+2*int(l>=4)+2*int(l>=8)): out["Wild Shape "+str(j+1)]=animals
		out["Primal Order"]=["Warden","Magician"]
		if l>=3: out["Circle land"]=LANDS
		if l>=7: out["Elemental Fury"]=["Primal Strike","Potent Spellcasting"]
	if c==7:
		if l>=3: out["Hunter’s Prey"]=["Colossus Slayer","Horde Breaker"]
		if l>=7: out["Defensive Tactics"]=["Escape the Horde","Multiattack Defense"]
	if c==9:
		if l>=6: out["Elemental Affinity"]=["Fire","Cold","Lightning","Acid","Poison"]
		for j in range(2*int(l>=2)+2*int(l>=10)+2*int(l>=17)):
			out["Metamagic "+str(j+1)]=D.OPTIONS[META].keys()
	if c==10:
		var options=["Eldritch Mind"]
		for name in D.OPTIONS[INV]:
			var body=D.OPTIONS[INV][name]
			if body.begins_with("Prerequisite: Level ") and int(body.split("Level ")[1].split("+")[0])>l: continue
			if name in ["Agonizing Blast","Repelling Blast","Eldritch Spear"]:
				for e in h.get("magic",[]):
					if e.level or e.source not in ["Class","Pact of the Tome"]: continue
					var desc=D.SPELLS[e.spell]
					if not "Cantrip Upgrade" in desc or e.spell=="Spare the Dying": continue
					if name=="Eldritch Spear" and int(desc.get_slice("Range: ",1).get_slice(" ",0))<10: continue
					if name=="Repelling Blast" and not "attack" in desc.to_lower(): continue
					options.append(name+" • "+e.spell)
			elif name=="Lessons of the First Ones":
				for i in range(1,5): options.append(name+" • "+str(i))
			elif name!="Eldritch Mind": options.append(name)
		for j in range(int(row(h)["Eldritch Invocations"])): out["Invocation "+str(j+1)]=options
		if l>=10: out["Fiendish Resilience"]=["Acid","Bludgeoning","Cold","Fire","Lightning","Necrotic","Piercing","Poison","Psychic","Radiant","Slashing","Thunder"]
	if c==1:
		for j in range(1 if h.get("secondary",false) else 3): out["Instrument "+str(j+1)]=INSTRUMENTS
	if c==5 and not h.get("secondary",false): out["Monk tool"]=D.TOOLS.slice(0,17)+INSTRUMENTS
	if h.bg==3: out["Gaming set"]=["Dice","Dragonchess","Playing Cards","Three-Dragon Ante"]
	if h.race==3: out["Elven Lineage"]=["High Elf","Drow","Wood Elf"]
	if h.race==4: out["Gnomish Lineage"]=["Forest Gnome","Rock Gnome"]
	if h.race==5: out["Draconic Ancestry"]=["Black","Blue","Brass","Bronze","Copper","Gold","Green","Red","Silver","White"]
	if h.race==6: out["Giant Ancestry"]=["Cloud Giant","Fire Giant","Frost Giant","Hill Giant","Stone Giant","Storm Giant"]
	if h.race==8: out["Fiendish Legacy"]=["Infernal","Abyssal","Chthonic"]
	return out

static func requires(name):
	if name in ["Thirsting Blade","Eldritch Smite","Lifedrinker"]: return "Pact of the Blade"
	if name=="Devouring Blade": return "Thirsting Blade"
	if name=="Gift of the Protectors": return "Pact of the Tome"
	if name=="Investment of the Chain Master": return "Pact of the Chain"
	return ""

static func option_menu(h,key):
	var available=option_groups(h)[key].duplicate()
	for other in h.choices:
		if other!=key: available.erase(h.choices[other])
		if requires(h.choices[other]) and requires(h.choices[other])==h.choices.get(key,"") and h.choices[key] in available:
			return [h.choices[key]]
	return available.filter(func(n): return requires(n)=="" or requires(n) in h.choices.values())

static func normalize(h):
	var groups=option_groups(h)
	if not h.has("remembered"): h.remembered={}
	h.remembered.merge(h.choices,true)
	var existing=h.remembered.duplicate()
	h.choices={}
	for key in groups:
		var old=existing.get(key,"")
		if old in groups[key] and old not in h.choices.values(): h.choices[key]=old
	for k in range(3):
		for key in groups:
			var options=option_menu(h,key)
			if h.choices.get(key,"") not in options: h.choices[key]=options[0]
