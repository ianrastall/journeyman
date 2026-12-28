extends RefCounted
const Ref = preload("res://reference.gd")
const DEFAULT = [
	[[],[]],
	[["Vicious Mockery","Mage Hand"],["Healing Word","Dissonant Whispers","Faerie Fire","Sleep"]],
	[["Guidance","Sacred Flame","Spare the Dying"],["Bless","Cure Wounds","Guiding Bolt","Healing Word"]],
	[["Produce Flame","Guidance"],["Entangle","Goodberry","Healing Word","Faerie Fire"]],
	[[],[]],[[],[]],
	[[],["Bless","Cure Wounds"]],
	[[],["Goodberry","Ensnaring Strike"]],
	[[],[]],
	[["Fire Bolt","Mage Hand","Ray of Frost","Shocking Grasp"],["Magic Missile","Shield"]],
	[["Eldritch Blast","Mage Hand"],["Hex","Hellish Rebuke"]],
	[["Light","Mage Hand","Ray of Frost"],["Magic Missile","Mage Armor","Sleep","Thunderwave","Detect Magic","Feather Fall"]]
]
const ABILITY=[-1,5,4,4,-1,-1,5,4,-1,5,5,3]
const A=preload("res://advance.gd")
const SUB_GRANTS={
	1:{20:["Power Word Heal","Power Word Kill"]},
	2:{3:["Aid","Bless","Cure Wounds","Lesser Restoration"],5:["Mass Healing Word","Revivify"],7:["Aura of Life","Death Ward"],9:["Greater Restoration","Mass Cure Wounds"]},
	3:{1:["Speak with Animals"],2:["Find Familiar"]},
	6:{2:["Divine Smite"],3:["Protection from Evil and Good","Shield of Faith"],5:["Find Steed","Aid","Zone of Truth"],9:["Beacon of Hope","Dispel Magic"],13:["Freedom of Movement","Guardian of Faith"],17:["Commune","Flame Strike"]},
	7:{1:["Hunter’s Mark"]},
	9:{3:["Alter Self","Chromatic Orb","Command","Dragon’s Breath"],5:["Fear","Fly"],7:["Arcane Eye","Charm Monster"],9:["Legend Lore","Summon Dragon"]},
	10:{3:["Burning Hands","Command","Scorching Ray","Suggestion"],5:["Fireball","Stinking Cloud"],7:["Fire Shield","Wall of Fire"],9:["Geas","Insect Plague","Contact Other Plane"]}
}
const LAND={
	"Arid":["Blur","Burning Hands","Fire Bolt","Fireball","Blight","Wall of Stone"],
	"Polar":["Fog Cloud","Hold Person","Ray of Frost","Sleet Storm","Ice Storm","Cone of Cold"],
	"Temperate":["Misty Step","Shocking Grasp","Sleep","Lightning Bolt","Freedom of Movement","Tree Stride"],
	"Tropical":["Acid Splash","Ray of Sickness","Web","Stinking Cloud","Polymorph","Insect Plague"]
}
const LINEAGES={"High Elf":["","Detect Magic","Misty Step"],"Wood Elf":["Druidcraft","Longstrider","Pass without Trace"],"Drow":["Dancing Lights","Faerie Fire","Darkness"],"Infernal":["Fire Bolt","Hellish Rebuke","Darkness"],"Abyssal":["Poison Spray","Ray of Sickness","Hold Person"],"Chthonic":["Chill Touch","False Life","Ray of Enfeeblement"]}
const INVOKE={"Armor of Shadows":"Mage Armor","Ascendant Step":"Levitate","Fiendish Vigor":"False Life","Mask of Many Faces":"Disguise Self","Master of Myriad Forms":"Alter Self","Misty Visions":"Silent Image","One with Shadows":"Invisibility","Otherworldly Leap":"Jump","Pact of the Chain":"Find Familiar","Visions of Distant Realms":"Arcane Eye","Whispers of the Grave":"Speak with Dead","Gift of the Depths":"Water Breathing"}
const BOOK=["Prepared","Book only"]
static func tier(spell):
	var desc=Ref.SPELLS[spell]
	return int(desc[6]) if desc.begins_with("Level ") else 0

