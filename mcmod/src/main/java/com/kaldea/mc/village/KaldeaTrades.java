package com.kaldea.mc.village;

import com.kaldea.mc.KaldeaMod;
import com.kaldea.mc.item.KaldeaItems;
import com.kaldea.mc.magic.KaldeaMagicItems;
import com.kaldea.mc.reputation.KaldeaReputation;
import com.kaldea.mc.weapon.KaldeaWeapons;

import net.fabricmc.fabric.api.object.builder.v1.trade.TradeOfferHelper;
import net.minecraft.resources.ResourceKey;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.npc.villager.AbstractVillager;
import net.minecraft.world.entity.npc.villager.VillagerProfession;
import net.minecraft.world.entity.npc.villager.VillagerTrades;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.trading.ItemCost;
import net.minecraft.world.item.trading.MerchantOffer;
import net.minecraft.world.level.ItemLike;

public final class KaldeaTrades {
	private KaldeaTrades() {
	}

	public static void init() {
		// 铁匠：护甲 / 武器 / 工具
		offer(VillagerProfession.ARMORER, 1, "铁匠", sell(Items.IRON_CHESTPLATE, 24));
		offer(VillagerProfession.ARMORER, 1, "铁匠", buy(Items.IRON_INGOT, 1, 6));
		offer(VillagerProfession.WEAPONSMITH, 2, "铁匠", sell(Items.IRON_SWORD, 18));
		offer(VillagerProfession.TOOLSMITH, 2, "铁匠", sell(Items.IRON_PICKAXE, 20));
		offer(VillagerProfession.WEAPONSMITH, 2, "铁匠", sell(KaldeaWeapons.STEEL_SWORD, 22));
		offer(VillagerProfession.WEAPONSMITH, 2, "铁匠", sell(KaldeaWeapons.MITHRIL_SWORD, 30));
		offer(VillagerProfession.WEAPONSMITH, 3, "铁匠", sell(KaldeaWeapons.ADAMANT_SWORD, 45));
		offer(VillagerProfession.WEAPONSMITH, 3, "铁匠", sell(KaldeaWeapons.DRAGON_CRYSTAL_SWORD, 60));

		// 药剂师：药水材料
		offer(VillagerProfession.CLERIC, 1, "药剂师", sell(Items.REDSTONE, 4, 4));
		offer(VillagerProfession.CLERIC, 2, "药剂师", sell(Items.GLOWSTONE_DUST, 4, 8));
		offer(VillagerProfession.CLERIC, 1, "药剂师", buy(Items.GLASS_BOTTLE, 3, 2));

		// 法师：书与附魔书
		offer(VillagerProfession.LIBRARIAN, 1, "法师", sell(Items.BOOK, 6));
		offer(VillagerProfession.LIBRARIAN, 2, "法师", sell(Items.ENCHANTED_BOOK, 10));
		offer(VillagerProfession.LIBRARIAN, 1, "法师", buy(Items.PAPER, 12, 3));
		offer(VillagerProfession.LIBRARIAN, 2, "法师", sell(KaldeaMagicItems.SCROLL_FIREBALL, 12));
		offer(VillagerProfession.LIBRARIAN, 2, "法师", sell(KaldeaMagicItems.SCROLL_HOLY_LIGHT, 14));
		offer(VillagerProfession.LIBRARIAN, 3, "法师", sell(KaldeaMagicItems.SCROLL_SHADOW_STEP, 16));
		offer(VillagerProfession.LIBRARIAN, 3, "法师", sell(KaldeaMagicItems.WAND, 40));

		// 农民：粮食
		offer(VillagerProfession.FARMER, 1, "农民", buy(Items.WHEAT, 8, 2));
		offer(VillagerProfession.FARMER, 1, "农民", sell(Items.BREAD, 2, 3));
		offer(VillagerProfession.FARMER, 2, "农民", sell(Items.APPLE, 2, 4));

		// 屠户：肉
		offer(VillagerProfession.BUTCHER, 1, "屠户", buy(Items.BEEF, 4, 3));
		offer(VillagerProfession.BUTCHER, 1, "屠户", sell(Items.COOKED_BEEF, 2, 4));

		// 猎人：弓矢
		offer(VillagerProfession.FLETCHER, 1, "猎人", buy(Items.FEATHER, 8, 2));
		offer(VillagerProfession.FLETCHER, 1, "猎人", sell(Items.ARROW, 8, 4));

		// 牧民：羊毛与剪刀
		offer(VillagerProfession.SHEPHERD, 1, "牧民", buy(Items.WHITE_WOOL, 4, 2));
		offer(VillagerProfession.SHEPHERD, 2, "牧民", sell(Items.SHEARS, 8));

		// 工匠：石料
		offer(VillagerProfession.MASON, 1, "工匠", buy(Items.CLAY_BALL, 4, 2));
		offer(VillagerProfession.MASON, 1, "工匠", sell(Items.BRICK, 6, 4));
		offer(VillagerProfession.MASON, 2, "工匠", sell(Items.STONE_BRICKS, 4, 5));

		// 皮匠：皮革
		offer(VillagerProfession.LEATHERWORKER, 1, "皮匠", buy(Items.LEATHER, 3, 4));
		offer(VillagerProfession.LEATHERWORKER, 1, "皮匠", sell(Items.LEATHER_HELMET, 12));

		// 渔夫：鱼
		offer(VillagerProfession.FISHERMAN, 1, "渔夫", buy(Items.COD, 4, 3));
		offer(VillagerProfession.FISHERMAN, 1, "渔夫", sell(Items.COOKED_COD, 2, 4));

		// 商人：罗盘与地图
		offer(VillagerProfession.CARTOGRAPHER, 1, "商人", sell(Items.COMPASS, 16));
		offer(VillagerProfession.CARTOGRAPHER, 1, "商人", buy(Items.PAPER, 8, 4));
		offer(VillagerProfession.CARTOGRAPHER, 2, "商人", sell(Items.MAP, 12));

		KaldeaMod.LOGGER.info("[凯尔迪亚] 人类社会交易菜单注册完成（铜币计价）");
	}

