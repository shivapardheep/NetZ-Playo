part of 'prototype.dart';

extension _JourneyScreens on _PrototypeState {
  Widget slotPage() => body([
    pageTitle(
      'Make time to play',
      '$selectedVenue · select your court and session',
    ),
    const Tag('September 2026 · sample schedule', icon: Icons.calendar_month),
    Z.gap,
    Row(
      children: ['24', '25', '26', '27', '28']
          .map(
            (d) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 5),
                child: ChoiceChip(
                  label: Text(d),
                  selected: day == d,
                  onSelected: (_) => update(() {
                    day = d;
                    slots.clear();
                  }),
                ),
              ),
            ),
          )
          .toList(),
    ),
    const SectionTitle('Choose your court'),
    Wrap(
      spacing: 8,
      children: ['Court 1', 'Court 2', 'Court 3']
          .map(
            (c) => ChoiceChip(
              label: Text(c),
              selected: court == c,
              onSelected: (_) => update(() {
                court = c;
                slots.clear();
              }),
            ),
          )
          .toList(),
    ),
    const SectionTitle('Choose your time'),
    const Text(
      'Each slot is one hour. You can select more than one.',
      style: TextStyle(color: Z.muted),
    ),
    Z.gap,
    Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          [
            '6:00 AM',
            '7:00 AM',
            '8:00 AM',
            '5:00 PM',
            '6:00 PM',
            '7:00 PM',
          ].map((s) {
            final unavailable = s == '8:00 AM';
            final selected = slots.contains(s);
            return SizedBox(
              width: (MediaQuery.sizeOf(context).width.clamp(0, 480) - 56) / 3,
              child: Semantics(
                button: true,
                selected: selected,
                child: InkWell(
                  onTap: unavailable
                      ? null
                      : () => update(() {
                          selected ? slots.remove(s) : slots.add(s);
                        }),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: motionOff
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected ? Z.gradient : null,
                      color: unavailable ? Z.line : Colors.white,
                      border: Border.all(color: selected ? Z.violet : Z.line),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          s,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? Colors.white
                                : unavailable
                                ? Z.muted
                                : Z.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          unavailable
                              ? 'Booked'
                              : selected
                              ? 'Selected ✓'
                              : '₹$rate',
                          style: TextStyle(
                            fontSize: 11,
                            color: selected ? Colors.white : Z.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    ),
    const SizedBox(height: 24),
    Panel(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$court · Sep $day',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Z.small,
                Text(
                  '${slots.length} hour${slots.length == 1 ? '' : 's'} selected',
                  style: const TextStyle(color: Z.muted),
                ),
              ],
            ),
          ),
          Text(
            '₹${slots.length * rate}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    ),
    Z.gap,
    ActionButton(
      'Continue booking',
      onTap: slots.isEmpty ? null : () => go('rentals'),
    ),
    previewNote(
      'No real slot hold. Production must recheck availability on the server.',
    ),
  ]);
  Widget rentals() => body([
    pageTitle(
      'Arrive ready to play',
      'Optional gear from $selectedVenue, for your selected time.',
    ),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/academy.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Z.gap,
    Panel(
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Badminton racket'),
        subtitle: const Text('₹80 / session · 2 available · sample stock'),
        value: rental,
        onChanged: (v) => update(() => rental = v ?? false),
      ),
    ),
    Z.gap,
    const InfoRow(
      'Only available equipment appears',
      'Stock is scoped to this venue and booking interval. Sold-out items are excluded from recommendations.',
      icon: Icons.inventory_2_outlined,
    ),
    ActionButton(
      rental ? 'Continue with racket · ₹$total' : 'Continue without gear',
      onTap: () => go('checkout'),
    ),
    previewNote('P3 rental concept shown in the full-vision prototype.'),
  ]);
  Widget checkout() => body([
    pageTitle('One last look', 'Your court. Your time. Your next great game.'),
    Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(selectedVenue, style: Theme.of(context).textTheme.titleLarge),
          Z.small,
          Text('$court · September $day, 2026'),
          Z.small,
          Text(slots.join(' · ')),
          const Divider(height: 30),
          billLine(
            'Court · ${slots.length} hour(s)',
            '₹${slots.length * rate}',
          ),
          if (rental) billLine('Racket rental', '₹80'),
          billLine('Demo total', '₹$total', bold: true),
        ],
      ),
    ),
    Z.gap,
    const InfoRow(
      'Cancellation policy · example',
      'Free cancellation up to 24 hours before the session in this demo. Final venue policies must be published and accepted before any real payment.',
      icon: Icons.policy_outlined,
    ),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: checkoutAccepted,
      onChanged: (v) => update(() => checkoutAccepted = v ?? false),
      title: const Text(
        'I reviewed this sample booking and venue policy.',
        style: TextStyle(fontSize: 13),
      ),
    ),
    Z.gap,
    ActionButton(
      'Confirm demo booking · ₹$total',
      onTap: checkoutAccepted && slots.isNotEmpty
          ? () {
              confirmDemoBooking();
              go('confirmed');
            }
          : null,
    ),
    previewNote(
      'Simulation only. No payment service, reservation or receipt is created.',
    ),
  ]);
  Widget billLine(String title, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: bold ? 21 : 14,
          ),
        ),
      ],
    ),
  );
  Widget confirmed() => body([
    const SizedBox(height: 20),
    const Center(
      child: FeatureIcon(Icons.check_circle_rounded, color: Z.green, size: 90),
    ),
    Z.gap,
    Center(
      child: Text(
        'You’re ready to rally.',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    ),
    Z.small,
    const Center(
      child: Text('Demo booking confirmed', style: TextStyle(color: Z.green)),
    ),
    const SizedBox(height: 26),
    Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Tag('SAMPLE · NZ-024', color: Z.green),
          Z.gap,
          Text(
            lastBooking?['venue'] as String? ?? selectedVenue,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Z.small,
          Text(
            '${lastBooking?['court'] ?? court} · September ${lastBooking?['day'] ?? day}',
          ),
          Z.small,
          Text(lastBooking?['slots'] as String? ?? slots.join(' · ')),
          if (lastBooking?['rental'] as bool? ?? rental) ...[
            Z.small,
            const Text('Racket rental included'),
          ],
          const Divider(height: 30),
          billLine(
            'Demo total',
            '₹${lastBooking?['total'] ?? total}',
            bold: true,
          ),
        ],
      ),
    ),
    Z.gap,
    ActionButton('Host a game here', onTap: () => go('host')),
    Z.gap,
    ActionButton('View calendar', secondary: true, onTap: () => go('calendar')),
    previewNote('This ticket is not valid for venue entry.'),
  ]);
  Widget calendar() => body([
    pageTitle(
      'Your game plan',
      'Bookings, training and games. Beautifully in sync.',
    ),
    const Tag('September 2026 · sample agenda', icon: Icons.calendar_month),
    Z.gap,
    Row(
      children: ['24', '25', '26', '27', '28']
          .map(
            (d) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 5),
                child: ChoiceChip(
                  label: Text(d),
                  selected: day == d,
                  onSelected: (_) => update(() => day = d),
                ),
              ),
            ),
          )
          .toList(),
    ),
    const SectionTitle('Upcoming'),
    if (booked)
      InfoRow(
        '${lastBooking?['venue'] ?? selectedVenue} · ${lastBooking?['court'] ?? court}',
        'Sep ${lastBooking?['day'] ?? day} · ${lastBooking?['slots'] ?? slots.join(', ')} · Demo confirmed',
        icon: Icons.sports_tennis,
        onTap: () => go('confirmed'),
      ),
    if (academicAccess)
      InfoRow(
        'Footwork & match play',
        'Sep $day · 6:00–7:00 PM · Coach Ravi',
        icon: Icons.school,
        color: Z.violet,
        onTap: () => go('academy-private'),
      ),
    InfoRow(
      'Friendly doubles',
      'Sep $day · 7:00–8:00 PM · 1 place open',
      icon: Icons.groups,
      color: Z.blue,
      onTap: () => go('game'),
    ),
    InfoRow(
      'Academy festival gathering',
      'Sep 28 · 5:00 PM · Public sample event',
      icon: Icons.event,
      color: const Color(0xffdd8a00),
      onTap: () => notice(
        'Public academy event concept. No attendance has been registered.',
      ),
    ),
    if (teachingAccess)
      InfoRow(
        'Assigned coaching batch',
        'Sep $day · 6:00 PM · Beginner batch',
        icon: Icons.school,
        onTap: () => go('coach-work'),
      ),
    previewNote(
      'Birthday reminders stay staff-only and require consent. Public views never reveal dates of birth.',
    ),
  ]);

  Widget academyPrivate() => body([
    pageTitle(
      profile.startsWith('Parent')
          ? '${profile.split(' · ').last}’s academy'
          : 'Your academy',
      'Net Z Rajajinagar · authorised sample workspace',
    ),
    ArtBanner(
      title: 'Small Steps.',
      accent: 'Stronger Game.',
      subtitle: 'Intermediate programme\nYour next chapter is taking shape.',
      asset: 'assets/academy.png',
      label: 'View schedule',
      action: () => go('calendar'),
      height: 260,
      eyebrow: 'MY ACADEMY',
    ),
    const SectionTitle('Your training, at a glance'),
    Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Intermediate · Level progress',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Z.gap,
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: .7,
              minHeight: 8,
              color: Z.violet,
              backgroundColor: Z.lavender,
            ),
          ),
          Z.small,
          const Text(
            '70% of sample milestones completed',
            style: TextStyle(color: Z.muted),
          ),
          Z.small,
          const Text(
            'Coach recommends advancement; academy admin approves.',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ),
    ),
    Z.gap,
    InfoRow(
      'Next class · Footwork & rallies',
      'Tomorrow, 6:00 PM · Court 1',
      icon: Icons.calendar_month,
      onTap: () => go('calendar'),
    ),
    InfoRow(
      'Latest coach feedback',
      'A stronger recovery step after every shot.',
      icon: Icons.chat_bubble_outline,
      color: Z.violet,
      onTap: () => go('feedback'),
    ),
    InfoRow(
      'Attendance · 17 of 20 classes',
      '85% attended · sample training period',
      icon: Icons.fact_check_outlined,
      color: Z.green,
      onTap: () => go('calendar'),
    ),
    InfoRow(
      'Fees & session balance',
      'Monthly plan · ₹2,500 due · sample invoice',
      icon: Icons.receipt_long_outlined,
      color: const Color(0xffba7600),
      onTap: () => go('fees'),
    ),
    InfoRow(
      'ID & certificates',
      'Private credentials and limited verification',
      icon: Icons.badge_outlined,
      onTap: () => go('credentials'),
    ),
    ActionButton(
      leaveRequested ? 'Break request sent · demo' : 'Request a training break',
      secondary: true,
      onTap: leaveRequested
          ? null
          : () {
              update(() => leaveRequested = true);
              notice(
                'Demo request created. Staff review is required; no balance was changed.',
              );
            },
    ),
    previewNote(
      'Approved breaks freeze eligible unused training and release the seat. Return depends on capacity.',
    ),
  ]);
  Widget feedback() => body([
    pageTitle(
      'A little better, every day',
      'Private feedback · Coach Ravi · sample lesson',
    ),
    ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.asset(
        'assets/coach.png',
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    const SectionTitle('Your focus for this week'),
    const InfoRow(
      'Recover to the centre',
      'After each overhead shot, take one recovery step before the opponent makes contact.',
      icon: Icons.sports_tennis,
    ),
    const InfoRow(
      'Try this drill',
      'Three sets of six shadow movements. Prioritise balance and controlled landings.',
      icon: Icons.track_changes,
      color: Z.violet,
    ),
    const Tag('Shared only with student / guardian', icon: Icons.lock_outline),
    Z.gap,
    ActionButton('Back to my academy', onTap: () => go('academy-private')),
  ]);
  Widget fees() => body([
    pageTitle('Fees & training', 'Clear balances. No surprises.'),
    Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Tag('Sample invoice · September'),
          Z.gap,
          Text('₹2,500', style: Theme.of(context).textTheme.headlineLarge),
          Z.small,
          const Text('Monthly intermediate programme'),
          const Divider(height: 30),
          billLine('Status', 'Payment due'),
          billLine('Session package balance', '6 / 12 remaining'),
        ],
      ),
    ),
    Z.gap,
    const InfoRow(
      'Two flexible ways to train',
      'Monthly plans and session packages are supported. Balances shown here are separate sample enrolments.',
      icon: Icons.receipt_long,
    ),
    ActionButton(
      'Preview payment',
      onTap: () =>
          notice('Payment screen concept. No money will be collected.'),
    ),
  ]);
  Widget credentials() => body([
    pageTitle(
      'Your academy credentials',
      'Private identification. Minimal public verification.',
    ),
    Panel(
      color: Z.lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 30),
          Text(
            profile.split(' · ').last,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Z.small,
          const Text('Intermediate · Net Z Rajajinagar'),
          const SizedBox(height: 26),
          const NetzIcon(Icons.qr_code_2_rounded, size: 86, color: Z.violet),
          const Text(
            'DEMO ID · not a valid QR credential',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ),
    ),
    Z.gap,
    const InfoRow(
      'Verification preview',
      'A production scan will show issuer, validity and minimal identity—not phone, email, DOB or fees.',
      icon: Icons.verified_outlined,
    ),
  ]);
  Widget coachWork() => body([
    pageTitle(
      profile.startsWith('Teacher') ? 'Your teaching day' : 'Your coaching day',
      'Assigned work · Net Z Rajajinagar',
    ),
    Panel(
      color: Z.lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Tag('TODAY · SAMPLE SCHEDULE'),
          Z.gap,
          Text(
            'Good sessions start\nwith a clear plan.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Z.gap,
          const Text('1 assigned batch · 3 sample students'),
        ],
      ),
    ),
    const SectionTitle('Your next batch'),
    InfoRow(
      'Beginner foundations',
      '6:00–7:00 PM · Court 1 · 3 students',
      icon: Icons.groups,
      onTap: () => go('attendance'),
    ),
    InfoRow(
      'Share focused feedback',
      'Assigned students only',
      icon: Icons.edit_note,
      onTap: () => go('write-feedback'),
    ),
    InfoRow(
      'View calendar',
      'Your batches and scoped events',
      icon: Icons.calendar_month,
      onTap: () => go('calendar'),
    ),
    const InfoRow(
      'Follow-up · sample alert',
      'Aarav has 3 consecutive eligible absences. Staff follow-up required; no automatic suspension.',
      icon: Icons.info_outline,
      color: Color(0xffba7600),
    ),
    previewNote(
      'No academy, venue, retail or platform administration is available in this app.',
    ),
  ]);
  Widget attendance() => body([
    pageTitle('Beginner foundations', 'September 24 · 6:00 PM · Court 1'),
    const Tag('Attendance · local draft'),
    Z.gap,
    for (final name in ['Aarav', 'Meera', 'Dev'])
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(present.contains(name) ? 'Present' : 'Unmarked'),
            value: present.contains(name),
            onChanged: (v) => update(() {
              v == true ? present.add(name) : present.remove(name);
            }),
          ),
        ),
      ),
    Z.gap,
    ActionButton(
      'Save sample attendance',
      onTap: () => notice(
        'Local draft saved for design review. Unmarked students remain unmarked.',
      ),
    ),
    previewNote(
      'Production needs explicit absent / late / leave states, finalisation and correction history.',
    ),
  ]);
  Widget writeFeedback() => body([
    pageTitle(
      'A note that makes a difference',
      'Private coaching feedback · Aarav · sample assignment',
    ),
    const Tag('Only assigned student / guardian'),
    Z.gap,
    TextField(
      controller: feedbackInput,
      maxLines: 6,
      decoration: const InputDecoration(
        hintText: 'What went well? What should the player practise next?',
      ),
    ),
    Z.gap,
    ActionButton(
      'Share sample feedback',
      onTap: () {
        if (feedbackInput.text.trim().isEmpty) {
          notice('Add some feedback first.');
          return;
        }
        update(() => savedFeedback = feedbackInput.text.trim());
        notice('Sample feedback saved locally. Nothing was sent.');
      },
    ),
    if (savedFeedback != null) ...[
      const SectionTitle('Shared-copy preview'),
      Panel(child: Text(savedFeedback!)),
    ],
    previewNote(
      'Text feedback demonstrated. Image annotation and advanced video analysis need separate implementation.',
    ),
  ]);

  Widget cartPage() => body([
    pageTitle(
      'Your kit bag',
      cart == 0
          ? 'Your bag is waiting for something good.'
          : 'A little upgrade for your next game.',
    ),
    if (cart == 0) ...[
      const FeatureIcon(Icons.shopping_bag_outlined, size: 80),
      Z.gap,
      ActionButton('Explore the store', onTap: () => go('store')),
    ] else ...[
      Panel(
        child: Column(
          children: [
            for (final item in bag.entries.toList()) ...[
              billLine(item.key, '₹${bagPrices[item.key]}'),
              Row(
                children: [
                  const Expanded(child: Text('Quantity')),
                  IconButton(
                    tooltip: 'Remove one',
                    onPressed: () => update(() {
                      if (item.value <= 1) {
                        bag.remove(item.key);
                      } else {
                        bag[item.key] = item.value - 1;
                      }
                    }),
                    icon: const NetzIcon(Icons.remove_circle_outline),
                  ),
                  Text('${item.value}'),
                  IconButton(
                    tooltip: 'Add one',
                    onPressed: () =>
                        update(() => bag[item.key] = item.value + 1),
                    icon: const NetzIcon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
            billLine('Demo subtotal', '₹$cartTotal', bold: true),
          ],
        ),
      ),
      const SectionTitle('Get it your way'),
      for (final v in ['Branch collection', 'Home delivery'])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ChoiceChip(
            label: Text(v),
            selected: delivery == v,
            onSelected: (_) => update(() => delivery = v),
          ),
        ),
      Z.gap,
      InfoRow(
        delivery == 'Branch collection'
            ? 'Collect at Rajajinagar'
            : 'Deliver to sample address',
        delivery == 'Branch collection'
            ? 'Ready-for-collection notice required'
            : 'Bengaluru · demo address · no personal data entered',
        icon: Icons.local_shipping_outlined,
      ),
      ActionButton('Place sample order', onTap: () => go('order')),
      previewNote(
        'No transaction. Shipping, tax, returns and stock checks must be calculated by production services.',
      ),
    ],
  ]);
  Widget order() => body([
    pageTitle('A better game is on its way', 'Sample order · no payment taken'),
    const FeatureIcon(Icons.shopping_bag_rounded, color: Z.green, size: 90),
    Z.gap,
    InfoRow(
      delivery,
      delivery == 'Branch collection'
          ? 'Wait for a ready-for-collection notification.'
          : 'Order status, tracking and delivery updates will appear here.',
      icon: Icons.check_circle_outline,
      color: Z.green,
    ),
    ActionButton(
      'Continue exploring',
      onTap: () {
        update(() {
          bag.clear();
          bagPrices.clear();
        });
        go('home', root: true);
      },
    ),
  ]);
  Widget host() => body([
    pageTitle(
      'Your court. Your community.',
      'Create a game and bring players together.',
    ),
    TextField(
      controller: gameTitle,
      decoration: const InputDecoration(labelText: 'Game name'),
    ),
    Z.gap,
    InfoRow(
      booked
          ? 'Link your confirmed sample booking'
          : 'Venue reservation needed',
      booked
          ? '${lastBooking?['venue'] ?? selectedVenue} · ${lastBooking?['court'] ?? court} · ${lastBooking?['slots'] ?? slots.join(', ')}'
          : 'Hosting a game does not reserve a court.',
      icon: Icons.sports_tennis,
      onTap: () => go('venues'),
    ),
    const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Tag('Doubles'),
        Tag('Intermediate'),
        Tag('4 players'),
        Tag('Host approval'),
      ],
    ),
    Z.gap,
    const InfoRow(
      'Private group chat',
      'Only accepted participants can join. Your contact details are not shown.',
      icon: Icons.lock_outline,
    ),
    ActionButton(
      'Create sample game',
      onTap: () {
        if (gameTitle.text.trim().isEmpty) {
          notice('Give your game a name.');
          return;
        }
        update(() {
          final id = 'hosted-${hostedGames.length + 1}';
          hostedGames.add(
            HostedGame(
              id: id,
              title: gameTitle.text.trim(),
              venue: lastBooking?['venue'] as String? ?? selectedVenue,
              area: 'HSR Layout',
              host: 'You',
              time: booked
                  ? 'Sep ${lastBooking?['day']} · ${lastBooking?['slots']}'
                  : 'Tomorrow · 7:00–8:00 PM',
              skill: 'Intermediate',
              players: 0,
              capacity: 4,
              courtConfirmed: booked,
              distance: 1.2,
              owned: true,
            ),
          );
          selectedGameId = id;
          joined = true;
        });
        go('game');
      },
    ),
    previewNote(
      'Game setup uses fixed sample options in this prototype. No invitation is sent.',
    ),
  ]);
  Widget chat() => body([
    pageTitle(
      'Your game circle',
      'Accepted participants only · local chat preview',
    ),
    const Tag('No phone or email shared', icon: Icons.shield_outlined),
    Z.gap,
    for (var i = 0; i < messages.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight,
          child: Panel(
            color: i == 0 ? Colors.white : Z.lavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  i == 0 ? 'Alex · Host' : 'You',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                Z.small,
                Text(messages[i]),
              ],
            ),
          ),
        ),
      ),
    Z.gap,
    TextField(
      controller: messageInput,
      decoration: InputDecoration(
        hintText: 'Write a message…',
        suffixIcon: IconButton(
          tooltip: 'Send local message',
          onPressed: () {
            if (messageInput.text.trim().isNotEmpty) {
              update(() {
                messages.add(messageInput.text.trim());
                messageInput.clear();
              });
            }
          },
          icon: const NetzIcon(Icons.send_rounded, color: Z.violet),
        ),
      ),
    ),
    Z.small,
    TextButton(
      onPressed: () => notice(
        'Report/block flow placeholder. No moderation report was sent.',
      ),
      child: const Text('Report a concern'),
    ),
    previewNote(
      'Messages stay in this running preview and are not transmitted.',
    ),
  ]);

  Widget tournaments() => body([
    pageTitle(
      'Play for your next chapter',
      'Tournaments · live scores · rankings',
      backButton: false,
    ),
    ArtBanner(
      title: 'Your Game.',
      accent: 'A Bigger Stage.',
      subtitle: 'Compete, follow the action\nand celebrate every milestone.',
      asset: 'assets/hero.png',
      label: 'Explore event',
      action: () => go('tournament'),
      eyebrow: 'Net Z OPEN · CONCEPT',
    ),
    const SectionTitle('Find your competition'),
    Wrap(
      spacing: 8,
      children: ['All', 'U17', 'U19', 'Open']
          .map(
            (v) => ChoiceChip(
              label: Text(v),
              selected: category == v,
              onSelected: (_) => update(() => category = v),
            ),
          )
          .toList(),
    ),
    Z.gap,
    InfoRow(
      'Net Z Open · ${['U17', 'U19'].contains(category) ? category : 'Open'}',
      'Sep 28 · Bengaluru · Singles & doubles',
      icon: Icons.emoji_events_outlined,
      onTap: () => go('tournament'),
    ),
    InfoRow(
      'Net Z rankings',
      'Current calendar year · approved results',
      icon: Icons.leaderboard_outlined,
      onTap: () => go('rankings'),
    ),
    previewNote(
      'P2 concept. Age categories and cut-off dates are configured per event; sample labels are not official eligibility rules.',
    ),
  ]);
  Widget tournament() => body([
    pageTitle('Net Z Open', 'September 28 · Rajajinagar · sample tournament'),
    const Wrap(
      spacing: 8,
      children: [
        Tag('Open singles'),
        Tag('U19 doubles'),
        Tag('Registration concept'),
      ],
    ),
    const SectionTitle('Follow the rally'),
    Panel(
      color: Z.lavender,
      child: Column(
        children: [
          const Tag('LIVE SCORE · SIMULATION', color: Z.green),
          Z.gap,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              scoreDisplay('Alex', scoreA),
              const Text('vs', style: TextStyle(color: Z.muted)),
              scoreDisplay('Dev', scoreB),
            ],
          ),
          Z.gap,
          const Text('Court 2 · Game 1 · Sample match'),
        ],
      ),
    ),
    Z.gap,
    InfoRow(
      'Draw & schedule',
      'Round of 16 · 8 matches · sample draw',
      icon: Icons.account_tree_outlined,
      onTap: () => notice(
        'Draw preview: Alex vs Dev · Court 2 · 6:00 PM. Full bracket editor belongs on the admin web portal.',
      ),
    ),
    InfoRow(
      'Rankings & statistics',
      'Approved finishing positions count toward ranking',
      icon: Icons.leaderboard,
      onTap: () => go('rankings'),
    ),
    ActionButton(
      'View eligibility & entry',
      onTap: () => notice(
        'Registration concept. Eligibility verification, consent and entry payment are not implemented.',
      ),
    ),
    previewNote('Only assigned umpire contexts can update match scores.'),
  ]);
  Widget scoreDisplay(String name, int score) => Column(
    children: [
      Text(name, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      AnimatedSwitcher(
        duration: motionOff ? Duration.zero : const Duration(milliseconds: 180),
        child: Text(
          '$score',
          key: ValueKey('$name$score'),
          style: const TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w800,
            color: Z.violet,
          ),
        ),
      ),
    ],
  );
  Widget rankings() => body([
    pageTitle(
      'Every finish matters',
      'Net Z · current calendar year · sample ranking',
    ),
    const Tag('Individual rankings · equal event weighting'),
    Z.gap,
    for (final entry in [
      ('01', 'Alex', '420'),
      ('02', 'Dev', '380'),
      ('03', 'Meera', '340'),
    ])
      InfoRow(
        '${entry.$1}   ${entry.$2}',
        '${entry.$3} illustrative points · sample approved results',
        icon: Icons.emoji_events_outlined,
        onTap: () => go('player'),
      ),
    const SectionTitle('How ranking will work'),
    const Text(
      'All eligible approved tournament results in the current calendar year count. Doubles points belong to each player and pair history is preserved. Academy training levels stay separate.',
    ),
    previewNote(
      'Points shown are illustrative. The real points table, ties and exceptional results remain undecided.',
    ),
  ]);
  Widget player() => body([
    pageTitle('Alex · Player profile', 'Public sporting record · sample data'),
    const FeatureIcon(Icons.person_rounded, size: 84),
    const SectionTitle('A season of progress'),
    Row(
      children: [
        Expanded(child: stat('12', 'Matches')),
        const SizedBox(width: 8),
        Expanded(child: stat('8', 'Wins')),
        const SizedBox(width: 8),
        Expanded(child: stat('67%', 'Win rate')),
      ],
    ),
    const SectionTitle('Recent records'),
    const InfoRow(
      'Net Z Open · Quarter-final',
      'Approved-result visual example · Singles',
      icon: Icons.emoji_events_outlined,
    ),
    const InfoRow(
      'Doubles · with Dev',
      'Pair history preserved across partner changes',
      icon: Icons.groups_outlined,
    ),
    const Tag('Phone, email & DOB are private', icon: Icons.shield_outlined),
    previewNote(
      'Fictional verified-state examples, not real sporting records.',
    ),
  ]);
  Widget stat(String value, String label) => Panel(
    padding: 13,
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: Z.violet,
          ),
        ),
        Z.small,
        Text(label, style: const TextStyle(fontSize: 10, color: Z.muted)),
      ],
    ),
  );
  Widget assignments() => body([
    pageTitle(
      'Your umpire assignments',
      'Net Z Open · restricted sample access',
    ),
    InfoRow(
      'Alex vs Dev',
      'Court 2 · Open singles · Game 1',
      icon: Icons.sports,
      onTap: () => go('score'),
    ),
    previewNote(
      'Only the assigned match is available. Event administration stays on the web.',
    ),
  ]);
  Widget scoring() => body([
    pageTitle('Court 2 · Scoring', 'Alex vs Dev · sample umpire pad'),
    const Tag(
      'LOCAL SIMULATION · not synced',
      icon: Icons.wifi_off,
      color: Color(0xff9d6500),
    ),
    Z.gap,
    Panel(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [scoreDisplay('Alex', scoreA), scoreDisplay('Dev', scoreB)],
      ),
    ),
    Z.gap,
    Row(
      children: [
        Expanded(
          child: ActionButton(
            'Alex +1',
            onTap: () => update(() {
              scoreHistory.add('A');
              scoreA++;
            }),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ActionButton(
            'Dev +1',
            onTap: () => update(() {
              scoreHistory.add('B');
              scoreB++;
            }),
          ),
        ),
      ],
    ),
    Z.gap,
    ActionButton(
      'Undo last point',
      secondary: true,
      onTap: scoreHistory.isEmpty
          ? null
          : () => update(() {
              scoreHistory.removeLast() == 'A' ? scoreA-- : scoreB--;
            }),
    ),
    Z.gap,
    ActionButton(
      'Preview result submission',
      onTap: () => notice(
        'Demo draft only. Result validation, rule engine and referee approval are not implemented.',
      ),
    ),
    previewNote(
      'Scoring demonstrates tap/undo interactions only. Service rotation, game endings, offline recovery and conflict handling need production development.',
    ),
  ]);
}
