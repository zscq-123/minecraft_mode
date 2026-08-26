package com.kaldea.mc;

import net.fabricmc.api.ModInitializer;

import net.minecraft.resources.Identifier;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class KaldeaMod implements ModInitializer {
	public static final String MOD_ID = "kaldea";

	public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

	@Override
	public void onInitialize() {
		// 模组加载入口：M0 只打印日志，后续里程碑在这里注册方块/物品/事件。
		LOGGER.info("[凯尔迪亚] 模组加载完成，世界正在苏醒……");
	}

	public static Identifier id(String path) {
		return Identifier.fromNamespaceAndPath(MOD_ID, path);
	}
}
