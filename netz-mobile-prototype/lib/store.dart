part of 'prototype.dart';

const storeCategories = [
  'All',
  'Rackets',
  'Shuttles',
  'Shoes',
  'Apparel',
  'Accessories',
];
const storeIcons = [
  Icons.grid_view_rounded,
  Icons.sports_tennis,
  Icons.sports_tennis_rounded,
  Icons.ice_skating_rounded,
  Icons.checkroom_rounded,
  Icons.shopping_bag_rounded,
];

extension _StoreScreens on _PrototypeState {
  List<List<String>> get products => [
    [
      'Aero Control racket',
      'Rackets',
      '2499',
      'Net Z',
      'Professional racket',
      'racket',
    ],
    [
      'Feather Pro 12',
      'Shuttles',
      '2200',
      'Net Z',
      'Shuttlecock · 12 pcs',
      'shuttles',
    ],
    [
      'Court Pro shoes',
      'Shoes',
      '3299',
      'Net Z',
      'Badminton court shoes',
      'shoes',
    ],
    ['Training tee', 'Apparel', '899', 'Net Z', 'Lightweight sportswear', ''],
    [
      'Tournament kit bag',
      'Accessories',
      '1899',
      'Net Z',
      'Your match-day essentials',
      '',
    ],
  ];
  List<List<String>> get filteredProducts => products
      .where(
        (p) =>
            (category == 'All' ||
                !storeCategories.contains(category) ||
                p[1] == category) &&
            (storeBrand == 'All' || p[3] == storeBrand) &&
            (query.isEmpty ||
                '${p[0]} ${p[1]} ${p[3]}'.toLowerCase().contains(
                  query.toLowerCase(),
                )),
      )
      .toList();
  String productAsset(String name) {
    final p = products.where((p) => p[0] == name).firstOrNull;
    return p != null && p[5].isNotEmpty
        ? 'assets/product-${p[5]}.png'
        : 'assets/shop.png';
  }

  void openProduct(List<String> p) {
    update(() {
      selectedProduct = p[0];
      productPrice = int.parse(p[2]);
    });
    go('product');
  }

  void addProduct(List<String> p) {
    update(() {
      bag[p[0]] = (bag[p[0]] ?? 0) + 1;
      bagPrices[p[0]] = int.parse(p[2]);
    });
    notice('${p[0]} added to your bag · demo');
  }

