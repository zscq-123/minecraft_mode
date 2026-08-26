# 每 tick：袭击计时器（7200 刻 = 6 分钟一波）
scoreboard players add #kaldea_tick kaldea_raid_timer 1
execute if score #kaldea_tick kaldea_raid_timer matches 7200.. run function kaldea:raid/wave
execute if score #kaldea_tick kaldea_raid_timer matches 7200.. run scoreboard players set #kaldea_tick kaldea_raid_timer 0
