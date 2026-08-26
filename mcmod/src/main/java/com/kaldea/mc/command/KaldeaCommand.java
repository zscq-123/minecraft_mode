package com.kaldea.mc.command;

import com.kaldea.mc.reputation.KaldeaReputation;
import com.kaldea.mc.magic.KaldeaMagic;
import com.kaldea.mc.magic.KaldeaSpells;

import com.mojang.brigadier.CommandDispatcher;
import com.mojang.brigadier.arguments.StringArgumentType;
import com.mojang.brigadier.exceptions.CommandSyntaxException;
import net.fabricmc.fabric.api.command.v2.CommandRegistrationCallback;
import net.minecraft.commands.CommandBuildContext;
import net.minecraft.commands.CommandSourceStack;
import net.minecraft.commands.Commands;
import net.minecraft.commands.arguments.EntityArgument;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerPlayer;

public final class KaldeaCommand {
	private KaldeaCommand() {
	}

	public static void init() {
		CommandRegistrationCallback.EVENT.register(KaldeaCommand::register);
	}

	private static void register(CommandDispatcher<CommandSourceStack> dispatcher,
			CommandBuildContext registryAccess, Commands.CommandSelection environment) {
		dispatcher.register(Commands.literal("kaldea")
				.then(Commands.literal("reputation")
						.executes(context -> showReputation(context.getSource(), null))
						.then(Commands.argument("player", EntityArgument.player())
								.executes(context -> showReputation(
										context.getSource(),
										EntityArgument.getPlayer(context, "player")))))
				.then(Commands.literal("mana")
						.executes(context -> showMana(context.getSource())))
				.then(Commands.literal("learn")
						.then(Commands.argument("spell", StringArgumentType.word())
								.executes(context -> learnSpell(
										context.getSource(),
										StringArgumentType.getString(context, "spell")))))
				.then(Commands.literal("boss")
						.executes(context -> summonBoss(context.getSource())))
				.then(Commands.literal("quest")
						.executes(context -> showQuestHint(context.getSource()))));
	}

	private static int showReputation(CommandSourceStack source, ServerPlayer target) {
		try {
			ServerPlayer player = target != null ? target : source.getPlayerOrException();
			int reputation = KaldeaReputation.get(player);
			source.sendSuccess(() -> Component.literal(
					"【凯尔迪亚】" + player.getScoreboardName() + " 当前声望："
							+ reputation + "（" + KaldeaReputation.tier(reputation) + "）"),
					false);
			return 1;
		} catch (CommandSyntaxException exception) {
			source.sendFailure(Component.literal("该命令需要指定一个在线玩家"));
			return 0;
		}
	}

	private static int showMana(CommandSourceStack source) {
		try {
			ServerPlayer player = source.getPlayerOrException();
			source.sendSuccess(() -> Component.literal(
					"【凯尔迪亚】" + player.getScoreboardName() + " 当前法力："
							+ KaldeaMagic.getMana(player) + "/100"),
					false);
			return 1;
		} catch (CommandSyntaxException exception) {
			source.sendFailure(Component.literal("该命令需要指定一个在线玩家"));
			return 0;
		}
	}

	private static int learnSpell(CommandSourceStack source, String spellId) {
		KaldeaSpells spell = KaldeaSpells.byId(spellId);
		if (spell == null) {
			source.sendFailure(Component.literal("未知法术：" + spellId
					+ "（可选：fireball / frost_nova / chain_lightning / stone_skin / holy_light / shadow_step）"));
			return 0;
		}
		try {
			KaldeaMagic.learn(source.getPlayerOrException(), spell);
			return 1;
		} catch (CommandSyntaxException exception) {
			source.sendFailure(Component.literal("该命令需要指定一个在线玩家"));
			return 0;
		}
	}

	private static int summonBoss(CommandSourceStack source) {
		try {
			source.getPlayerOrException();
			source.getServer().getCommands().performPrefixedCommand(source, "function kaldea:boss/spawn");
			return 1;
		} catch (CommandSyntaxException exception) {
			source.sendFailure(Component.literal("该命令需要指定一个在线玩家"));
			return 0;
		}
	}

	private static int showQuestHint(CommandSourceStack source) {
		source.sendSuccess(() -> Component.literal(
				"【凯尔迪亚】任务链在进度界面查看（Esc → 进度）：帮助村长 → 讨伐哥布林 → 深渊领主 → 英雄。"
						+ "调试：/kaldea boss 召唤深渊领主"),
				false);
		return 1;
	}
}