  Widget storePage() => body([
    Row(
      children: [
        Expanded(
          child: pageTitle(
            'Store',
            'Premium badminton gear for a better game.',
            backButton: false,
          ),
        ),
        IconButton(
          tooltip: 'Shopping bag',
          onPressed: () => go('cart'),
          style: IconButton.styleFrom(backgroundColor: Z.lavender),
          icon: Badge(
            label: Text('$cart'),
            child: const NetzIcon(Icons.shopping_cart_outlined, color: Z.blue),
          ),
        ),
      ],
    ),
    searchBar(
      'Search products, brands, accessories…',
      onChanged: (v) => update(() => query = v),
    ),
    Z.gap,
    ReferenceBanner(
      title: 'Better Gear',
      accent: 'Brighter Play',
      copy: 'Explore quality badminton\nequipment, apparel and accessories.',
      asset: 'assets/shop.png',
      store: true,
      action: () => openProduct(products.first),
    ),
    Z.gap,
    LayoutBuilder(
      builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(12) / 12 > 1.15;
        final tileWidth = large ? 74.0 : (box.maxWidth - 5 * 6) / 6;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(storeCategories.length, (i) {
              final active = category == storeCategories[i];
              return Padding(
                padding: EdgeInsets.only(right: i == 5 ? 0 : 6),
                child: Semantics(
                  selected: active,
                  button: true,
                  child: InkWell(
                    onTap: () => update(() {
                      category = storeCategories[i];
                      storeBrand = 'All';
                    }),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: motionOff
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      width: tileWidth,
                      constraints: const BoxConstraints(
                        minHeight: MobileSize.categoryHeight,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 1,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: active
                              ? [const Color(0xffdfd6ff), Colors.white]
                              : [Z.lavender, const Color(0xfff1f6ff)],
                        ),
                        border: Border.all(
                          color: active
                              ? Z.violet.withValues(alpha: .6)
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          NetzIcon(
                            storeIcons[i],
                            color: i.isEven ? Z.violet : Z.blue,
                            size: 23,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            storeCategories[i],
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 8,
                              color: active ? Z.violet : Z.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    ),
    SectionTitle(
      storeBrand == 'All' ? 'Featured Products' : '$storeBrand products',
      label: 'See all',
      action: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Z.background,
        builder: (_) => SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: .75,
            builder: (_, scroll) => ListView(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              children: [
                Text('All products', style: Z.theme.textTheme.titleLarge),
                Z.gap,
                for (final p in products)
                  InfoRow(
                    p[0],
                    '${p[1]} · ₹${p[2]}',
                    icon: Icons.shopping_bag_outlined,
                    onTap: () {
                      Navigator.pop(context);
                      openProduct(p);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
    if (filteredProducts.isEmpty)
      InfoRow(
        'No products found',
        'Try another category or brand. Tap to reset.',
        icon: Icons.search_off,
        onTap: () => update(() {
          category = 'All';
          storeBrand = 'All';
          query = '';
        }),
      )
    else
      LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
          final columns = MobileSize.productColumns(box.maxWidth, scale);
          final width =
              (box.maxWidth - (columns - 1) * MobileSize.productGap) / columns;
          final shown =
              category == 'All' && query.isEmpty && storeBrand == 'All'
              ? filteredProducts.take(3).toList()
              : filteredProducts;
          return Wrap(
            spacing: MobileSize.productGap,
            runSpacing: MobileSize.gap,
            children: [
              for (final p in shown)
                SizedBox(width: width, child: productCard(p)),
            ],
          );
        },
      ),
    Z.gap,
    Panel(
      color: Z.lavender,
      padding: 12,
      onTap: () => notice(
        'Offers preview. No discount is active until commerce launches.',
      ),
      child: Row(
        children: [
          const FeatureIcon(Icons.discount_rounded, color: Z.violet, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Special Offers', style: Z.theme.textTheme.titleMedium),
                const Text(
                  'Member savings & seasonal deals',
                  style: TextStyle(fontSize: 10, color: Z.muted),
                ),
              ],
            ),
          ),
          const NetzIcon(Icons.chevron_right, color: Z.violet),
        ],
      ),
    ),
    SectionTitle(
      'Popular Brands',
      label: 'See all',
      action: () => notice(
        'Brand catalogue preview. Partner inventory will be connected at commerce launch.',
      ),
    ),
    SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final brand in ['YONEX', 'LI-NING', 'VICTOR', 'ASICS', 'adidas'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => update(() {
                  storeBrand = brand;
                  category = 'All';
                  query = '';
                }),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 64,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Z.lavender,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    brand,
                    style: TextStyle(
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w900,
                      color: brand == 'YONEX'
                          ? Z.green
                          : brand == 'LI-NING'
                          ? Colors.red
                          : Z.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
    previewNote(
      'Demo catalogue · illustrative product photos and prices. Brand names are reference labels, not confirmed sellers. Collection and home delivery at commerce launch.',
    ),
  ]);
  Widget productCard(List<String> p) {
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return Panel(
      padding: 0,
      onTap: () => openProduct(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(MobileSize.cardRadius),
            ),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.1,
                  child: Image.asset(productAsset(p[0]), fit: BoxFit.cover),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    tooltip: savedProducts.contains(p[0])
                        ? 'Unsave ${p[0]}'
                        : 'Save ${p[0]}',
                    constraints: const BoxConstraints(
                      minWidth: MobileSize.compactTarget,
                      minHeight: MobileSize.compactTarget,
                    ),
                    iconSize: 18,
                    color: Z.violet,
                    onPressed: () => update(() {
                      savedProducts.contains(p[0])
                          ? savedProducts.remove(p[0])
                          : savedProducts.add(p[0]);
                    }),
                    icon: NetzIcon(
                      savedProducts.contains(p[0])
                          ? Icons.favorite
                          : Icons.favorite_border,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p[3],
                  style: const TextStyle(
                    fontSize: 8,
                    letterSpacing: .8,
                    color: Z.muted,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 28 * scale,
                  child: Text(
                    p[0],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(
                  height: 24 * scale,
                  child: Text(
                    p[4],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1.2,
                      color: Z.muted,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '₹${p[2]}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add ${p[0]} to bag',
                      onPressed: () => addProduct(p),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: MobileSize.compactTarget,
                        minHeight: MobileSize.compactTarget,
                      ),
                      icon: Container(
                        width: 27,
                        height: 27,
                        decoration: BoxDecoration(
                          gradient: Z.gradient,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const NetzIcon(
                          Icons.add_shopping_cart_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
