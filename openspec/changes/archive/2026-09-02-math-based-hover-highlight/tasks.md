## 1. HoverTracker 楠ㄦ灦锛堟柊澧烇紝涓嶆帴鏃ч摼璺級

- [x] 1.1 鏂板缓 `scripts/hover_tracker.gd`锛坋xtends Node2D锛夛細`_resolve_hover_index()` 鐢?floori 鏁板鎹㈢畻锛坄get_global_mouse_position()` - `start_pos`锛? `grid_size` 閫愯酱瑙ｆ瀽 + 妫嬬洏鑼冨洿鏍￠獙 + 瑙嗗彛鍙鍩熸牎楠岋紙绐楀彛澶栬繑鍥?null锛夛紝杩斿洖 Vector2i 鎴?null
- [x] 1.2 `_process` 涓疄鐜扮储寮曞彉鍖栨娴嬶細甯告€佹瘡甯т粎涓€娆℃崲绠?+ 涓€娆℃瘮杈冿紱缁存姢 `_hovered_index` 涓?`_preview_generation`
- [x] 1.3 `game_manager._ready()` 鏈熬鍒涘缓骞?`add_child(preload("res://scripts/hover_tracker.gd").new())`锛宼racker 閫氳繃 `get_parent()` 寮曠敤 game_manager锛坓rids銆乤ll_grid_dict銆乣_removable_map_vec`銆乻tart_pos銆乬rid_size銆佽嫳闆勬牸锛?- [x] 1.4 楠岃瘉鑴氭湰鏃犺В鏋愰敊璇紙godot_validate_script锛夛紝F6 鐩磋窇 main 纭 tracker 鎸傝浇涓斾笉褰卞搷鏃ч摼璺?
## 2. 鐘舵€佸绾﹁縼绉伙紙tracker 鐙鍐欏叆锛?
- [x] 2.1 鍦?`_apply_transition(old, new)` 涓悓姝ュ啓鍏?`Current.grid_index`锛坣ull 鈫?`Vector2.ZERO`锛変笌 `Current.within_grid_area`锛岃涔夊榻?spec銆屾偓鍋滅姸鎬佸绾︿繚鎸併€?- [x] 2.2 cursor 鐧芥鍒囨崲锛歰ld 鏍?`cursor.hide()` 鈫?new 鏍?`cursor.show()`锛屽悓涓€娓叉煋甯у畬鎴愶紱null鈫抧ull 杩佺Щ鐩存帴杩斿洖
- [x] 2.3 鍙茶幈濮嗚В鏋愶細绱㈠紩鍙樺寲鏃跺湪 `Current.all_enemy_array` 鎸?`enemy_grid_index` 鏌ユ壘锛屽啓鍏?`Current.slime`锛涘啓鍏ュ墠 `is_instance_valid` 鏍￠獙锛屽け鏁堝嵆娓?null
- [x] 2.4 楠岃瘉锛氳鏂规娊鏌ワ紙`idle.gd:11` 鐐瑰嚮绉诲姩銆乣skill_system.gd:298` 鎶€鑳界瀯鍑嗐€乣coin_skill_system.gd:110` 绛夛級鍦?tracker 鍐欏叆涓嬭涔変笉鍙?
## 3. 琛屼负鐭╅樀鍒嗘淳锛堢孩妗嗕笌鏀诲嚮棰勮锛?
- [x] 3.1 default 杩涘叆璇箟锛歵arget 鍙涓?`attack_animation_finished == 1` 鏃?EventBus `show_skill_attack` + `has_attack_grid = true` + `_preview_generation += 1`
- [x] 3.2 default 閫€鍑鸿涔夛細`has_attack_grid` 鏃舵崟鑾?generation 鈫?await 杞 `action_lock` 娓呴櫎 鈫?浠?generation 鏈彉鎵?EventBus `hide_skill_attack` + `has_attack_grid = false`锛堜唬鏁板畧鍗槻璇潃鏂伴瑙堬級
- [x] 3.3 reroll_dice / reroll_color / dice_adjust / swap 杩涘叆璇箟锛氭偓鍋滄牸鏈夊彶鑾卞锛堝悓姝ュ垽瀹氾紝鏃?await 寤惰繜锛夆啋 `attack.show()`锛涢€€鍑鸿涔?鈫?EventBus `hide_skill_attack`
- [x] 3.4 reroll_all / mouse_up / mouse_down / mouse_left / right 杩涘叆璇箟锛氬叏閮ㄦ牸瀛?`attack.show()`锛堟瘡娆¤縼绉绘墽琛屼竴娆★級锛涢€€鍑鸿涔夛細浠呰縼绉诲悗鎮仠涓?null 鏃跺叏閮?`attack.hide()`
- [x] 3.5 add_power 杩涘叆璇箟锛氭偓鍋滄牸 == 鑻遍泟鏍?鈫?`attack.show()`锛涢€€鍑鸿涔?鈫?EventBus `hide_skill_attack`
- [x] 3.6 绮捐嫳/BOSS tooltip 杩佺Щ锛氭偓鍋滃彶鑾卞 `is_elite or is_boss` 鈫?`TooltipManager.show_tooltip_at(slime.global_position + Vector2(-80, -40), TooltipFormatter.format_elite_slime(...))`锛涚寮€ 鈫?`hide_tooltip()`锛堜粎姝ゅ墠宸叉樉绀烘椂锛?
## 4. 鏃ф嬀鍙栭摼璺媶闄わ紙tracker 楠屾敹鍚庯級

