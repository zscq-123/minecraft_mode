# 每 tick：袭击计时器（6000 刻 = 5 分钟一波）
scoreboard players add #kaldea_tick kaldea_raid_timer 1
execute if score #kaldea_tick kaldea_raid_timer matches 6000.. run function kaldea:raid/wave
execute if score #kaldea_tick kaldea_raid_timer matches 6000.. run scoreboard players set #kaldea_tick kaldea_raid_timer 0
