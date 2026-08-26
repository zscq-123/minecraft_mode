# 每 tick：任务 02「讨伐哥布林」——击杀 5 只僵尸后授予
execute as @a if score @s kaldea_goblin_kills matches 5.. unless entity @s[tag=kaldea_q02] run function kaldea:quest/complete_02