static func names(h):
	return h.magic.map(func(entry): return entry.spell)

static func grant(h,spell,source):
	if spell and spell in Ref.SPELLS:
		h.magic.append({"spell":spell,"level":tier(spell),"source":source,"list":"","key":"","low":0,"high":0,"filter":""})

static func pool(e):
	var result={}
	for school in e.list.split("/"):
		for i in range(e.low,e.high+1):
			for spell in Ref.LISTS[school][i]:
				var body=Ref.SPELLS[spell]
				if e.filter=="ritual" and "Ritual" not in body.split("Range:")[0]: continue
				if e.filter=="evocation" and "Evocation" not in body.get_slice("\n",0): continue
				if e.filter=="action" and "Casting Time: Action" not in body: continue
				result[spell]=true
	return result.keys()

static func pick(h,key,source,school,low,high,preferred="",filter_=""):
	var e={"key":key,"source":source,"list":school,"low":low,"high":high,"filter":filter_}
	var options=pool(e)
	var used=names(h)
	var reserved=h.memory.values()
	var chosen=h.memory.get(key,"")
	if chosen not in options and preferred in reserved: preferred=""
	if chosen not in options or chosen in used: chosen=preferred
	if chosen not in options or chosen in used:
		chosen=""
		for i in range(high,low-1,-1):
			for spell in options:
				if spell not in used and spell not in reserved and tier(spell)==i:
					chosen=spell
					break
			if chosen: break
	if not chosen:
		for spell in options:
			if spell not in used:
				chosen=spell
				break
	if not chosen: return
	e.spell=chosen
	e.level=tier(chosen)
	h.magic.append(e)

