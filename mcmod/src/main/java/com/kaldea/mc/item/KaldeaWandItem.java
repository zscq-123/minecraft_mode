package com.kaldea.mc.item;

import com.kaldea.mc.magic.KaldeaMagic;

import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.Level;

public class KaldeaWandItem extends Item {
	public KaldeaWandItem(Properties properties) {
		super(properties);
	}

	@Override
	public InteractionResult use(Level level, Player player, InteractionHand hand) {
		if (!level.isClientSide() && player instanceof ServerPlayer serverPlayer) {
			KaldeaMagic.cast(serverPlayer);
		}
		return InteractionResult.SUCCESS;
	}
}
