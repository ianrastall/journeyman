extends RefCounted
const D=preload("res://reference.gd")
const PRIMARY=[[0],[5],[4],[4],[0,1],[1,4],[0,5],[1,4],[1],[5],[5],[3]]
const AB=["Str","Dex","Con","Int","Wis","Cha"]
const DIE=[12,8,8,8,10,8,10,10,8,6,8,6]

static func tracks(h):
	return [h]+h.get("extra",{}).values()

static func total(h):
	var n=h.level
	for part in h.get("extra",{}).values(): n+=part.level
	return n

static func lv(h,c):
	if h.kind==c: return h.level
	return h.get("extra",{}).get(c,{}).get("level",0)

static func requirement(c):
	var glue=" or " if c==4 else " and "
	return glue.join(PRIMARY[c].map(func(i):return AB[i]+" 13"))

static func qualifies(scores,c):
	if c==4: return maxi(scores[0],scores[1])>=13
	for i in PRIMARY[c]:
		if scores[i]<13: return false
	return true

static func req(h,c):
	for p in tracks(h):
		if not qualifies(h.scores,p.kind): return requirement(p.kind)
	if not qualifies(h.scores,c): return requirement(c)
	return ""

static func valid(h):
	return h.get("extra",{}).is_empty() or not req(h,h.kind)

static func part(c):
	return {"kind":c,"level":1,"race":-1,"bg":-1,"weapon":-1,"choices":{},"picks":{},"memory":{},"preparation":{},"secondary":true}

static func dice(h):
	var result={}
	for p in tracks(h):
		var die=DIE[p.kind]
		result[die]=result.get(die,0)+p.level
	var pieces=[]
	for die in result: pieces.append("%dd%d"%[result[die],die])
	return " + ".join(pieces)

static func shared(h):
	var n=0
	for p in tracks(h):
		if p.kind in [1,2,3,9,11]: n+=p.level
		if p.kind in [6,7]: n+=(p.level+1)/2
	if not n: return []
	var r=D.TABLES[11][n-1]
	var values=[]
	for i in range(1,10):
		if int(r[str(i)]): values.append(int(r[str(i)]))
	return values

static func pact(h):
	if not lv(h,10): return []
	var r=D.TABLES[10][lv(h,10)-1]
	return [int(r["Slot Level"]),int(r["Spell Slots"])]

static func slots_text(h):
	var text=[]
	var slots=shared(h)
	if slots: text.append("Slots  "+" / ".join(slots.map(func(n):return str(n))))
	var pact_slots=pact(h)
	if pact_slots: text.append("Pact  %d × L%d"%[pact_slots[1],pact_slots[0]])
	return "    •    ".join(text) if text else "No class slots"

static func options(h):
	var result=[]
	for p in tracks(h): result.append_array(p.get("choices",{}).values())
	return result

static func attacks(h,pact_weapon=false):
	var n=1
	for c in [0,4,5,6,7]:
		if lv(h,c)>=5: n=2
	if lv(h,4)>=11: n=3
	if lv(h,4)==20: n=4
	if pact_weapon:
		if "Thirsting Blade" in options(h): n=maxi(n,2)
		if "Devouring Blade" in options(h): n=maxi(n,3)
	return n

static func shields(h):
	for c in [0,2,3,4,6,7]:
		if lv(h,c): return true
	return false

static func armor(h):
	var rank=0
	var opts=options(h)
	for p in tracks(h):
		match p.kind:
			0:
				if h.kind==0: rank=maxi(rank,2)
			1,8,10: rank=maxi(rank,1)
			2: rank=maxi(rank,3 if "Protector" in opts else 2)
			3: rank=maxi(rank,2 if "Warden" in opts else 1)
			4,6: rank=maxi(rank,3 if h.kind==p.kind else 2)
			7: rank=maxi(rank,2)
	return rank

static func ability(h,c):
	var best=3
	for i in [4,5]:
		if h.scores[i]>h.scores[best]: best=i
	return [best,5,4,4,best,best,5,4,best,5,5,3][c]
