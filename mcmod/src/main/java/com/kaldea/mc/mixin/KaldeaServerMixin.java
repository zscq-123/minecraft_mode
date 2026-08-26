package com.kaldea.mc.mixin;

import net.minecraft.server.MinecraftServer;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(MinecraftServer.class)
public class KaldeaServerMixin {
	@Inject(at = @At("HEAD"), method = "loadLevel")
	private void kaldea$onLoadLevel(CallbackInfo info) {
		// 世界加载完成回调：后续用于初始化世界状态（聚落、事件等）。
	}
}
