extends SceneTree

# Rebuild the original pixel art with godot --headless -s tools/pixel_art.gd.
const COLORS := {
	"#":"332343", "b":"60314c", "c":"995047", "d":"c57245", "e":"f6af59",
	"1":"17604c", "2":"288648", "3":"5dbc37", "4":"a1e537", "5":"e3fc68",
	"6":"56558a", "7":"8985ae", "8":"c3bbd6", "9":"eee0ea",
	"h":"ffffff", "t":"b5fafa", "s":"66daff", "u":"469aeb", "v":"4267ba",
	"r":"c72938", "o":"ff5c22", "a":"ff9a19", "y":"ffdf3f", "w":"fff6a4",
	"p":"ff7298", "m":"fa3f75", "l":"b3315d"
}

func sprite(rows: Array) -> Image:
	var w := 0
	for row in rows:
		w = maxi(w, row.length())
	var canvas := Image.create_empty(w, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if COLORS.has(row[x]):
				canvas.set_pixel(x, y, Color(COLORS[row[x]]))
	return canvas

func save(rows: Array, path: String):
	var result := sprite(rows)
	assert(result.save_png("res://assets/" + path + ".png") == OK)

func _init():
	save([
		"....########################################....",
		"..##5555555555555555555555555555555555555555##..",
		".#55444444444444444444444444444444444444444455#.",
		"#4444433444444443334444444433444444444333444444#",
		"#3333333333433433333333434333333443433333333433#",
		"#2333322233333332222223333222333333222222333332#",
		".#12112dd2333221bcccd12322ddd123321cdddcc12221#.",
		"..#1bddccd1221dcddccc1b11cdddc111cdceeddcc1bb#..",
		"..#cdeedccb1ccdeedddccbcdccccbbccdddcddccdccb#..",
		"...#cddccbdccdccddccbcdceddcbcddccccccccddb#....",
		"....#ccbcccddcccbccbccddccbcccdddcbbcccbbcb#....",
		".....##bcccbccbbcbcccbbccccbccccbbbcbbb###......",
		".......##bb###bbbbbb##bbbbb###bbb######.........",
		".........##...######..#####...###..............."
	], "platforms/grass")
	save([
		"...##########################################...",
		".##hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh##.",
		"#htttttttttthhhttthhttttttttttthhhtthhhttttttth#",
		"#tssssssttthhhttthhtsstssssttthhhtthhhssssssttt#",
		"#ssssssttthhhttthhtssstsssttthhhtthhhsssssssss#.",
		"#ssuuussssttssssttssuussusstttsssttssssuuuuuss#.",
		".#uuuvuusssuuuuuuuuuvvuusssuuuuuuuuvvuusssuuv#..",
		"..#vv#vusuvvv#vvvv#uvvv#uvvvv#vvvvv#uvv#vuvv#...",
		"...##.#usuv##.####.###.#uv###.#####.#v#.#uv#....",
		"......#uu#.............#v#...........#..#v#.....",
		".......#v#..............#................#......",
		"........#......................................."
	], "platforms/ice")
	save([
		"...##########################################...",
		".##999999999999#8899999999999999999#899999999##.",
		"#98888888888888#788888888888888888#788888888889#",
		"#8777788777777#777777888777777777#6777778887778#",
		"#777777777777#87777777777777777##67777777777777#",
		"#7766677777777##87777666777777777##877777777667#",
		".#7666777766776#877766667777667777#87776677766#.",
		".#66777776667777#6777766777666777#677766667666#.",
		"..#666666667666#6666666666666666#666666666666#..",
		"...###########..################.############..."
	], "platforms/stone")
	save([
		"......######.....#########......########........",
		"....##hhhhhh#####hhhhhhhhh######hhhhhhhh##......",
		"..##hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh###...",
		".#hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh#..",
		"#hhhhhhhhhhhhhhhhhhhhhhtthhhhhhhhhhhhhhhhhhhhh#.",
		"#hhhhhhhtthhhhhhhhhhhhtttthhhhhhhhhhhhhhhtthhh#.",
		"#thhhhttttthhhhhhhhtttttttthhhhhhhhhhhhttttttt#.",
		".#ttttttttttttttttttttussstttttttttttttttssss#..",
		"..#sssssssuttttttttssu#####usssssssssu######....",
		"...#######uusssssssu#......##########...........",
		"..........##########............................"
	], "platforms/cloud")
	save([
		"..############################################..",
		".#eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee#.",
		"#eddccdddddddddddccdddddddddddddddcddddddddddde#",
		"#ddbbddddccdddddcddccdddddddccdddcddccdddddbbdd#",
		"#cccccccccccccccccccccccccccccccccccccccccccccc#",
		"#bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb#",
		"#eddddddddcddddddddddddccdddddcdddddddddddcddde#",
		"#ddbbdccdddddccccccddddddccddddccddddddcdddbbdd#",
		"#cccccccccccccccccccccccccccccccccccccccccccccc#",
		".#bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb#.",
		"..############################################.."
	], "platforms/wood")
	save([
		"...##########################################...",
		".##wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww##.",
		"#yyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyy#",
		"#aaaaaaaaaaayyyyaaaaaaaaaaaaaaaayyyaaaaaaaaaaaa#",
		".#roooooooorayyaorooooooooooooooyyaoooooooooor#.",
		"..#6brrrbb66roor6b##6bbbb##6bbbbrorb##bbrrr6b#..",
		"..#7666#66776rr67766#6677#66776#ro#667766#66b#..",
		"...#666#666#6766#66b#6666#66#66#rr#66666#66b#...",
		"....#bb#66b##66b#bb##b66b#bb#bb#b#6bb##bb##.....",
		".....######..###....#####.##.####.###..........."
	], "platforms/volcano")
	save([
		"....#.........#.........#.........#.........#...",
		"...#o#.......#o#.......#o#.......#o#.......#o#..",
		"..#oyo#.....#oyo#.....#oyo#.....#oyo#.....#oyo#.",
		".#oyyyo#####oyyyo#####oyyyo#####oyyyo#####oyyyo#",
		".#oooyyyyaaoooooyyaayyyoooyyyaaoyyyoooyyyyaooo#.",
		".#roooaaooooorrooooaaaooroaaaooooorrroaaaaooor#.",
		"..#rrroooorrrbbrrroooorrrroorrroorrbbrrrooorr#..",
		"..#bbrroorb66bb6brooorb6bbrrbb6roorb66bbrrorb#..",
		"...#bbrrbb#66bb#bbrrbb#66bb#bbbrrbb#66#bbrrb#...",
		"....######.####.######.####.#######.##.#####...."
	], "platforms/magma")
	var fire := [
		".......##.......",
		".......#o#......",
		"......#roo#.....",
		"......#roao#....",
		"...#.#roaayo#...",
		"..#o##roayyo#...",
		"..#ooroayyya#.#.",
		".#rooaaayyya##o#",
		".#roaayywyyaaoo#",
		"#roaayywwyyaaor#",
		"#roayywwwwyyaro#",
		"#roaywwwwwwyaor#",
		".#oaywwhhwwyor#.",
		".#roaywhhwyor#..",
		"..##oayyyyoo#...",
		"....########...."
	]
	save(fire,"ui/fire")
	save([
		".......##.......",
		".....##tt##.....",
		"...##thhhht##...",
		".##thhttsshht##.",
		"#thhttttssssshh#",
		"#thtstttssususv#",
		"#thsstttssuuusv#",
		"#thsstttssuuusv#",
		".#tsssttssuusv#.",
		".#tsssttssuusv#.",
		"..#tssstssusv#..",
		"...#tssssssv#...",
		"....#tssssv#....",
		".....#tssv#.....",
		"......#tv#......",
		".......##......."
	],"ui/shield")
	save([
		"......####......",
		"....##hppp##....",
		"...#hhpmmmmm#...",
		"..#hpmlllllmm#..",
		".#hpm##...#lmm#.",
		".#hpm#....#lmm#.",
		".#hpm#....#lmm#.",
		".#hpm#....#lmm#.",
		".#hpm#....#lmm#.",
		".#####....#####.",
		".#hht#....#hts#.",
		".#ttt#....#tss#.",
		".#####....#####.",
		"................"
	],"ui/magnet")
	save([
		".......##.......",
		"......#or#......",
		".....#oyor#.....",
		"....#ooooor#....",
		"....#hhttts#....",
		"....#ht##ts#....",
		"....#h#us#s#....",
		"...##ht##ts##...",
		"..#o#hhttts#o#..",
		".#oo#hhttts#oo#.",
		".#or########ro#.",
		".##..#oyyo#..##.",
		".....#oyyo#.....",
		"......#yo#......",
		".......##......."
	],"ui/rocket")
	save([
		"..############..",
		"##hwwwwwwwwwwy##",
		"#y#hyyyyyyyya#y#",
		"#y#hyyyyyyyya#y#",
		"#a#wyhhyyyyya#a#",
		".#a#whyyyyya#a#.",
		"..##wyyyyyaa##..",
		"....#yyaaaa#....",
		".....#yaaa#.....",
		"......#ya#......",
		"......#ya#......",
		".....#wyaa#.....",
		"...##yyyyya##...",
		"..#bbbbbbbbbb#..",
		"..#ccceeeeccc#..",
		"..############.."
	],"ui/cup")
	var icon := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	icon.fill(Color("281f47"))
	icon.blend_rect(sprite(fire), Rect2i(0,0,16,16), Vector2i(4,4))
	icon.resize(192,192,Image.INTERPOLATE_NEAREST)
	assert(icon.save_png("res://assets/ui/icon.png") == OK)
	var adaptive := Image.create_empty(32,32,false,Image.FORMAT_RGBA8)
	adaptive.blit_rect(sprite(fire), Rect2i(0,0,16,16), Vector2i(8,8))
	adaptive.resize(432,432,Image.INTERPOLATE_NEAREST)
	assert(adaptive.save_png("res://assets/ui/foreground.png") == OK)
	for y in 432:
		for x in 432:
			if adaptive.get_pixel(x,y).a > 0.0:
				adaptive.set_pixel(x,y,Color.WHITE)
	assert(adaptive.save_png("res://assets/ui/mono.png") == OK)
	adaptive.fill(Color("281f47"))
	assert(adaptive.save_png("res://assets/ui/background.png") == OK)
	quit()
