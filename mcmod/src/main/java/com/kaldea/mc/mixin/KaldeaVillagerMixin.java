package com.kaldea.mc.mixin;

import com.kaldea.mc.reputation.KaldeaReputation;

import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.entity.npc.villager.AbstractVillager;
import net.minecraft.world.item.trading.MerchantOffer;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(AbstractVillager.class)
public class KaldeaVillagerMixin {
	@Inject(method = "notifyTrade(Lnet/minecraft/world/item/trading/MerchantOffer;)V", at = @At("HEAD"))
	private void kaldea$onTrade(MerchantOffer offer, CallbackInfo info) {
		AbstractVillager self = (AbstractVillager) (Object) this;
		if (self.getTradingPlayer() instanceof ServerPlayer player) {
			KaldeaReputation.onTrade(player);
		}
	}
}
