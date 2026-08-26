package com.kaldea.mc.client;

import net.fabricmc.api.ClientModInitializer;

public class KaldeaModClient implements ClientModInitializer {
	@Override
	public void onInitializeClient() {
		KaldeaMagicClient.init();
	}
}
