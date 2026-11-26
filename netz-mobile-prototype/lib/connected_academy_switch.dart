part of 'connected.dart';

class AcademySwitchAllowance extends StatelessWidget {
  const AcademySwitchAllowance({super.key, required this.value});
  final Json value;
  @override
  Widget build(BuildContext context) => Panel(
    color: const Color(0xffeee8ff),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${value['remaining']} of 3 switches left',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 5),
        Text(
          '${value['month']} · Resets on the 1st, India time.\nUnused switches do not carry over.',
          style: const TextStyle(fontSize: 12, color: Z.muted),
        ),
      ],
    ),
  );
}

class AcademyClassSwitchPage extends StatefulWidget {
  const AcademyClassSwitchPage({
    super.key,
    required this.api,
    required this.classId,
  });
  final NetzApi api;
  final String classId;
  @override
  State<AcademyClassSwitchPage> createState() => _AcademyClassSwitchPageState();
}

class _AcademyClassSwitchPageState extends State<AcademyClassSwitchPage>
    with SafeOperation<AcademyClassSwitchPage> {
  Json? data;
  String? selected, key, actor, month;
  String time = 'Any time';
  int generation = 0;
  bool confirming = false;
  @override
  void initState() {
    super.initState();
    actor = widget.api.user?['id'];
    month = academyAccount(widget.api)['switch_allowance']?['month'];
    widget.api.addListener(changed);
    load();
  }

  void changed() {
    if (actor != widget.api.user?['id']) {
      generation++;
      data = null;
      selected = null;
      key = null;
      actor = null;
    }
    final currentAllowance = academyAccount(widget.api)['switch_allowance'];
    if (actor != null && data != null && currentAllowance is Map) {
      data = {...data!, 'allowance': Json.from(currentAllowance)};
    }
    final current = currentAllowance?['month'];
    if (actor != null &&
        month != null &&
        current != null &&
        month != current &&
        !busy) {
      month = current;
      load();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    generation++;
    widget.api.removeListener(changed);
    super.dispose();
  }

  Future<void> load() async {
    if (actor == null) return;
    final ticket = ++generation;
    await perform(() async {
      final result = Json.from(
        await widget.api.request(
          '/academy/classes/${widget.classId}/switch-options',
        ),
      );
      if (mounted && generation == ticket && actor == widget.api.user?['id']) {
        setState(() {
          data = result;
          month = result['allowance']['month'];
        });
      }
    });
  }

  Json get allowance => Json.from(data?['allowance'] as Map? ?? {});
  Future<void> confirm(Json target) async {
    setState(() => confirming = true);
    try {
      final c = Json.from(data!['source']);
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Switch this class?'),
          content: SingleChildScrollView(
            child: Text(
              'From: ${c['batch']}\n${c['date']} · ${timeLabel(c['hour'])} IST\n\nTo: ${target['batch']}\n${target['date']} · ${timeLabel(target['hour'])} IST\n\nOnly this class moves. Your regular batch stays the same. This uses 1 of your 3 monthly switches.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep my class'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Switch this class'),
            ),
          ],
        ),
      );
      if (accepted != true ||
          !mounted ||
          actor == null ||
          actor != widget.api.user?['id']) {
        return;
      }
      key ??= widget.api.requestKey();
      await perform(() async {
        await widget.api.request(
          '/academy/classes/${widget.classId}/switch',
          method: 'POST',
          key: key,
          body: {'target_class_id': target['id']},
        );
        await widget.api.refresh();
        if (mounted) {
          message(context, 'Class switched. Your regular batch is unchanged.');
          Navigator.pop(context);
        }
      });
    } finally {
      if (mounted) setState(() => confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = data == null
        ? <Json>[]
        : widget.api
              .list(data!, 'options')
              .where(
                (c) =>
                    time == 'Any time' ||
                    time == 'Morning' && c['hour'] < 12 ||
                    time == 'Afternoon' && c['hour'] >= 12 && c['hour'] < 17 ||
                    time == 'Evening' && c['hour'] >= 17,
              )
              .toList();
    final chosen = options.where((c) => c['id'] == selected);
    return AppPage(
      title: 'Find a better class time',
      actions: [
        IconButton(
          tooltip: 'Refresh available classes',
          onPressed: busy || confirming ? null : load,
          icon: const NetzIcon(Icons.refresh),
        ),
      ],
      child: PageBody(
        children: [
          const AcademyHero(
            title: 'Same goals.\nA better time.',
            copy:
                'Move one class to an available slot. Keep your regular batch.',
            art: 'batches',
            label: 'FLEXIBLE TRAINING',
          ),
          Z.gap,
          if (actor == null || actor != widget.api.user?['id'])
            const EmptyCard(
              title: 'Your account changed.',
              copy: 'Return to your timetable and open the class again.',
            )
          else ...[
            if (busy && data == null)
              const Center(child: CircularProgressIndicator()),
            if (data != null) ...[
              AcademySwitchAllowance(value: allowance),
              const SectionTitle('The class you’re moving'),
              AcademyClassCard(
                api: widget.api,
                session: Json.from(data!['source']),
              ),
              const SectionTitle('Choose an available time'),
              const Text(
                'Available seats at your academy, matching your level and programme. Times are in India time.',
                style: TextStyle(fontSize: 12, color: Z.muted),
              ),
              Z.gap,
              DropdownButtonFormField<String>(
                initialValue: time,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Preferred time'),
                items: ['Any time', 'Morning', 'Afternoon', 'Evening']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: busy || confirming
                    ? null
                    : (s) => setState(() {
                        time = s!;
                        selected = null;
                        key = null;
                      }),
              ),
              Z.gap,
              if (allowance['remaining'] == 0)
                const EmptyCard(
                  title: 'You’ve used this month’s 3 switches.',
                  copy: 'A fresh allowance of 3 starts on the first of next month. Unused switches never add to the next month.',
                ),
              if (options.isEmpty)
                const EmptyCard(
                  title: 'No matching times right now.',
                  copy: 'Try another time filter or refresh after your academy adds more classes. Your current class is still reserved.',
                ),
              for (final c in options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(
                    selected: selected == c['id'],
                    button: true,
                    child: Panel(
                      color: selected == c['id']
                          ? const Color(0xffe2f7ee)
                          : Colors.white,
                      onTap: busy || confirming || allowance['remaining'] == 0
                          ? null
                          : () => setState(() {
                              if (selected != c['id']) key = null;
                              selected = c['id'];
                            }),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              EventDate(c['date']),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c['batch'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Z.small,
                                    Text(
                                      '${timeLabel(c['hour'])} IST · 60 min',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Z.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              NetzIcon(
                                selected == c['id']
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: Z.green,
                              ),
                            ],
                          ),
                          Z.gap,
                          Text(
                            '${c['coach']} · ${c['venue']}\nCourt ${c['court']} · ${c['topic']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Z.muted,
                            ),
                          ),
                          Z.small,
                          Tag(
                            '${c['available_seats']} seats available',
                            color: Z.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ActionButton(
                busy ? 'Switching…' : 'Review class switch',
                onTap:
                    busy ||
                        confirming ||
                        chosen.isEmpty ||
                        allowance['remaining'] == 0
                    ? null
                    : () => confirm(chosen.first),
              ),
            ],
            operationError(),
          ],
        ],
      ),
    );
  }
}
