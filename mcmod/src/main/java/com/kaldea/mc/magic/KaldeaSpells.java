package com.kaldea.mc.magic;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.sounds.SoundEvents;
import net.minecraft.sounds.SoundSource;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.EntitySpawnReason;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.LightningBolt;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.projectile.hurtingprojectile.SmallFireball;
import net.minecraft.world.phys.Vec3;

/**
 * 六大基础法术：火球术 / 冰霜新星 / 闪电链 / 石肤术 / 圣光治愈 / 暗影步。
 */
public enum KaldeaSpells {
	FIREBALL("fireball", 15, 20, KaldeaSpells::castFireball),
	FROST_NOVA("frost_nova", 20, 40, KaldeaSpells::castFrostNova),
	CHAIN_LIGHTNING("chain_lightning", 30, 60, KaldeaSpells::castChainLightning),
	STONE_SKIN("stone_skin", 15, 100, KaldeaSpells::castStoneSkin),
	HOLY_LIGHT("holy_light", 20, 60, KaldeaSpells::castHolyLight),
	SHADOW_STEP("shadow_step", 25, 60, KaldeaSpells::castShadowStep);

	public final String id;
	public final int manaCost;
	public final int cooldownTicks;
	public final String langKey;
	private final SpellEffect effect;

	KaldeaSpells(String id, int manaCost, int cooldownTicks, SpellEffect effect) {
		this.id = id;
		this.manaCost = manaCost;
		this.cooldownTicks = cooldownTicks;
		this.langKey = "spell.kaldea." + id;
		this.effect = effect;
	}

	public void cast(ServerLevel level, ServerPlayer player) {
		effect.apply(level, player);
	}

	public static KaldeaSpells byIndex(int index) {
		KaldeaSpells[] values = values();
		return values[Math.floorMod(index, values.length)];
	}

	public static KaldeaSpells byId(String id) {
		for (KaldeaSpells spell : values()) {
			if (spell.id.equalsIgnoreCase(id)) {
				return spell;
			}
		}
		return null;
	}

	@FunctionalInterface
	private interface SpellEffect {
		void apply(ServerLevel level, ServerPlayer player);
	}

	private static void castFireball(ServerLevel level, ServerPlayer player) {
		Vec3 look = player.getLookAngle();
		SmallFireball fireball = new SmallFireball(level, player, look.scale(1.8));
		fireball.setPos(player.getEyePosition().add(look.scale(0.5)));
		level.addFreshEntity(fireball);
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.BLAZE_SHOOT, SoundSource.PLAYERS, 1.0F, 1.0F);
	}

	private static void castFrostNova(ServerLevel level, ServerPlayer player) {
		for (Entity entity : level.getEntities(player, player.getBoundingBox().inflate(4.0),
				e -> e instanceof LivingEntity living && living.isAlive())) {
			LivingEntity target = (LivingEntity) entity;
			target.addEffect(new MobEffectInstance(MobEffects.SLOWNESS, 100, 2));
			target.hurtServer(level, player.damageSources().magic(), 2.0F);
		}
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.POWDER_SNOW_BREAK, SoundSource.PLAYERS, 1.0F, 0.9F);
	}

	private static void castChainLightning(ServerLevel level, ServerPlayer player) {
		Vec3 look = player.getLookAngle();
		LivingEntity target = null;
		double best = 0.85;
		for (Entity entity : level.getEntities(player, player.getBoundingBox().inflate(24.0),
				e -> e instanceof LivingEntity living && living.isAlive())) {
			LivingEntity living = (LivingEntity) entity;
			Vec3 to = living.getEyePosition().subtract(player.getEyePosition()).normalize();
			double dot = to.dot(look);
			if (dot > best) {
				best = dot;
				target = living;
			}
		}
		if (target == null) {
			return;
		}
		LightningBolt bolt = EntityType.LIGHTNING_BOLT.create(level, EntitySpawnReason.TRIGGERED);
		if (bolt != null) {
			bolt.setPos(target.getX(), target.getY(), target.getZ());
			bolt.setVisualOnly(true);
			level.addFreshEntity(bolt);
		}
		target.hurtServer(level, player.damageSources().magic(), 6.0F);
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.LIGHTNING_BOLT_THUNDER, SoundSource.PLAYERS, 1.0F, 0.8F);
		int chained = 0;
		LivingEntity lightningTarget = target;
		for (Entity entity : level.getEntities((Entity) null, lightningTarget.getBoundingBox().inflate(6.0),
				e -> e instanceof LivingEntity living && living.isAlive()
						&& living != player && living != lightningTarget)) {
			if (chained++ >= 2) {
				break;
			}
			((LivingEntity) entity).hurtServer(level, player.damageSources().magic(), 4.0F);
		}
	}

	private static void castStoneSkin(ServerLevel level, ServerPlayer player) {
		player.addEffect(new MobEffectInstance(MobEffects.RESISTANCE, 200, 2));
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.LODESTONE_PLACE, SoundSource.PLAYERS, 1.0F, 0.8F);
	}

	private static void castHolyLight(ServerLevel level, ServerPlayer player) {
		player.heal(6.0F);
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.PLAYER_LEVELUP, SoundSource.PLAYERS, 1.0F, 1.0F);
	}

	private static void castShadowStep(ServerLevel level, ServerPlayer player) {
		Vec3 look = player.getLookAngle();
		BlockPos lastSafe = player.blockPosition();
		for (int i = 1; i <= 12; i++) {
			Vec3 next = player.getEyePosition().add(look.scale(i));
			BlockPos blockPos = BlockPos.containing(next);
			if (!level.getBlockState(blockPos).isAir() || !level.getBlockState(blockPos.above()).isAir()) {
				break;
			}
			lastSafe = blockPos;
		}
		player.teleportTo(lastSafe.getX() + 0.5, lastSafe.getY(), lastSafe.getZ() + 0.5);
		level.playSound(null, player.getX(), player.getY(), player.getZ(),
				SoundEvents.ENDERMAN_TELEPORT, SoundSource.PLAYERS, 1.0F, 0.9F);
	}
}