static func build(h,classes):
	h.magic=[]
	if h.kind<0: return
	var c=h.kind
	var l=h.level
	var r=A.row(h)
	var cap=A.cap(h)
	var school=classes[c]
	var grants=SUB_GRANTS.get(c,{})
	for level in grants:
		if l>=level:
			for spell in grants[level]:
				grant(h,spell,"Always prepared" if spell!="Find Familiar" else "Wild Companion")
	if c==3 and l>=3:
		for spell in LAND[h.choices["Circle land"]].slice(0,mini(6,3+(l-3)/2)):
			grant(h,spell,"Circle spells")
	for name in h.choices.values():
		if name in LINEAGES:
			var group=LINEAGES[name]
			grant(h,group[0],name)
			if A.MC.total(h)>=3: grant(h,group[1],name)
			if A.MC.total(h)>=5: grant(h,group[2],name)
		if name in INVOKE: grant(h,INVOKE[name],"Invocation")
	if h.race==8: grant(h,"Thaumaturgy","Otherworldly")
	if h.race==4:
		if "Forest Gnome" in h.choices.values():
			grant(h,"Minor Illusion","Forest Gnome")
			grant(h,"Speak with Animals","Forest Gnome")
		else:
			grant(h,"Mending","Rock Gnome")
			grant(h,"Prestidigitation","Rock Gnome")
	if "High Elf" in h.choices.values(): pick(h,"elf","High Elf","Wizard",0,0,"Prestidigitation")
	for feat in h.feats:
		if feat.begins_with("Magic Initiate"):
			var src=feat.split(" • ")[1]
			var defaults={"Cleric":["Guidance","Light","Bless"],"Wizard":["Minor Illusion","Prestidigitation","Shield"],"Druid":["Druidcraft","Guidance","Goodberry"]}[src]
			for j in range(3):
				pick(h,"init"+src+str(j),"Magic Initiate",src,j/2,j/2,defaults[j])
		if feat in ["Blessed Warrior","Druidic Warrior"]:
			for j in range(2): pick(h,"style"+str(j),feat,"Cleric" if c==6 else "Druid",0,0)
	if "Pact of the Tome" in h.choices.values():
		for j in range(5):
			pick(h,"tome"+str(j),"Pact of the Tome","/".join(Ref.LISTS.keys()),j/3,j/3,"","ritual" if j>=3 else "")
	if c==1 and l>=6:
		for j in range(2): pick(h,"lore"+str(j),"College of Lore","Cleric/Druid/Wizard",0,cap)
	if c==10:
		for i in range(6,10):
			if l>=2*i-1: pick(h,"arc"+str(i),"Mystic Arcanum",school,i,i)
	if not cap: return
	var cantrips=int(r.get("Cantrips","0"))+int("Magician" in h.choices.values() or "Thaumaturge" in h.choices.values())
	for j in range(cantrips):
		pick(h,"can"+str(j),"Class",school,0,0,DEFAULT[c][0][j] if j<DEFAULT[c][0].size() else "")
	if c==11 and l>=18:
		for j in [1,2]: pick(h,"master"+str(j),"Spell Mastery",school,j,j,"","action")
		if l>=20:
			for j in range(2): pick(h,"sign"+str(j),"Signature Spells",school,3,3)
	var prepared=int(r["Prepared Spells"])
	var total=prepared
	if c==11:
		total=4+2*l-int(l>=18)*2-int(l>=20)*2
		if l>=3:
			for j in range(cap):
				var top=mini(cap,maxi(2,j+1))
				pick(h,"savant"+str(j),"Book only",school,1,top,"","evocation")
	if c==1 and l>=10: school="Bard/Cleric/Druid/Wizard"
	# Restore deliberate choices before filling remaining positions.
	for requested in [true,false]:
		for j in range(total):
			var key="spell"+str(j)
			if h.memory.has(key)!=requested: continue
			var pref=DEFAULT[c][1][j] if j<DEFAULT[c][1].size() else ""
			var ceiling=cap
			if not requested and not pref: ceiling=maxi(1,cap-(j-DEFAULT[c][1].size())%cap)
			var previous=h.magic.size()
			pick(h,key,"Prepared" if j<prepared else "Book only",school,1,ceiling,pref)
			if h.magic.size()==previous: pick(h,key,"Prepared" if j<prepared else "Book only",school,1,cap)
			if h.magic.size()>previous: h.magic[-1].high=cap

static func choices(h,index):
	var e=h.magic[index]
	if not e.list: return []
	var used=names(h)
	var options=[]
	for spell in pool(e):
		if spell not in used: options.append(spell)
	if h.kind==11 and e.source in BOOK:
		for other in h.magic:
			if other.source in BOOK and other.source!=e.source:
				options.push_front(other.spell)
	return options

static func replace_spell(h,index,spell):
	if index<0 or index>=h.magic.size() or spell not in choices(h,index): return false
	var old=names(h).find(spell)
	var e=h.magic[index]
	if old>=0:
		var other=h.magic[old]
		# Preparation is independent of the method used to learn a Wizard spell.
		var source=e.source
		e.source=other.source
		other.source=source
		h.magic[old]=e
		h.magic[index]=other
		h.preparation[e.spell]=e.source
		h.preparation[other.spell]=other.source
	else:
		h.preparation.erase(e.spell)
		e.spell=spell
		e.level=tier(spell)
		h.memory[e.key]=spell
		if h.kind==11 and e.source in BOOK: h.preparation[spell]=e.source
	return true

static func restore_book(h):
	if h.kind!=11: return
	var slots=int(A.row(h)["Prepared Spells"])
	for pref in ["Prepared","default","reserve","Book only"]:
		for e in h.magic:
			if e.source in BOOK and h.preparation.get(e.spell,"default" if e.source=="Prepared" else "reserve")==pref:
				e.source="Prepared" if slots>0 else "Book only"
				slots-=1
