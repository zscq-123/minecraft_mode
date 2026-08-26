package com.kaldea.mc.reputation;

import net.fabricmc.fabric.api.entity.event.v1.ServerLivingEntityEvents;
import net.fabricmc.fabric.api.event.lifecycle.v1.ServerLifecycleEvents;
import net.minecraft.network.chat.Component;
import net.minecraft.network.chat.numbers.BlankFormat;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.entity.npc.villager.AbstractVillager;
import net.minecraft.world.scores.Objective;
import net.minecraft.world.scores.ScoreAccess;
import net.minecraft.world.scores.Scoreboard;
import net.minecraft.world.scores.criteria.ObjectiveCriteria;

public final class KaldeaReputation {
	public static final String OBJECTIVE = "kaldea_rep";
	public static final int MAX = 100;
	public static final int MIN = -100;

	private KaldeaReputation() {
	}

	public static void init() {
		ServerLifecycleEvents.SERVER_STARTED.register(KaldeaReputation::ensureObjective);

		ServerLivingEntityEvents.AFTER_DAMAGE.register((entity, source, baseDamageTaken, damageTaken, blocked) -> {
			if (entity instanceof AbstractVillager && source.getEntity() instanceof ServerPlayer player) {
				add(player, -5, "攻击村民，声望 -5");
			}
		});

		ServerLivingEntityEvents.AFTER_DEATH.register((entity, source) -> {
			if (entity instanceof AbstractVillager && source.getEntity() instanceof ServerPlayer player) {
				add(player, -15, "杀死村民，声望 -15");
			}
		});
	}

	private static void ensureObjective(MinecraftServer server) {
		Scoreboard scoreboard = server.getScoreboard();
		if (scoreboard.getObjective(OBJECTIVE) == null) {
			scoreboard.addObjective(
					OBJECTIVE,
					ObjectiveCriteria.DUMMY,
					Component.literal("凯尔迪亚声望"),
					ObjectiveCriteria.RenderType.INTEGER,
					false,
					BlankFormat.INSTANCE);
		}
	}

	/** 完成一笔交易时调用（由 mixin 触发）。 */
	public static void onTrade(ServerPlayer player) {
		add(player, 1, "完成一笔交易，声望 +1");
	}

	public static int get(ServerPlayer player) {
		MinecraftServer server = player.level().getServer();
		if (server == null) {
			return 0;
		}
		Scoreboard scoreboard = server.getScoreboard();
		Objective objective = scoreboard.getObjective(OBJECTIVE);
		if (objective == null) {
			return 0;
		}
		return scoreboard.getOrCreatePlayerScore(player, objective).get();
	}

	public static void add(ServerPlayer player, int delta, String message) {
		MinecraftServer server = player.level().getServer();
		if (server == null) {
			return;
		}
		Scoreboard scoreboard = server.getScoreboard();
		Objective objective = scoreboard.getObjective(OBJECTIVE);
		if (objective == null) {
			return;
		}
		ScoreAccess score = scoreboard.getOrCreatePlayerScore(player, objective);
		int next = Math.max(MIN, Math.min(MAX, score.get() + delta));
		score.set(next);
		player.sendSystemMessage(Component.literal("[凯尔迪亚] " + message + "（当前 " + next + "）"));
	}

	public static String tier(int reputation) {
		if (reputation <= -30) {
			return "敌对";
		}
		if (reputation < 0) {
			return "不友好";
		}
		if (reputation < 20) {
			return "中立";
		}
		if (reputation < 50) {
			return "友善";
		}
		if (reputation < 80) {
			return "尊敬";
		}
		return "崇拜";
	}
}
