package com.kaldea.mc.magic;

import com.kaldea.mc.KaldeaMod;
import com.kaldea.mc.item.KaldeaScrollItem;
import com.kaldea.mc.item.KaldeaWandItem;

import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.ResourceKey;
import net.minecraft.world.item.Item;

public final class KaldeaMagicItems {
	public static final Item WAND = register("wand", new KaldeaWandItem(properties("wand").stacksTo(1)));
	public static final Item SCROLL_FIREBALL = register("scroll_fireball", scroll("scroll_fireball", KaldeaSpells.FIREBALL));
	public static final Item SCROLL_FROST_NOVA = register("scroll_frost_nova", scroll("scroll_frost_nova", KaldeaSpells.FROST_NOVA));
	public static final Item SCROLL_CHAIN_LIGHTNING = register("scroll_chain_lightning", scroll("scroll_chain_lightning", KaldeaSpells.CHAIN_LIGHTNING));
	public static final Item SCROLL_STONE_SKIN = register("scroll_stone_skin", scroll("scroll_stone_skin", KaldeaSpells.STONE_SKIN));
	public static final Item SCROLL_HOLY_LIGHT = register("scroll_holy_light", scroll("scroll_holy_light", KaldeaSpells.HOLY_LIGHT));
	public static final Item SCROLL_SHADOW_STEP = register("scroll_shadow_step", scroll("scroll_shadow_step", KaldeaSpells.SHADOW_STEP));

	private KaldeaMagicItems() {
	}

	private static Item.Properties properties(String name) {
		return new Item.Properties().setId(ResourceKey.create(Registries.ITEM, KaldeaMod.id(name)));
	}

	private static Item scroll(String name, KaldeaSpells spell) {
		return new KaldeaScrollItem(properties(name), spell);
	}

	private static Item register(String name, Item item) {
		return Registry.register(BuiltInRegistries.ITEM, ResourceKey.create(Registries.ITEM, KaldeaMod.id(name)), item);
	}

	public static void init() {
		// 静态字段在类加载时完成注册。
	}
}
