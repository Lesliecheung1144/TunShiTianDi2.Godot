extends RefCounted


## 章节回归和系统测试走实际确认键。每页核对原始战果，防止吞行、重复发奖或跳过剧情。
static func read_all(field, press: Callable, check: Callable, confirm := KEY_Z):
	var result: String = field.fight.result
	var rows := result.split("　", false)
	var state: Dictionary = field.s.duplicate(true)
	var first := 0
	while first < maxi(1, rows.size()):
		if field.current.get("id") != "result":
			check.call(false, "missing reward page after %d rows" % first)
			return
		var end := first + (1 if not field.fight.result_codes.is_empty() else 3)
		var expected := "　".join(rows.slice(first, end))
		first = end
		check.call(field.current.title == expected, "reward rows " + expected)
		if field.visible_letters() >= 0:
			press.call(confirm)
			check.call(
				field.visible_letters() == -1 and field.current.get("title") == expected,
				"first press reveals current page"
			)
		check.call(field.fight.result == result and field.s == state, "no reward changes while reading")
		press.call(confirm)
	check.call(field.current.get("id") != "result", "last reward page closes")
