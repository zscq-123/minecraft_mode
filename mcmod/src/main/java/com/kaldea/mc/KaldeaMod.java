package com.kaldea.mc;

import com.kaldea.mc.command.KaldeaCommand;
import com.kaldea.mc.item.KaldeaItems;
import com.kaldea.mc.magic.KaldeaMagic;
import com.kaldea.mc.magic.KaldeaMagicItems;
import com.kaldea.mc.networking.KaldeaMagicNetworking;
import com.kaldea.mc.reputation.KaldeaReputation;
import com.kaldea.mc.village.KaldeaTrades;
import com.kaldea.mc.weapon.KaldeaWeapons;

import net.fabricmc.api.ModInitializer;

import net.minecraft.resources.Identifier;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class KaldeaMod implements ModInitializer {
	public static final String MOD_ID = "kaldea";

	public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

	@Override
	public void onInitialize() {
		KaldeaItems.init();
		KaldeaTrades.init();
		KaldeaReputation.init();
		KaldeaCommand.init();
		KaldeaMagicItems.init();
		KaldeaMagic.init();
		KaldeaMagicNetworking.init();
		KaldeaWeapons.init();
		LOGGER.info("[凯尔迪亚] 模组加载完成，世界正在苏醒……");
	}

	public static Identifier id(String path) {
		return Identifier.fromNamespaceAndPath(MOD_ID, path);
	}
}
