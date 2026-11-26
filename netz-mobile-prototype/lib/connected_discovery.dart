part of 'connected.dart';

class VenuesView extends StatefulWidget {
  const VenuesView({super.key, required this.api});
  final NetzApi api;
  @override
  State<VenuesView> createState() => _VenuesViewState();
}

class _VenuesViewState extends State<VenuesView> {
  String query = '';
  @override
  Widget build(BuildContext viewContext) {
    final venues = widget.api.venues
        .where(
          (v) => '${v['name']} ${v['area']}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return PageBody(
      children: [
        const VenueArtHeader(),
        Z.gap,
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search venues or areas',
            prefixIcon: NetzIcon(Icons.search_rounded),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
        Z.gap,
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Tag(
              'Indoor courts',
              color: Color(0xff167d68),
              icon: Icons.grid_4x4_rounded,
            ),
            Tag('Badminton', icon: Icons.sports_tennis_rounded),
            Tag('Demo inventory', color: Z.blue),
          ],
        ),
        Z.gap,
        for (final v in venues) VenueCard(api: widget.api, venue: v),
        if (venues.isEmpty)
          const EmptyCard(
            title: 'No courts found',
            copy: 'Try a different area or venue name.',
          ),
        const PreviewLabel(),
      ],
    );
  }
}

class VenueCard extends StatelessWidget {
  const VenueCard({super.key, required this.api, required this.venue});
  final NetzApi api;
  final Json venue;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MobileSize.gap),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/court.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Indoor badminton',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Z.blue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      venue['name'],
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${venue['area']} · Bengaluru',
                      style: const TextStyle(fontSize: 12, color: Z.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${venue['courts']} courts',
                      style: const TextStyle(fontSize: 12, color: Z.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Z.line),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rupees(venue['price']),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const Text(
                      'per court / hour',
                      style: TextStyle(fontSize: 11, color: Z.muted),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ActionButton(
                  'View slots',
                  onTap: () =>
                      push(context, BookingPage(api: api, venue: venue)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.api, required this.venue});
  final NetzApi api;
  final Json venue;
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage>
    with SafeOperation<BookingPage> {
  String day = tomorrow();
  int court = 1;
  int? hour;
  bool loading = true;
  List<Json> blocked = [];
  late String key = widget.api.requestKey();
  int generation = 0;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final current = ++generation;
    setState(() => loading = true);
    try {
      final result = await widget.api.request(
        '/availability?venue=${widget.venue['id']}&date=$day',
      );
      if (mounted && current == generation) {
        setState(() => blocked = widget.api.list(Json.from(result), 'blocked'));
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted && current == generation) setState(() => loading = false);
    }
  }

  void changed() {
    key = widget.api.requestKey();
    hour = null;
  }

  Future<void> book() => perform(() async {
    if (!await signedIn(context, widget.api) || !mounted) return;
    final quote = Json.from(
      await widget.api.request(
        '/booking-quotes',
        method: 'POST',
        key: key,
        body: {
          'venue_id': widget.venue['id'],
          'court': court,
          'date': day,
          'hour': hour,
        },
      ),
    );
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingCheckoutPage(api: widget.api, quote: quote),
      ),
    );
    if (mounted) {
      key = widget.api.requestKey();
      await load();
    }
  });
  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: 'Book a court',
    child: PageBody(
      children: [
        const VenueArtHeader(booking: true),
        Z.gap,
        Text(
          widget.venue['name'],
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text(
          '${widget.venue['area']} · ${rupees(widget.venue['price'])} / hour',
          style: const TextStyle(color: Z.muted),
        ),
        const SectionTitle('Make time for your game'),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(70),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, i) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final date = DateTime.now().add(Duration(days: i + 1));
              final value = dateKey(date);
              return ChoiceChip(
                selected: day == value,
                showCheckmark: false,
                side: BorderSide(color: day == value ? Z.blue : Z.line),
                onSelected: busy
                    ? null
                    : (_) {
                        setState(() {
                          day = value;
                          changed();
                        });
                        load();
                      },
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '${['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1]}\n${date.day}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ),
              );
            },
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (var c = 1; c <= widget.venue['courts']; c++)
              ChoiceChip(
                label: Text('Court $c'),
                selected: court == c,
                onSelected: busy
                    ? null
                    : (_) => setState(() {
                        court = c;
                        changed();
                      }),
              ),
          ],
        ),
        const SectionTitle('Available times'),
        if (loading)
          const LinearProgressIndicator()
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var h = 6; h <= 21; h++)
                ChoiceChip(
                  label: Text(
                    '${timeLabel(h)}${blocked.any((b) => b['court'] == court && b['hour'] == h) ? ' · taken' : ''}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: hour == h,
                  onSelected:
                      busy ||
                          blocked.any(
                            (b) => b['court'] == court && b['hour'] == h,
                          )
                      ? null
                      : (_) => setState(() {
                          hour = h;
                          key = widget.api.requestKey();
                        }),
                ),
            ],
          ),
        Z.gap,
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your reservation',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Z.small,
              Text(
                '$day · Court $court${hour == null ? '' : ' · ${timeLabel(hour!)}'}',
              ),
              Z.small,
              Text(
                'Demo value: ${rupees(widget.venue['price'])}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const Text(
                'One hour. No payment is collected. This reservation is only valid within the local demonstration.',
                style: TextStyle(fontSize: 11, color: Z.muted),
              ),
            ],
          ),
        ),
        operationError(),
        Z.gap,
        ActionButton(
          busy ? 'Preparing quote…' : 'Review reservation',
          onTap: busy || loading || hour == null ? null : book,
        ),
        const PreviewLabel(),
      ],
    ),
  );
}

