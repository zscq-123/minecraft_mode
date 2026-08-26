package com.kaldea.mc.client.mixin;

import net.minecraft.client.Minecraft;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(Minecraft.class)
public class KaldeaClientMixin {
	@Inject(at = @At("HEAD"), method = "run")
	private void kaldea$onRun(CallbackInfo info) {
		// 客户端启动回调：后续用于注册 HUD / 按键。
	}
}
