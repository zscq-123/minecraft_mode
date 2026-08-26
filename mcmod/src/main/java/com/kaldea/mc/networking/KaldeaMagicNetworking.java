package com.kaldea.mc.networking;

import com.kaldea.mc.magic.KaldeaMagic;

import net.fabricmc.fabric.api.networking.v1.PayloadTypeRegistry;
import net.fabricmc.fabric.api.networking.v1.ServerPlayNetworking;

public final class KaldeaMagicNetworking {
	private KaldeaMagicNetworking() {
	}

	public static void init() {
		PayloadTypeRegistry.playC2S().register(SelectSpellPayload.TYPE, SelectSpellPayload.STREAM_CODEC);
		ServerPlayNetworking.registerGlobalReceiver(SelectSpellPayload.TYPE, (payload, context) ->
				KaldeaMagic.setSelected(context.player(), payload.spellIndex()));
	}
}
