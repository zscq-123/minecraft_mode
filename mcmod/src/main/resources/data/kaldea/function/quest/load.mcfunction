# 任务与事件初始化（每次世界加载只执行一次）
execute if data storage kaldea:state inited run return 0
data modify storage kaldea:state inited set value 1b
scoreboard objectives add kaldea_raid_timer dummy
scoreboard objectives add kaldea_goblin_kills minecraft.killed:minecraft.zombie
scoreboard players set #kaldea_tick kaldea_raid_timer 0