class AdmissionPage extends StatefulWidget {
  const AdmissionPage({super.key, required this.api, required this.venue});
  final NetzApi api;
  final Json venue;
  @override
  State<AdmissionPage> createState() => _AdmissionPageState();
}

class _AdmissionPageState extends State<AdmissionPage>
    with SafeOperation<AdmissionPage> {
  String plan = 'Monthly programme';
  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: 'Academy enquiry',
    child: PageBody(
      children: [
        Image.asset('assets/academy.png', height: 200, fit: BoxFit.cover),
        Z.gap,
        Text(
          widget.venue['name'],
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Z.small,
        const Text(
          'Tell the academy how you would like to train. The team will review your enquiry.',
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: plan,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Training preference'),
          items: [
            'Monthly programme',
            'Session package',
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: busy ? null : (v) => setState(() => plan = v!),
        ),
        Z.gap,
        const Text(
          'This enquiry does not purchase a plan or reserve a batch seat. Fees, schedules and eligibility need academy confirmation.',
          style: TextStyle(fontSize: 12, color: Z.muted),
        ),
        operationError(),
        Z.gap,
        ActionButton(
          busy ? 'Sending…' : 'Send enquiry',
          onTap: busy
              ? null
              : () => perform(() async {
                  if (!await signedIn(context, widget.api) || !mounted) return;
                  await widget.api.request(
                    '/admissions',
                    method: 'POST',
                    body: {'venue_id': widget.venue['id'], 'plan': plan},
                  );
                  await widget.api.refresh();
                  if (mounted) {
                    message(context, 'Your enquiry is with the academy team.');
                    Navigator.pop(context);
                  }
                }),
        ),
      ],
    ),
  );
}

class StorePage extends StatefulWidget {
  const StorePage({super.key, required this.api});
  final NetzApi api;
  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  String category = 'All', query = '';
  final Map<String, int> bag = {};
  final Set<String> saved = {};
  void add(Json p) {
    if ((bag[p['id']] ?? 0) >= p['stock'] || (bag[p['id']] ?? 0) >= 10) {
      message(context, 'You’ve reached the available quantity.');
      return;
    }
    setState(() => bag[p['id']] = (bag[p['id']] ?? 0) + 1);
    message(context, '${p['name']} added to your bag.');
  }

  @override
  Widget build(BuildContext viewContext) => ListenableBuilder(
    listenable: widget.api,
    builder: (viewContext, _) => AppPage(
      title: 'The pro shop',
      actions: [
        TextButton(
          onPressed: () => push(
            context,
            BagPage(
              api: widget.api,
              bag: bag,
              onChanged: () {
                if (mounted) setState(() {});
              },
            ),
          ),
          child: Text('Bag (${bag.values.fold(0, (a, b) => a + b)})'),
        ),
      ],
      child: PageBody(
        children: [
          const ClubHeading(
            eyebrow: 'Pro shop',
            title: 'Match gear\nand shuttles',
            icon: Icons.shopping_bag_outlined,
          ),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search gear',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          Z.gap,
          ClubHero(
            eyebrow: 'Court essentials',
            title: 'Rackets, shuttles,\nand court shoes',
            copy: 'Order for branch collection or local delivery simulation.',
            asset: 'assets/shop.png',
            actionLabel: 'Browse gear',
            action: () => message(context, 'Browse the catalogue below.'),
          ),
          Z.gap,
          StoreCategoryRail(
            selected: category,
            onSelect: (value) => setState(() => category = value),
          ),
          const SectionTitle('Featured gear'),
          LayoutBuilder(
            builder: (context, box) {
              final items = widget.api.products
                  .where(
                    (p) =>
                        (category == 'All' || p['category'] == category) &&
                        p['name'].toString().toLowerCase().contains(
                          query.toLowerCase(),
                        ),
                  )
                  .toList();
              if (items.isEmpty) {
                return const EmptyCard(
                  title: 'No gear matches',
                  copy: 'Try All or a different search. No products in this category yet.',
                );
              }
              final columns = MobileSize.productColumns(
                box.maxWidth,
                MediaQuery.textScalerOf(context).scale(14) / 14,
              );
              final width =
                  (box.maxWidth - (columns - 1) * MobileSize.productGap) /
                  columns;
              return Wrap(
                spacing: MobileSize.productGap,
                runSpacing: 12,
                children: [
                  for (final p in items)
                    SizedBox(
                      width: width,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Z.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: Image.asset(
                                    'assets/${p['asset']}',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: IconButton(
                                    tooltip: saved.contains(p['id'])
                                        ? 'Unsave product'
                                        : 'Save product',
                                    onPressed: () => setState(() {
                                      saved.contains(p['id'])
                                          ? saved.remove(p['id'])
                                          : saved.add(p['id']);
                                    }),
                                    icon: NetzIcon(
                                      saved.contains(p['id'])
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 18,
                                      color: saved.contains(p['id'])
                                          ? Z.blue
                                          : Z.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['category'],
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Z.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p['name'],
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    rupees(p['price']),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${p['stock']} in stock',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Z.muted,
                                    ),
                                  ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: IconButton(
                                      tooltip: 'Add ${p['name']} to bag',
                                      onPressed: p['stock'] == 0
                                          ? null
                                          : () => add(p),
                                      icon: const NetzIcon(
                                        Icons.add_circle_rounded,
                                        color: Z.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Z.gap,
          const EmptyCard(
            icon: Icons.local_shipping_outlined,
            title: 'Branch collection or delivery',
            copy: 'Choose branch collection or home delivery at demo checkout. No real shipment or payment will be created.',
          ),
          const PreviewLabel(),
        ],
      ),
    ),
  );
}

class BagPage extends StatefulWidget {
  const BagPage({
    super.key,
    required this.api,
    required this.bag,
    required this.onChanged,
  });
  final NetzApi api;
  final Map<String, int> bag;
  final VoidCallback onChanged;
  @override
  State<BagPage> createState() => _BagPageState();
}

class _BagPageState extends State<BagPage> with SafeOperation<BagPage> {
  String fulfilment = 'collection';
  late String venue = widget.api.venues.first['id'];
  final address = TextEditingController();
  late String key = widget.api.requestKey();
  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext viewContext) {
    final products = widget.api.products
        .where((p) => widget.bag.containsKey(p['id']))
        .toList();
    final total = products.fold<int>(
      0,
      (sum, p) => sum + (p['price'] as int) * widget.bag[p['id']]!,
    );
    return AppPage(
      title: 'Your bag',
      child: PageBody(
        children: [
          if (products.isEmpty)
            const EmptyCard(
              title: 'Your bag is empty',
              copy: 'Add gear or shuttles from the pro shop.',
            ),
          for (final p in products)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/${p['asset']}',
                        width: 65,
                        height: 65,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${widget.bag[p['id']]} × ${rupees(p['price'])}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Z.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove item',
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              widget.bag.remove(p['id']);
                              key = widget.api.requestKey();
                              widget.onChanged();
                            }),
                      icon: const NetzIcon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
          if (products.isNotEmpty) ...[
            const SectionTitle('Make it yours'),
            DropdownButtonFormField<String>(
              initialValue: fulfilment,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Fulfilment'),
              items: const [
                DropdownMenuItem(
                  value: 'collection',
                  child: Text('Branch collection'),
                ),
                DropdownMenuItem(
                  value: 'delivery',
                  child: Text('Home delivery'),
                ),
              ],
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      fulfilment = v!;
                      key = widget.api.requestKey();
                    }),
            ),
            Z.gap,
            DropdownButtonFormField<String>(
              initialValue: venue,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Fulfilment branch'),
              items: widget.api.venues
                  .map(
                    (v) => DropdownMenuItem<String>(
                      value: v['id'],
                      child: Text(
                        v['name'],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      venue = v!;
                      key = widget.api.requestKey();
                    }),
            ),
            if (fulfilment == 'delivery') ...[
              Z.gap,
              TextField(
                controller: address,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Full delivery address',
                ),
                onChanged: (_) => key = widget.api.requestKey(),
              ),
            ],
            Z.gap,
            Text(
              'Total demo value: ${rupees(total)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Z.small,
            const Text(
              'Prices and stock are checked again when you place the order. No money is collected and no shipment is created.',
              style: TextStyle(fontSize: 12, color: Z.muted),
            ),
            operationError(),
            Z.gap,
            ActionButton(
              busy ? 'Placing order…' : 'Place demo order',
              onTap: busy
                  ? null
                  : () => perform(() async {
                      if (!await signedIn(context, widget.api) || !mounted) {
                        return;
                      }
                      await widget.api.request(
                        '/orders',
                        method: 'POST',
                        key: key,
                        body: {
                          'fulfilment': fulfilment,
                          'venue_id': venue,
                          'address': address.text,
                          'items': widget.bag.entries
                              .map(
                                (e) => {
                                  'product_id': e.key,
                                  'quantity': e.value,
                                },
                              )
                              .toList(),
                        },
                      );
                      widget.bag.clear();
                      widget.onChanged();
                      await widget.api.refresh();
                      if (mounted) {
                        message(
                          context,
                          'Demo order saved. No payment collected.',
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => ActivityPage(
                              api: widget.api,
                              initial: 'Orders',
                            ),
                          ),
                        );
                      }
                    }),
            ),
          ],
          const PreviewLabel(),
        ],
      ),
    );
  }
}
