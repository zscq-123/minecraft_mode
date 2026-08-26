package com.kaldea.mc.item;

import com.kaldea.mc.KaldeaMod;

import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.ResourceKey;
import net.minecraft.world.item.Item;

public final class KaldeaItems {
	public static final Item COPPER_COIN = register("copper_coin");
	public static final Item SILVER_COIN = register("silver_coin");
	public static final Item GOLD_COIN = register("gold_coin");

	private KaldeaItems() {
	}

	private static Item register(String name) {
		ResourceKey<Item> key = ResourceKey.create(Registries.ITEM, KaldeaMod.id(name));
		Item item = new Item(new Item.Properties().setId(key));
		return Registry.register(BuiltInRegistries.ITEM, key, item);
	}

	public static void init() {
		// 静态字段在类加载时完成注册，这里仅确保类被初始化。
	}
}
