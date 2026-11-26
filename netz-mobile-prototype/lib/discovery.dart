part of 'prototype.dart';

extension _DiscoveryScreens on _PrototypeState {
  Widget searchBar(
    String hint, {
    ValueChanged<String>? onChanged,
    VoidCallback? onTap,
  }) => TextField(
    readOnly: onTap != null,
    onTap: onTap,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Z.muted),
      prefixIcon: const NetzIcon(Icons.search_rounded, color: Z.muted),
      suffixIcon: IconButton(
        tooltip: 'Filters',
        onPressed: filters,
        icon: const NetzIcon(Icons.tune_rounded, color: Z.blue),
      ),
    ),
  );
  Future<void> filters() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Z.background,
    builder: (sheet) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            route == 'store'
                ? 'Find your next favourite'
                : 'Find your kind of court',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Z.gap,
          Text(
            route == 'store'
                ? 'Choose a product category.'
                : 'Choose a venue type. Prices shown are sample hourly rates.',
            style: TextStyle(color: Z.muted),
          ),
          Z.gap,
          Wrap(
            spacing: 8,
            children:
                (route == 'store'
                        ? storeCategories
                        : ['All', 'Indoor', 'Outdoor', 'Premium'])
                    .map(
                      (v) => ActionChip(
                        label: Text(v),
                        onPressed: () {
                          Navigator.pop(sheet);
                          if (route != 'store' && route != 'venues') {
                            go('venues');
                          }
                          update(() => category = v);
                        },
                      ),
                    )
                    .toList(),
          ),
          Z.gap,
          ActionButton(
            route == 'store' ? 'Show all products' : 'Show all venues',
            onTap: () {
              update(() {
                category = 'All';
                query = '';
              });
              Navigator.pop(sheet);
              if (route != 'store' && route != 'venues') go('venues');
            },
          ),
        ],
      ),
    ),
  );
  Widget home() => body([
    searchBar('Search courts, locations, coaching…', onTap: () => go('venues')),
    Z.gap,
    ReferenceBanner(
      title: 'Play More',
      accent: 'Live Better',
      copy: 'Book courts, join coaching,\nget memberships and be part\nof the badminton community.',
      asset: 'assets/hero.png',
      action: () => go('venues'),
    ),
    const SizedBox(height: 12),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              onTap: () => go('venues'),
              child: Container(
                height:
                    MobileSize.homePromoHeight *
                    MediaQuery.textScalerOf(context).scale(14) /
                    14,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/court-tile-v2.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xf20c1c36),
                        Color(0xc7142945),
                        Color(0x00142945),
                      ],
                      stops: [0, .5, .85],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FeatureIcon(
                        Icons.grid_4x4_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Book a\nCourt',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                      Z.small,
                      const Text(
                        'Find your court.\nPlay your way.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xffe4edf8),
                        ),
                      ),
                      const Spacer(),
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: NetzIcon(
                          Icons.arrow_forward_rounded,
                          color: Z.violet,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              promoTile(
                'Coaching',
                'Learn from the\nright coach.',
                Icons.sports_rounded,
                'assets/coach-tile-v2.png',
                () => go('academy'),
              ),
              const SizedBox(height: 12),
              promoTile(
                'Membership',
                'More play.\nMore possibility.',
                Icons.workspace_premium_rounded,
                'assets/academy.png',
                () => go('membership'),
              ),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 12),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        shortcut('Academic', Icons.school_rounded, Z.blue, 'academy'),
        shortcut('Events', Icons.event_available_rounded, Z.violet, 'calendar'),
        shortcut(
          'Fitness &\nNutrition',
          Icons.favorite_rounded,
          const Color(0xffe94383),
          'nutrition',
        ),
        shortcut('Store', Icons.storefront_rounded, Z.blue, 'store'),
      ],
    ),
    SectionTitle('Venues near you', action: () => go('venues')),
    suggestedVenues(),
    SectionTitle(
      'Play together',
      action: () => go('games'),
      label: 'See games',
    ),
    const Text(
      'Hosted games nearby · find your next playing circle.',
      style: TextStyle(color: Z.muted),
    ),
    Z.gap,
    gameCard(sampleGames.first),
    SectionTitle('Your game plan', action: () => go('calendar')),
    InfoRow(
      booked ? 'Your court is booked' : 'Make room for a little play',
      booked
          ? '$selectedVenue · ${slots.join(', ')}'
          : 'Bookings, training and games in one calendar',
      icon: Icons.calendar_month,
      onTap: () => go(booked ? 'confirmed' : 'calendar'),
    ),
    previewNote(
      'Interactive design concept · all names, prices and ratings are examples.',
    ),
  ]);
  Widget promoTile(
    String title,
    String subtitle,
    IconData icon,
    String asset,
    VoidCallback action,
  ) {
    final member = title == 'Membership';
    return ClipRRect(
      borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      child: InkWell(
        onTap: action,
        child: SizedBox(
          height: 120 * MediaQuery.textScalerOf(context).scale(14) / 14,
          child: Stack(
            children: [
              Positioned.fill(
                child: member
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xfff0eaff),
                              Color(0xffe0dcff),
                              Color(0xffb7c8ff),
                            ],
                          ),
                        ),
                      )
                    : Image.asset(
                        asset,
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
              ),
              if (member)
                Positioned(
                  right: -25,
                  bottom: -25,
                  child: Transform.rotate(
                    angle: -.24,
                    child: Container(
                      width: 85,
                      height: 100,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff334769), Color(0xff09132d)],
                        ),
                        border: Border.all(
                          color: const Color(0xff7b8dc0),
                          width: .8,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33453686),
                            blurRadius: 12,
                            offset: Offset(-4, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Net',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Image.asset(
                                'assets/logo.png',
                                width: 22,
                                height: 22,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'MEMBER',
                            style: TextStyle(
                              fontSize: 6,
                              letterSpacing: 2,
                              color: Color(0xffb8b8f6),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            height: 2,
                            width: 25,
                            color: const Color(0xff9478ff),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: member
                          ? [const Color(0x00ffffff), const Color(0x00ffffff)]
                          : [
                              const Color(0xffecf4ff),
                              const Color(0xf5ecf4ff),
                              const Color(0x00ecf4ff),
                            ],
                      stops: member ? null : const [0, .45, .85],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FeatureIcon(
                      icon,
                      size: 30,
                      color: member ? Z.violet : Z.blue,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.25,
                        color: Color(0xff46506b),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget shortcut(
    String label,
    IconData icon,
    Color color,
    String destination,
  ) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => go(destination),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 84),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .055),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                FeatureIcon(icon, color: color, size: 32),
                const SizedBox(height: 9),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget venues() => body([
    pageTitle(
      'Venues',
      'Find and book the best badminton\nvenues near you.',
      backButton: false,
    ),
    searchBar(
      'Search venues, areas or city…',
      onChanged: (v) => update(() => query = v),
    ),
    Z.gap,
    SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ['All', 'Indoor', 'Outdoor', 'Premium']
            .map(
              (v) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: category == v,
                  onSelected: (_) => update(() => category = v),
                  label: Text(v),
                  avatar: NetzIcon(
                    v == 'All'
                        ? Icons.grid_view_rounded
                        : v == 'Outdoor'
                        ? Icons.wb_sunny_outlined
                        : v == 'Premium'
                        ? Icons.workspace_premium_outlined
                        : Icons.roofing_outlined,
                    size: 16,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    ),
    const SectionTitle('Featured venues'),
    ...venueFixtures
        .where(
          (v) =>
              (category == 'All' || v[2] == category) &&
              (query.isEmpty ||
                  '${v[0]} ${v[1]}'.toLowerCase().contains(
                    query.toLowerCase(),
                  )),
        )
        .map((v) => venueCard(v)),
    if (!venueFixtures.any(
      (v) =>
          (category == 'All' || v[2] == category) &&
          (query.isEmpty ||
              '${v[0]} ${v[1]}'.toLowerCase().contains(query.toLowerCase())),
    ))
      Panel(
        child: Column(
          children: [
            const NetzIcon(Icons.search_off, size: 48, color: Z.muted),
            Z.gap,
            const Text('No courts match those filters.'),
            Z.gap,
            ActionButton(
              'Reset filters',
              onTap: () => update(() {
                query = '';
                category = 'All';
              }),
            ),
          ],
        ),
      ),
    previewNote(
      'Illustrative venue photos, ratings and prices. Availability is simulated.',
    ),
  ]);
  List<List<String>> get venueFixtures => [
    ['Smash Arena', 'HSR Layout, Bengaluru', 'Indoor', '4.8', '400'],
    ['Net Z Sports Hub', 'Koramangala, Bengaluru', 'Premium', '4.9', '500'],
    ['PlayPoint Badminton', 'Whitefield, Bengaluru', 'Outdoor', '4.6', '350'],
  ];
  Widget venueCard(List<String> v) => Padding(
    padding: const EdgeInsets.only(bottom: MobileSize.gap),
    child: Panel(
      padding: 6,
      onTap: () {
        update(() => selectedVenue = v[0]);
        go('venue');
      },
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset('assets/court.png', fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 6,
                      left: 4,
                      child: Tag(v[2], icon: Icons.bolt_rounded),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v[0], style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      v[1],
                      style: const TextStyle(fontSize: 10, color: Z.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '★ ${v[3]} · sample reviews',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final item in [
                          (Icons.local_parking, 'Parking'),
                          (Icons.wc, 'Washroom'),
                          (Icons.storefront, 'Pro Shop'),
                          (Icons.ac_unit, 'AC'),
                        ])
                          Expanded(
                            child: Column(
                              children: [
                                FeatureIcon(item.$1, size: 24),
                                const SizedBox(height: 3),
                                Text(
                                  item.$2,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 7,
                                    color: Z.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          '₹${v[4]}/hr',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            update(() => selectedVenue = v[0]);
                            go('venue');
                          },
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              78,
                              MobileSize.compactTarget,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: Z.gradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Book Now →',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget venue() => body([
    pageTitle(selectedVenue, 'Bengaluru · 1.8 km away · Sample venue'),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/court.png',
        height: 215,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Z.gap,
    Row(
      children: [
        const Expanded(
          child: Tag('★ 4.8 · sample reviews', color: Color(0xff9d6500)),
        ),
        IconButton(
          tooltip: favourite ? 'Remove favourite' : 'Save venue',
          onPressed: () => update(() => favourite = !favourite),
          icon: NetzIcon(
            favourite ? Icons.favorite : Icons.favorite_border,
            color: Z.violet,
          ),
        ),
      ],
    ),
    Z.gap,
    const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Tag('Indoor', icon: Icons.home_outlined),
        Tag('Parking', icon: Icons.local_parking),
        Tag('Showers', icon: Icons.shower_outlined),
        Tag('Pro shop', icon: Icons.storefront),
      ],
    ),
    const SectionTitle('A great place for your next game'),
    const Text(
      'Bright courts, comfortable spaces and a community that loves badminton. Bring non-marking shoes and arrive ten minutes before your session.',
    ),
    Z.gap,
    InfoRow(
      'View venue policy',
      'Cancellation and rescheduling terms are shown before checkout.',
      icon: Icons.policy_outlined,
      onTap: () => go('terms'),
    ),
    ActionButton(
      'Choose court & time',
      onTap: () {
        update(() {
          slots.clear();
          rental = false;
          checkoutAccepted = false;
        });
        go('slots');
      },
    ),
  ]);
  Widget academy() => body([
    ArtBanner(
      title: 'Learn Today',
      accent: 'Play Tomorrow',
      subtitle: 'Find your academy.\nBuild a brighter game.',
      asset: 'assets/academy.png',
      eyebrow: 'ACADEMIC',
      label: 'Explore academies',
      height: 230,
      action: () => go('academy-detail'),
    ),
    if (grants.isNotEmpty) ...[
      Z.gap,
      InfoRow(
        'Your academy spaces',
        'Switch to your assigned student, parent or teaching profile',
        icon: Icons.swap_horiz,
        onTap: switcher,
      ),
    ],
    const SectionTitle('Academies near you'),
    Panel(
      onTap: () => go('academy-detail'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Image.asset(
              'assets/court.png',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Z.gap,
          Text(
            'Net Z Rajajinagar Academy',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Z.small,
          const Text(
            'Structured training · Beginner to advanced',
            style: TextStyle(color: Z.muted),
          ),
          Z.small,
          const Tag('★ 4.8 · 87 sample reviews'),
          Z.gap,
          ActionButton('View academy', onTap: () => go('academy-detail')),
        ],
      ),
    ),
    const SectionTitle('Meet your next coach'),
    InfoRow(
      'Ravi · Singles & footwork',
      'View coaching approach, programmes and sample reviews',
      icon: Icons.sports,
      onTap: () => go('coach-profile'),
    ),
    previewNote(
      'Academy browsing is public. Private records require an approved relationship.',
    ),
  ]);
  Widget academyDetail() => body([
    pageTitle(
      'Rajajinagar Academy',
      'Grow your confidence, one rally at a time.',
    ),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/court.png',
        height: 144,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Z.gap,
    const Wrap(
      spacing: 8,
      children: [
        Tag('★ 4.8 · 87 sample reviews'),
        Tag('3 courts', color: Z.blue),
      ],
    ),
    const SectionTitle('Training that fits your life'),
    const Text(
      'Beginner foundations, intermediate development and competition preparation. Choose monthly training or a session package.',
    ),
    Z.gap,
    InfoRow(
      'Beginner · Weekday evenings',
      'Mon / Wed / Fri · 6:00–7:00 PM · ₹2,500 / month',
      icon: Icons.school,
      onTap: () => notice(
        'Trial enquiry preview. No admission or payment has been submitted.',
      ),
    ),
    InfoRow(
      'Intermediate · Session package',
      '12 sessions · schedule and capacity confirmed by academy',
      icon: Icons.sports_tennis,
      onTap: () =>
          notice('Package enquiry preview. Academy approval is required.'),
    ),
    InfoRow(
      'Coach Ravi',
      'Footwork, singles and match preparation',
      icon: Icons.person_outline,
      onTap: () => go('coach-profile'),
    ),
    ActionButton(
      'Enquire about a trial',
      onTap: () => notice('Demo enquiry received locally. No message sent.'),
    ),
    previewNote(),
  ]);
  Widget coachProfile() => body([
    pageTitle('Meet Coach Ravi', 'Singles · Footwork · Match preparation'),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/coach.png',
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Z.gap,
    const Tag('★ 4.9 · 41 sample reviews'),
    const SectionTitle('A thoughtful approach to training'),
    const Text(
      'Build movement, consistency and confidence with focused drills and practical match feedback. This is a fictional profile for design review; qualifications must be verified before publication.',
    ),
    Z.gap,
    InfoRow(
      'Net Z Rajajinagar Academy',
      'View programmes, batches and academy reviews',
      icon: Icons.school_outlined,
      onTap: () => go('academy-detail'),
    ),
    ActionButton(
      'Ask about coaching',
      onTap: () =>
          notice('Consultation enquiry concept. No booking or message sent.'),
    ),
    previewNote(),
  ]);
  Widget product() => body([
    pageTitle(selectedProduct, 'Designed for your next great game.'),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        productAsset(selectedProduct),
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Z.gap,
    Text('₹$productPrice', style: Theme.of(context).textTheme.headlineMedium),
    Z.small,
    const Tag('Available · sample stock', color: Z.green),
    const SectionTitle('Made for the court'),
    const Text(
      'Lightweight construction with a comfortable feel. Product specifications, sizes and warranty information will come from the retail catalogue.',
    ),
    Z.gap,
    ActionButton(
      'Add to bag',
      onTap: () {
        update(() {
          bag[selectedProduct] = (bag[selectedProduct] ?? 0) + 1;
          bagPrices[selectedProduct] = productPrice;
        });
        go('cart');
      },
    ),
    previewNote('Prototype selection only; no inventory is reserved.'),
  ]);
  Widget membership() => body([
    pageTitle('More play. More you.', 'Membership, made for your game.'),
    Panel(
      color: Z.lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 35),
          Text(
            'Net Z Member',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Z.small,
          const Text('A world of badminton, together.'),
        ],
      ),
    ),
    const SectionTitle('Designed around regular play'),
    const InfoRow(
      'Member experiences',
      'Proposed benefits and eligibility need a published plan.',
      icon: Icons.workspace_premium,
    ),
    ActionButton('Explore courts', onTap: () => go('venues')),
    previewNote(
      'Membership concept. Benefits, prices and policies are not yet final.',
    ),
  ]);
  Widget nutrition() => body([
    pageTitle(
      'Feel better. Play better.',
      'Fitness & nutrition · future service concept',
    ),
    ArtBanner(
      title: 'Fuel Your',
      accent: 'Next Rally',
      subtitle: 'Professional guidance for\nyour badminton journey.',
      asset: 'assets/hero.png',
      label: 'Explore training',
      action: () => go('academy'),
    ),
    const SectionTitle('Support beyond the court'),
    const InfoRow(
      'Nutrition consultations',
      'Verified professionals, private appointments and follow-ups.',
      icon: Icons.restaurant_outlined,
      color: Color(0xffe94383),
    ),
    const InfoRow(
      'Strength & conditioning',
      'Training support and recovery education.',
      icon: Icons.fitness_center,
      color: Z.blue,
    ),
    previewNote(
      'P4 concept only. No medical advice, personalised diet or appointment is provided.',
    ),
  ]);
}
