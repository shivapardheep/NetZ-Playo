part of 'connected.dart';

Future<String?> saveAcademyFile(dynamic file) => FilePicker.platform.saveFile(
  dialogTitle: 'Save academy document',
  fileName: file['filename'],
  type: FileType.custom,
  allowedExtensions: ['pdf'],
  bytes: base64Decode(file['base64']),
);

class AcademyDocumentsPage extends StatelessWidget {
  const AcademyDocumentsPage({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => AppPage(
    title: 'My documents',
    child: PageBody(children: [AcademyDocumentList(api: api)]),
  );
}

class AcademyDocumentList extends StatefulWidget {
  const AcademyDocumentList({
    super.key,
    required this.api,
    this.preview = false,
  });
  final NetzApi api;
  final bool preview;
  @override
  State<AcademyDocumentList> createState() => _AcademyDocumentListState();
}

class _AcademyDocumentListState extends State<AcademyDocumentList>
    with SafeOperation<AcademyDocumentList> {
  Future<void> download(Json document) => perform(() async {
    final student = widget.api.user?['id'];
    if (student == null) return;
    final file = await widget.api.request(
      '/academy/documents/${document['id']}',
    );
    if (!mounted || widget.api.user?['id'] != student) return;
    final path = await saveAcademyFile(file);
    if (mounted && (kIsWeb || path != null)) {
      message(context, kIsWeb ? 'PDF download started.' : 'PDF saved.');
    }
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) {
      final documents = widget.api.user == null
          ? <Json>[]
          : academyList(widget.api, 'documents', personal: true);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.preview)
            Text(
              'My documents',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          if (!widget.preview && widget.api.user != null)
            Panel(
              color: const Color(0xffebf2ff),
              child: Row(
                children: [
                  UserAvatar(user: widget.api.user, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.api.user!['name'],
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text('Academy documents Â· ${documents.length}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Z.gap,
          if (documents.isEmpty)
            const EmptyCard(
              title: 'No documents issued yet',
              copy: 'Your ID, admission receipt and enrolment certificate appear after admission. Recorded payments and awards are added here automatically.',
            ),
          for (final document in widget.preview ? documents.take(3) : documents)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                child: InfoRow(
                  document['title'],
                  [
                    if (document['kind'] == 'identity') ...[
                      if (document['student_number'] != null)
                        document['student_number'],
                      if ((document['school_name'] as String?)?.isNotEmpty ==
                          true)
                        document['school_name'],
                    ],
                    if (document['batch'] != null) document['batch'],
                    'PDF Â· ${document['created'].toString().split('T').first}',
                  ].join(' Â· '),
                  icon: Icons.file_download_outlined,
                  onTap: () {
                    if (!busy) download(document);
                  },
                ),
              ),
            ),
          if (widget.preview && documents.length > 3)
            TextButton(
              onPressed: () =>
                  push(context, AcademyDocumentsPage(api: widget.api)),
              child: Text('View all ${documents.length} documents'),
            ),
          if (busy) const LinearProgressIndicator(),
          operationError(),
        ],
      );
    },
  );
}

class CoachDocumentsPage extends StatefulWidget {
  const CoachDocumentsPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<CoachDocumentsPage> createState() => _CoachDocumentsPageState();
}

class _CoachDocumentsPageState extends State<CoachDocumentsPage>
    with SafeOperation<CoachDocumentsPage> {
  late final actor = widget.api.user?['id'];
  late String stamp;
  List<Json> rows = [];
  String query = "";
  int generation = 0;
  bool loading = false;
  String? loadError;
  bool get allowed =>
      actor != null &&
      actor == widget.api.user?['id'] &&
      (widget.api.has('head_coach') || widget.api.has('chief_coach'));
  String get identity =>
      jsonEncode([widget.api.user?['id'], widget.api.grants]);
  @override
  void initState() {
    super.initState();
    stamp = identity;
    widget.api.addListener(changed);
    load();
  }

  void changed() {
    if (stamp != identity) {
      stamp = identity;
      load();
    }
  }

  @override
  void dispose() {
    generation++;
    widget.api.removeListener(changed);
    super.dispose();
  }

  Future<void> load() async {
    final current = ++generation;
    setState(() {
      rows = [];
      loading = allowed;
      loadError = null;
    });
    if (!allowed) return;
    try {
      final data = Json.from(
        await widget.api.request('/academy/teaching/documents'),
      );
      if (mounted && current == generation) {
        setState(() => rows = widget.api.list(data, 'documents'));
      }
    } catch (e) {
      if (mounted && current == generation) {
        setState(() => loadError = e.toString());
      }
    } finally {
      if (mounted && current == generation) setState(() => loading = false);
    }
  }

  Future<void> open(Json d) => perform(() async {
    final current = generation;
    final file = await widget.api.request(
      '/academy/teaching/documents/${d['id']}',
    );
    if (!mounted || current != generation || !allowed) return;
    final path = await saveAcademyFile(file);
    if (mounted && (path != null || kIsWeb)) {
      message(context, kIsWeb ? 'PDF download started.' : 'PDF saved.');
    }
  });
  @override
  Widget build(BuildContext context) {
    final filtered = rows.where(
      (d) => [
        d['student'],
        d['title'],
        d['batch'],
        d['venue'],
      ].join(' ').toLowerCase().contains(query.toLowerCase()),
    );
    return AppPage(
      title: 'Student documents',
      actions: [
        IconButton(
          tooltip: 'Refresh documents',
          onPressed: loading ? null : load,
          icon: const NetzIcon(Icons.refresh),
        ),
      ],
      child: PageBody(
        children: [
          if (!allowed)
            const EmptyCard(
              title: 'Access changed',
              copy: 'Return to your coach studio.',
            )
          else ...[
            TextField(
              decoration: const InputDecoration(
                labelText: 'Find a student, branch or document',
                prefixIcon: NetzIcon(Icons.search),
              ),
              onChanged: (value) => setState(() => query = value.trim()),
            ),
            Z.gap,
            if (loading || busy) const LinearProgressIndicator(),
            if (loadError != null) Text(loadError!),
            if (!loading && loadError == null && filtered.isEmpty)
              const EmptyCard(
                title: 'No matching documents',
                copy: 'Documents are listed for your assigned branches.',
              ),
            for (final d in filtered)
              Panel(
                child: InfoRow(
                  d['title'],
                  '${d['student']} Â· ${d['batch']} Â· ${d['venue']}',
                  icon: Icons.file_download_outlined,
                  onTap: () => open(d),
                ),
              ),
            operationError(),
          ],
        ],
      ),
    );
  }
}
