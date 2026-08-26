package com.kaldea.mc.client;

import com.kaldea.mc.magic.KaldeaSpells;
import com.kaldea.mc.networking.SelectSpellPayload;

import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.fabricmc.fabric.api.client.networking.v1.ClientPlayNetworking;
import net.fabricmc.fabric.api.client.rendering.v1.HudRenderCallback;
import net.minecraft.client.DeltaTracker;
import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.network.chat.Component;
import net.minecraft.world.scores.Objective;
import net.minecraft.world.scores.Scoreboard;

import org.lwjgl.glfw.GLFW;

public final class KaldeaMagicClient {
	private static final KeyMapping CYCLE_SPELL = KeyBindingHelper.registerKeyBinding(
			new KeyMapping("key.kaldea.cycle_spell", GLFW.GLFW_KEY_R, KeyMapping.Category.MISC));
	private static int selectedSpell;

	private KaldeaMagicClient() {
	}

	public static void init() {
		ClientTickEvents.END_CLIENT_TICK.register(client -> {
			while (CYCLE_SPELL.consumeClick()) {
				selectedSpell = (selectedSpell + 1) % KaldeaSpells.values().length;
				ClientPlayNetworking.send(new SelectSpellPayload(selectedSpell));
			}
		});
		HudRenderCallback.EVENT.register(KaldeaMagicClient::renderHud);
	}

	private static void renderHud(GuiGraphics graphics, DeltaTracker tickCounter) {
		Minecraft minecraft = Minecraft.getInstance();
		if (minecraft.player == null || minecraft.getConnection() == null || minecraft.options.hideGui) {
			return;
		}
		Scoreboard scoreboard = minecraft.getConnection().scoreboard();
		Objective manaObjective = scoreboard.getObjective("kaldea_mana");
		int mana = 0;
		if (manaObjective != null) {
			mana = scoreboard.getOrCreatePlayerScore(minecraft.player, manaObjective).get();
		}
		KaldeaSpells spell = KaldeaSpells.values()[selectedSpell];
		graphics.fill(4, 4, 108, 8, 0x80000000);
		graphics.fill(4, 4, 4 + Math.min(100, mana), 8, 0xFF4FC3F7);
		graphics.drawString(minecraft.font, Component.literal("法力 " + mana + "/100"), 4, 12, 0xFFFFFF);
		graphics.drawString(minecraft.font, Component.translatable(spell.langKey), 4, 22, 0xFFFFFF);
	}
}
