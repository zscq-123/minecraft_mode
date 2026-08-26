package com.kaldea.mc.magic;

import com.kaldea.mc.KaldeaMod;

import net.fabricmc.fabric.api.event.lifecycle.v1.ServerLifecycleEvents;
import net.fabricmc.fabric.api.event.lifecycle.v1.ServerTickEvents;
import net.minecraft.core.BlockPos;
import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.tags.TagKey;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.scores.Objective;
import net.minecraft.world.scores.ScoreAccess;
import net.minecraft.world.scores.Scoreboard;
import net.minecraft.world.scores.criteria.ObjectiveCriteria;

public final class KaldeaMagic {
	public static final String MANA_OBJECTIVE = "kaldea_mana";
	public static final String COOLDOWN_OBJECTIVE = "kaldea_cd";
	public static final String SELECT_OBJECTIVE = "kaldea_spell_select";
	public static final int MAX_MANA = 100;

	private static final TagKey<Block> LEY_LINE =
			TagKey.create(Registries.BLOCK, KaldeaMod.id("ley_line"));

	private KaldeaMagic() {
	}

	public static void init() {
		ServerLifecycleEvents.SERVER_STARTED.register(server -> {
			Scoreboard scoreboard = server.getScoreboard();
			ensureObjective(scoreboard, MANA_OBJECTIVE, "凯尔迪亚法力");
			ensureObjective(scoreboard, COOLDOWN_OBJECTIVE, "法术冷却");
			ensureObjective(scoreboard, SELECT_OBJECTIVE, "当前法术");
			for (KaldeaSpells spell : KaldeaSpells.values()) {
				ensureObjective(scoreboard, spellObjective(spell), "法术：");
			}
		});
		ServerTickEvents.END_SERVER_TICK.register(KaldeaMagic::tick);
	}

	private static void ensureObjective(Scoreboard scoreboard, String name, String displayName) {
		if (scoreboard.getObjective(name) == null) {
			scoreboard.addObjective(
					name,
					ObjectiveCriteria.DUMMY,
					Component.literal(displayName),
					ObjectiveCriteria.RenderType.INTEGER,
					false,
					net.minecraft.network.chat.numbers.BlankFormat.INSTANCE);
		}
	}

	private static void tick(MinecraftServer server) {
		for (ServerPlayer player : server.getPlayerList().getPlayers()) {
			Scoreboard scoreboard = server.getScoreboard();
			Objective cooldownObjective = scoreboard.getObjective(COOLDOWN_OBJECTIVE);
			if (cooldownObjective != null) {
				ScoreAccess cooldown = scoreboard.getOrCreatePlayerScore(player, cooldownObjective);
				if (cooldown.get() > 0) {
					cooldown.set(cooldown.get() - 1);
				}
			}
			if (player.tickCount % 20 == 0) {
				Objective manaObjective = scoreboard.getObjective(MANA_OBJECTIVE);
				if (manaObjective != null) {
					ScoreAccess mana = scoreboard.getOrCreatePlayerScore(player, manaObjective);
					int regen = isNearLeyLine(player) ? 4 : 2;
					mana.set(Math.min(MAX_MANA, mana.get() + regen));
				}
			}
		}
	}

	private static boolean isNearLeyLine(ServerPlayer player) {
		ServerLevel level = player.level();
		BlockPos center = player.blockPosition();
		for (int dx = -4; dx <= 4; dx++) {
			for (int dy = -4; dy <= 4; dy++) {
				for (int dz = -4; dz <= 4; dz++) {
					if (level.getBlockState(center.offset(dx, dy, dz)).is(LEY_LINE)) {
						return true;
					}
				}
			}
		}
		return false;
	}

	/** 装备法杖右键：施放当前选中的法术。 */
	public static void cast(ServerPlayer player) {
		ServerLevel level = player.level();
		Scoreboard scoreboard = level.getServer().getScoreboard();
		int mana = score(scoreboard, player, MANA_OBJECTIVE);
		int cooldown = score(scoreboard, player, COOLDOWN_OBJECTIVE);
		KaldeaSpells spell = KaldeaSpells.byIndex(score(scoreboard, player, SELECT_OBJECTIVE));
		if (cooldown > 0) {
			player.sendSystemMessage(Component.literal("[凯尔迪亚] 法术冷却中（剩余 " + cooldown + " 刻）"));
			return;
		}
		if (!isLearned(scoreboard, player, spell)) {
			player.sendSystemMessage(Component.literal("[凯尔迪亚] 尚未学习「" + spellName(spell) + "」，需要先使用对应卷轴"));
			return;
		}
		if (mana < spell.manaCost) {
			player.sendSystemMessage(Component.literal("[凯尔迪亚] 法力不足（需要 " + spell.manaCost + "，当前 " + mana + "）"));
			return;
		}
		scoreSet(scoreboard, player, MANA_OBJECTIVE, mana - spell.manaCost);
		scoreSet(scoreboard, player, COOLDOWN_OBJECTIVE, spell.cooldownTicks);
		spell.cast(level, player);
		player.sendSystemMessage(Component.literal("[凯尔迪亚] 施放「" + spellName(spell) + "」"));
	}

	/** 使用卷轴：学习对应法术。 */
	public static void learn(ServerPlayer player, KaldeaSpells spell) {
		Scoreboard scoreboard = player.level().getServer().getScoreboard();
		scoreSet(scoreboard, player, spellObjective(spell), 1);
		player.sendSystemMessage(Component.literal("[凯尔迪亚] 学会了「" + spellName(spell) + "」（按 R 切换法术，持法杖右键施放）"));
	}

	public static void setSelected(ServerPlayer player, int index) {
		Scoreboard scoreboard = player.level().getServer().getScoreboard();
		scoreSet(scoreboard, player, SELECT_OBJECTIVE, Math.floorMod(index, KaldeaSpells.values().length));
	}

	public static int getMana(ServerPlayer player) {
		return score(player.level().getServer().getScoreboard(), player, MANA_OBJECTIVE);
	}

	private static boolean isLearned(Scoreboard scoreboard, ServerPlayer player, KaldeaSpells spell) {
		return score(scoreboard, player, spellObjective(spell)) >= 1;
	}

	private static String spellObjective(KaldeaSpells spell) {
		return "kaldea_spell_" + spell.id;
	}

	private static String spellName(KaldeaSpells spell) {
		return Component.translatable(spell.langKey).getString();
	}

	private static int score(Scoreboard scoreboard, ServerPlayer player, String objective) {
		Objective objectiveInstance = scoreboard.getObjective(objective);
		if (objectiveInstance == null) {
			return 0;
		}
		return scoreboard.getOrCreatePlayerScore(player, objectiveInstance).get();
	}

	private static void scoreSet(Scoreboard scoreboard, ServerPlayer player, String objective, int value) {
		Objective objectiveInstance = scoreboard.getObjective(objective);
		if (objectiveInstance != null) {
			scoreboard.getOrCreatePlayerScore(player, objectiveInstance).set(value);
		}
	}
}
