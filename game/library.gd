extends RefCounted
var archive=ZIPReader.new()
var toc=[]
var pages=[]
var page=0
var zoom=false
var query=""
var matches=[]
var hit=0
var index_mode=false
var index_start=0

func open():
	if pages.size(): return true
	if archive.open("res://srd.dat")!=OK: return false
	var data=JSON.parse_string(archive.read_file("index").get_string_from_utf8())
	toc=data[0]
	pages=data[1]
	return pages.size()==364

func find_pages(t):
	query=t.strip_edges()
	matches=[]
	hit=0
	if query.is_empty(): return
	if query.is_valid_int():
		matches.append(clampi(int(query)-1,0,pages.size()-1))
	else:
		var term=query.to_lower().replace("'","’")
		for n in range(pages.size()):
			if term in pages[n].to_lower().replace("'","’"): matches.append(n)
	if matches.size(): page=matches[0]

func picture(n):
	var img=Image.new()
	if img.load_jpg_from_buffer(archive.read_file(str(n)))!=OK: return null
	return ImageTexture.create_from_image(img)

func pdf():
	var path="user://SRD-5.2.1.pdf"
	var file=FileAccess.open(path,FileAccess.WRITE)
	if file:
		file.store_buffer(archive.read_file("SRD.pdf"))
		file.close()
		OS.shell_open(ProjectSettings.globalize_path(path))
