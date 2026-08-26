package com.kaldea.mc.networking;

import com.kaldea.mc.KaldeaMod;

import net.minecraft.network.RegistryFriendlyByteBuf;
import net.minecraft.network.codec.ByteBufCodecs;
import net.minecraft.network.codec.StreamCodec;
import net.minecraft.network.protocol.common.custom.CustomPacketPayload;

public record SelectSpellPayload(int spellIndex) implements CustomPacketPayload {
	public static final Type<SelectSpellPayload> TYPE =
			new CustomPacketPayload.Type<>(KaldeaMod.id("select_spell"));
	public static final StreamCodec<RegistryFriendlyByteBuf, SelectSpellPayload> STREAM_CODEC =
			StreamCodec.composite(
					ByteBufCodecs.VAR_INT,
					SelectSpellPayload::spellIndex,
					SelectSpellPayload::new);

	@Override
	public Type<? extends CustomPacketPayload> type() {
		return TYPE;
	}
}
