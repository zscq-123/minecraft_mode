package com.kaldea.mc.item;

import com.kaldea.mc.magic.KaldeaMagic;
import com.kaldea.mc.magic.KaldeaSpells;

import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.Level;

public class KaldeaScrollItem extends Item {
	private final KaldeaSpells spell;

	public KaldeaScrollItem(Properties properties, KaldeaSpells spell) {
		super(properties);
		this.spell = spell;
	}

	@Override
	public InteractionResult use(Level level, Player player, InteractionHand hand) {
		if (!level.isClientSide() && player instanceof ServerPlayer serverPlayer) {
			KaldeaMagic.learn(serverPlayer, spell);
			player.getItemInHand(hand).shrink(1);
		}
		return InteractionResult.SUCCESS;
	}
}
