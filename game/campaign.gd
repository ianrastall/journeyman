extends RefCounted
const R=preload("res://rules.gd")
const Act=preload("res://actions.gd")
var modules={}
var progress={}
var errors=[]
var current=""

func valid(data):
	if not data is Dictionary or data.get("format")!=1: return false
	for k in ["id","title","objective","start"]:
		if not data.get(k) is String or not data[k].strip_edges(): return false
	if not data.get("rooms") is Dictionary or not data.start in data.rooms: return false
	for room in data.rooms.values():
		if not room is Dictionary or not room.get("name") is String or not room.get("text") is String or not room.get("actions") is Array: return false
		for a in room.actions:
			if not a is Dictionary or not a.get("label") is String: return false
			if a.has("to") and a.to not in data.rooms: return false
			for k in ["text","fail"]:
				if not a.get(k,"") is String: return false
			for k in ["need","unless","give","take","always"]:
				if not a.get(k,[]) is Array or a.get(k,[]).any(func(t):return not t is String): return false
			if not a.get("finish",false) is bool: return false
			if not number(a.get("xp",0),0,355000): return false
			if a.has("check") and (a.check not in R.SK or not number(a.get("dc"),1,40) or a.has("battle")): return false
			if a.has("battle"):
				var b=a.battle
				if not b is Dictionary or not number(b.get("map"),0,2) or not b.get("name","") is String: return false
				for k in ["count","hp","ac","hit","die","bonus"]:
					if k in b and not number(b[k],0 if k in ["hit","bonus"] else 1,14 if k=="count" else 999): return false
	return true

func number(n,low,high):
	return (n is float or n is int) and n>=low and n<=high and n==floor(n)

func discover(folder="user://modules"):
	modules.clear()
	errors.clear()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for path in ["res://modules",folder]:
		for file in DirAccess.get_files_at(path):
			if file.get_extension().to_lower()!="json": continue
			var f=FileAccess.open(path.path_join(file),FileAccess.READ)
			var data=null
			if f and f.get_length()<=1048576: data=JSON.parse_string(f.get_as_text())
			if not valid(data) or data.id in modules:
				errors.append(file)
				continue
			modules[data.id]=data
	for key in progress:
		modules[key]=progress[key].story

func start(key):
	current=key
	var story=modules[key]
	if key not in progress:
		progress[key]={"story":story,"room":story.start,"flags":[],"done":false,"history":[story.objective],"rewards":[]}

func state(): return progress[current]
func room(): return state().story.rooms[state().room]

func available(index):
	var st=state()
	if st.done or index<0 or index>=room().actions.size(): return false
	var a=room().actions[index]
	return a.get("need",[]).all(func(f):return f in st.flags) and not a.get("unless",[]).any(func(f):return f in st.flags)

func resolve(index,party,lead,victory=false):
	if not current or not available(index) or not lead.active: return false
	var st=state()
	var a=room().actions[index]
	if a.has("battle")!=victory: return false
	var success=true
	var note=a.label
	if a.has("check"):
		var skill=R.SK.find(a.check)
		var roll=Act.check(lead,skill)
		success=int(roll.get_slice("Total ",1))>=int(a.dc)
		note+="\n%s   •   %s vs DC %d"%[lead.hero,roll,a.dc]
	for flag in a.get("always",[]):
		if flag not in st.flags: st.flags.append(flag)
	if success:
		for flag in a.get("take",[]): st.flags.erase(flag)
		for flag in a.get("give",[]):
			if flag not in st.flags: st.flags.append(flag)
		var key=[st.room,index]
		if a.get("xp",0)>0 and key not in st.rewards:
			st.rewards.append(key)
			for p in party:
				if p.active: p.xp+=int(a.xp)
			note+="   •   %d XP each"%a.xp
		if "text" in a: note+="\n"+a.text
		if "to" in a: st.room=a.to
		st.done=a.get("finish",false)
	else: note+="\n"+a.get("fail","The attempt fails.")
	st.history.push_front(note)
	if st.history.size()>200: st.history.pop_back()
	return true
