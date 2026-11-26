part of 'connected.dart';

class BookingCheckoutPage extends StatefulWidget {
  const BookingCheckoutPage({
    super.key,
    required this.api,
    this.quote,
    this.holdId,
  }) : assert((quote == null) != (holdId == null));
  final NetzApi api;
  final Json? quote;
  final String? holdId;
  @override
  State<BookingCheckoutPage> createState() => _BookingCheckoutPageState();
}

class _BookingCheckoutPageState extends State<BookingCheckoutPage>
    with SafeOperation<BookingCheckoutPage> {
  Json? quote, hold;
  late final String? actor = widget.api.user?['id'];
  late final String holdKey = widget.api.requestKey();
  late final String confirmationKey = widget.api.requestKey();
  bool accepted = false, syncing = false;
  int serverTime = 0, ticks = 0, revision = 0;
  final elapsed = Stopwatch();
  Timer? timer;
  bool get sameActor => actor != null && widget.api.user?['id'] == actor;
  int get remaining {
    final expires = (hold ?? quote)?['expires'] as int? ?? 0;
    return ((expires - serverTime - elapsed.elapsedMilliseconds) / 1000)
        .ceil()
        .clamp(0, 9999);
  }

  String get status => hold?['status'] ?? 'quote';
  String get countdown =>
      '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}';
  @override
  void initState() {
    super.initState();
    if (widget.quote != null) adopt(widget.quote!, isHold: false);
    if (widget.holdId != null) sync();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !sameActor) return;
      setState(() => ticks++);
      if (ticks % 5 == 0 &&
          (status == 'active' || hold == null && widget.holdId != null)) {
        sync();
      }
    });
  }

  void adopt(Json data, {bool isHold = true}) {
    if (isHold) {
      hold = data;
      quote = Json.from(data['quote']);
    } else {
      quote = data;
    }
    serverTime = data['server_time'] as int;
    elapsed
      ..reset()
      ..start();
  }

  Future<void> sync() async {
    final id = hold?['id'] ?? widget.holdId;
    if (id == null || syncing || busy || !sameActor) return;
    syncing = true;
    final current = revision;
    try {
      final data = Json.from(await widget.api.request('/booking-holds/$id'));
      if (mounted && sameActor && revision == current) {
        setState(() {
          adopt(data);
          error = null;
        });
      }
    } catch (e) {
      if (mounted && sameActor && revision == current) {
        setState(() => error = e.toString());
      }
    } finally {
      syncing = false;
    }
  }

  Future<void> secure() => perform(() async {
    revision++;
    final data = Json.from(
      await widget.api.request(
        '/booking-holds',
        method: 'POST',
        key: holdKey,
        body: {'quote_id': quote!['id']},
      ),
    );
    if (!mounted || !sameActor) return;
    setState(() => adopt(data));
    await widget.api.refresh();
  });
  Future<void> confirm() => perform(() async {
    revision++;
    await widget.api.request(
      '/bookings',
      method: 'POST',
      key: confirmationKey,
      body: {
        'hold_id': hold!['id'],
        'accepted': accepted,
        'policy_version': quote!['policy']['version'],
      },
    );
    if (!mounted || !sameActor) return;
    setState(() => hold!['status'] = 'confirmed');
    await widget.api.refresh();
  });
  Future<void> release() => perform(() async {
    revision++;
    final data = Json.from(
      await widget.api.request(
        '/booking-holds/${hold!['id']}/release',
        method: 'POST',
        body: {},
      ),
    );
    if (!mounted || !sameActor) return;
    setState(() => adopt(data));
    await widget.api.refresh();
  });
  @override
  void dispose() {
    timer?.cancel();
    elapsed.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.api,
    builder: (context, _) => AppPage(
      title: 'Your court, your time',
      child: PageBody(
        children: [
          if (!sameActor)
            const EmptyCard(
              title: 'This checkout belongs to your account.',
              copy: 'Sign in with the original account to continue. Your court is held only until its expiry.',
            )
          else if (quote == null) ...[
            const LinearProgressIndicator(),
            const Text('Restoring your checkout…'),
            operationError(),
            if (error != null)
              TextButton(
                onPressed: busy
                    ? null
                    : () => push(context, ActivityPage(api: widget.api)),
                child: const Text('Check my existing bookings and holds'),
              ),
            TextButton(
              onPressed: syncing ? null : sync,
              child: const Text('Retry'),
            ),
          ] else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Tag(
                  '1 · Review',
                  color: status == 'quote' ? Z.blue : Z.muted,
                ),
                Tag('2 · Hold', color: status == 'active' ? Z.blue : Z.muted),
                Tag(
                  '3 · Reserve',
                  color: status == 'confirmed' ? Z.blue : Z.muted,
                ),
              ],
            ),
            const SectionTitle('Reservation summary'),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote!['venue'],
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Z.small,
                  Text(
                    '${quote!['date']} · ${timeLabel(quote!['hour'])} · Court ${quote!['court']}',
                  ),
                  const Text(
                    'Badminton · 60 minutes',
                    style: TextStyle(color: Z.muted),
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Expanded(child: Text('Court value')),
                      Text(
                        rupees(quote!['amount']),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'INR · synthetic price · no payment collected',
                    style: TextStyle(fontSize: 11, color: Z.muted),
                  ),
                ],
              ),
            ),
            Z.gap,
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status == 'confirmed'
                        ? 'You’re all set.'
                        : status == 'active' && remaining > 0
                        ? 'Court held for $countdown'
                        : status == 'quote' && remaining > 0
                        ? 'Quote valid for $countdown'
                        : 'This checkout has ended.',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Z.small,
                  Text(
                    status == 'confirmed'
                        ? 'Your demo reservation is saved. View it in your bookings. No payment was collected.'
                        : status == 'active' && remaining > 0
                        ? 'Your selection is protected. If you leave, resume from Bookings before the countdown ends.'
                        : status == 'quote' && remaining > 0
                        ? 'The price is saved in this quote. Your court is protected only after you place a hold.'
                        : 'An expired or released hold does not reserve the court. Choose a time again; no money has been taken.',
                  ),
                ],
              ),
            ),
            Z.gap,
            Text(
              quote!['policy']['title'],
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Z.small,
            Text(
              quote!['policy']['text'],
              style: const TextStyle(
                fontSize: MobileSize.caption,
                color: Z.muted,
              ),
            ),
            if (status == 'active' && remaining > 0)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: accepted,
                onChanged: busy
                    ? null
                    : (value) => setState(() => accepted = value!),
                title: const Text(
                  'I accept these local demo reservation terms.',
                  style: TextStyle(fontSize: MobileSize.caption),
                ),
              ),
            operationError(),
            Z.gap,
            if (status == 'quote' && remaining > 0)
              ActionButton(
                busy ? 'Securing court…' : 'Hold this court',
                onTap: busy ? null : secure,
              )
            else if (status == 'active' && remaining > 0) ...[
              ActionButton(
                busy ? 'Saving…' : 'Confirm demo reservation',
                onTap: busy || !accepted ? null : confirm,
              ),
              TextButton(
                onPressed: busy ? null : release,
                child: const Text('Release this court'),
              ),
            ] else if (status == 'confirmed')
              ActionButton(
                'View my bookings',
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => ActivityPage(api: widget.api),
                  ),
                ),
              )
            else
              ActionButton(
                'Choose another time',
                onTap: () => Navigator.of(context).pop(),
              ),
            const PreviewLabel(),
          ],
        ],
      ),
    ),
  );
}
