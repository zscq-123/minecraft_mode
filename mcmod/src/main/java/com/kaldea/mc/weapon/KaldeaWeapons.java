package com.kaldea.mc.weapon;

import com.kaldea.mc.KaldeaMod;

import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.ResourceKey;
import net.minecraft.world.entity.EquipmentSlotGroup;
import net.minecraft.world.entity.ai.attributes.AttributeModifier;
import net.minecraft.world.entity.ai.attributes.Attributes;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.component.ItemAttributeModifiers;

/**
 * 剑之阶梯：铁（原版）→ 精钢 → 秘银 → 精金 → 龙晶。
 */
public final class KaldeaWeapons {
	public static final Item STEEL_SWORD = register("steel_sword",
			sword("steel_sword", 6.5, -2.4, 350, 12));
	public static final Item MITHRIL_SWORD = register("mithril_sword",
			sword("mithril_sword", 7.0, -2.4, 500, 18));
	public static final Item ADAMANT_SWORD = register("adamant_sword",
			sword("adamant_sword", 8.0, -2.4, 800, 20));
	public static final Item DRAGON_CRYSTAL_SWORD = register("dragon_crystal_sword",
			sword("dragon_crystal_sword", 9.5, -2.2, 1200, 25));

	private KaldeaWeapons() {
	}

	private static Item sword(String name, double damage, double attackSpeed, int durability, int enchantability) {
		ResourceKey<Item> key = ResourceKey.create(Registries.ITEM, KaldeaMod.id(name));
		ItemAttributeModifiers modifiers = ItemAttributeModifiers.builder()
				.add(Attributes.ATTACK_DAMAGE,
						new AttributeModifier(Item.BASE_ATTACK_DAMAGE_ID, damage, AttributeModifier.Operation.ADD_VALUE),
						EquipmentSlotGroup.MAINHAND)
				.add(Attributes.ATTACK_SPEED,
						new AttributeModifier(Item.BASE_ATTACK_SPEED_ID, attackSpeed, AttributeModifier.Operation.ADD_VALUE),
						EquipmentSlotGroup.MAINHAND)
				.build();
		return new Item(new Item.Properties()
				.setId(key)
				.durability(durability)
				.enchantable(enchantability)
				.attributes(modifiers));
	}

	private static Item register(String name, Item item) {
		return Registry.register(BuiltInRegistries.ITEM, ResourceKey.create(Registries.ITEM, KaldeaMod.id(name)), item);
	}

	public static void init() {
		// 静态字段在类加载时完成注册。
	}
}
