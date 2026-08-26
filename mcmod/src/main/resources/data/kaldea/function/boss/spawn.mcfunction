summon minecraft:ravager ~ ~5 ~ {CustomName:'{"text":"深渊领主","color":"dark_red","bold":true}',Tags:["kaldea_abyss_lord"]}
execute as @e[type=minecraft:ravager,tag=kaldea_abyss_lord,sort=nearest,limit=1] run attribute @s minecraft:max_health base set 200
execute as @e[type=minecraft:ravager,tag=kaldea_abyss_lord,sort=nearest,limit=1] run attribute @s minecraft:max_health modifier add kaldea_boss_health 100 add_multiplied_base
execute as @e[type=minecraft:ravager,tag=kaldea_abyss_lord,sort=nearest,limit=1] run effect give @s minecraft:strength 999999 1 true
execute as @e[type=minecraft:ravager,tag=kaldea_abyss_lord,sort=nearest,limit=1] run effect give @s minecraft:resistance 999999 0 true
playsound minecraft:entity.ravager.roar hostile @a ~ ~ ~ 3 0.6
title @a title {"text":"深渊领主降临！","color":"dark_red","bold":true}
title @a subtitle {"text":"击败它，成为凯尔迪亚的英雄","color":"gold"}