	/**
	 * 注册某职业某等级的一笔交易。
	 */
	private static void offer(ResourceKey<VillagerProfession> profession, int level, String displayName,
			VillagerTrades.ItemListing listing) {
		TradeOfferHelper.registerVillagerOffers(profession, level, factories -> {
			factories.add(listing);
			KaldeaMod.LOGGER.info("[凯尔迪亚] 交易菜单：{} L{} 已就绪", displayName, level);
		});
	}

	/** 玩家付铜币买商品。 */
	private static VillagerTrades.ItemListing sell(ItemLike goods, int priceCopper) {
		return new CoinTrade(goods, 1, priceCopper, false);
	}

	/** 玩家付铜币买一组商品。 */
	private static VillagerTrades.ItemListing sell(ItemLike goods, int count, int priceCopper) {
		return new CoinTrade(goods, count, priceCopper, false);
	}

	/** 玩家卖商品给村民，换取铜币。 */
	private static VillagerTrades.ItemListing buy(ItemLike goods, int goodsCount, int payoutCopper) {
		return new CoinTrade(goods, goodsCount, payoutCopper, true);
	}

	/**
	 * 以铜币计价的交易：声望越高，买价越便宜、卖价越高。
	 */
	private record CoinTrade(ItemLike goods, int goodsCount, int coinPrice, boolean paysPlayer)
			implements VillagerTrades.ItemListing {

		@Override
		public MerchantOffer getOffer(ServerLevel level, Entity entity, RandomSource random) {
			int reputation = 0;
			if (entity instanceof AbstractVillager villager
					&& villager.getTradingPlayer() instanceof ServerPlayer player) {
				reputation = KaldeaReputation.get(player);
			}
			int price = coinPrice;
			if (paysPlayer) {
				price += reputation / 10;
			} else {
				price = Math.max(1, price - reputation / 10);
			}
			if (paysPlayer) {
				return new MerchantOffer(
						new ItemCost(goods, goodsCount),
						new ItemStack(KaldeaItems.COPPER_COIN, price),
						16, 2, 0.05F);
			}
			return new MerchantOffer(
					new ItemCost(KaldeaItems.COPPER_COIN, price),
					new ItemStack(goods, goodsCount),
					16, 2, 0.05F);
		}
	}
}