- [x] 4.1 `scenes/grid.tscn`锛氬垹闄ゆ湯灏?`mouse_entered`/`mouse_exited` 涓ゆ潯 `[connection]`锛堜繚鐣?Area2D 涓庣鎾炵洅鑺傜偣锛?- [x] 4.2 `scenes/slime_small.tscn`銆乣slime_small_red.tscn`銆乣slime_small_yellow.tscn`銆乣slime_small_blue.tscn`锛氬悇鍒犻櫎 mouse_entered/mouse_exited 涓ゆ潯 `[connection]`锛屼繚鐣欎袱鏉?`animation_finished` 杩炴帴
- [x] 4.3 `scripts/grid.gd`锛氬垹闄?`_on_area_2d_mouse_entered`銆乣_on_area_2d_mouse_exited`銆乣signal grid_cmd`锛堟枃浠朵粎淇濈暀鐘舵€佸紩鐢ㄦ垨娓呯┖涓烘渶灏忓崰浣嶏級
- [x] 4.4 `scripts/slime_small.gd`锛氬垹闄?`_on_area_2d_mouse_entered`銆乣_on_area_2d_mouse_exited`锛坱ooltip 瑙﹀彂宸茶縼绉?tracker锛?- [x] 4.5 `scripts/game_manager.gd`锛氬垹闄ゆ牸瀛愬垱寤哄鐨?`grid.grid_cmd.connect(_on_grid_cmd)`锛?334锛変笌 `_on_grid_cmd` 鍑芥暟锛?1000锛?- [x] 4.6 `scenes/main.tscn`锛氱敤 Godot 缂栬緫鍣?MCP 宸ュ叿鍒犻櫎 `TileMapLayer/Area2D` 瀛愭爲锛堝洓鏉¤竟鐣岀鎾炲甫锛屽敮涓€鐢ㄩ€斿凡鐢?tracker 鎵挎媴锛夛紱鍒犻櫎鍚庣珛鍗宠繍琛屽啋鐑熼獙璇佸満鏅畬鏁?- [x] 4.7 鍏ㄥ眬妫€绱㈢‘璁ゆ棤娈嬬暀寮曠敤锛歚grep "mouse_entered|mouse_exited|grid_cmd"` 鍦?grid/slime/game_manager 鎮仠鐩稿叧浠ｇ爜涓浂鍛戒腑

## 5. 楠岃瘉锛堝鐓?specs 鍦烘櫙锛?
- [x] 5.1 姝诲尯娑堥櫎锛氶€愬儚绱犳壂杩囦袱鏍间氦鐣岋紝鐧芥濮嬬粓瀛樺湪涓斿睘浜庝袱鏍间箣涓€锛坰pec銆岄紶鏍囦綅浜庝袱鏍间氦鐣屻€嶏級
- [x] 5.2 娓叉煋甯у搷搴旓細蹇€熺敥鍔ㄩ紶鏍囨í鎵鐩橈紝鐧芥濮嬬粓璺熼殢褰撳墠鏍笺€佹棤涓㈠け鏃犳畫鐣欙紙spec銆屽揩閫熸壂杩囧鏍笺€嶏級
- [x] 5.3 鐘舵€佸绾︼細鎮仠鍚堟硶鏍?/ 绂诲紑妫嬬洏鏃?`Current.grid_index`銆乣within_grid_area` 鍊兼纭紱鐐瑰嚮绉诲姩涓庢妧鑳芥柦鏀惧洖褰掗€氳繃
- [x] 5.4 妯″紡鐭╅樀鎵嬫祴锛歞efault锛堟敾鍑婚瑙?+ 缁撶畻鏈熷垏鎹笉璇潃锛夈€乺eroll_dice銆乺eroll_color銆乨ice_adjust銆乻wap銆乺eroll_all銆乵ouse_up/down/left/right銆乤dd_power 閫愰」杩囨竻鍗?- [x] 5.5 绮捐嫳/BOSS tooltip锛氭偓鍋滄湁绮捐嫳/BOSS 鐨勬牸鏄剧ず銆佺Щ鍑洪殣钘忋€佽鏍煎唴浠绘剰鍍忕礌鍧囪Е鍙戯紙鍚師 13px 纰版挒鐩掑鐨勬牸瀛愯竟缂橈級
- [x] 5.6 杈圭晫涓庣敓鍛藉懆鏈燂細鍙茶幈濮嗘浜℃椂 `Current.slime` 鑷竻涓?tooltip 娑堝け锛涙ā鎬侀潰鏉匡紙鍟嗗簵/鍗囩骇/浜?楠板瓙璋冩暣锛夋殏鍋滄湡闂存偓鍋滃喕缁撱€佸叧闂悗鎭㈠锛汧6 鐩磋窇涓庡畬鏁存祦绋嬶紙splash 鈫?鑻遍泟閫夋嫨 鈫?鎴樻枟锛変袱鏉¤矾寰勫悇楠岃瘉涓€閬?- [x] 5.7 鐜版湁娴嬭瘯濂椾欢鍥炲綊锛氳繍琛岄」鐩祴璇曪紙tests/ 鐩綍锛夌‘璁ゆ棤鏂板澶辫触
