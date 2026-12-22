import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../api/project_api.dart';
import '../models/models.dart';
import 'pdf_reader_screen.dart';
import 'project_canvas.dart';
import '../widgets/ai_document_panel.dart';
import '../widgets/citation_editor.dart';
import '../widgets/share_manager.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({
    super.key,
    required this.project,
    this.initialTabIndex = 0,
    this.initialCardId,
  });

  final Project project;
  final int initialTabIndex;
  final String? initialCardId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  // An explicit TabController rather than DefaultTabController: this
  // State's own `context` is the PARENT of the DefaultTabController its
  // build() method would create (an InheritedWidget lookup only searches
  // ancestors, never a widget's own descendants), so
  // `DefaultTabController.of(context)` from inside this State can never
  // find it - confirmed live on a real device (the Workspace mode-switch
  // button threw "DefaultTabController.of() was called with a context
  // that does not contain a DefaultTabController widget" every time).
  late final TabController _tabController;

  List<ReaderDocument> _documents = [];
  List<ResearchNote> _notes = [];
  List<Excerpt> _excerpts = [];
  PageMeta? _documentsMeta;
  PageMeta? _notesMeta;
  PageMeta? _excerptsMeta;
  bool _loadingMoreDocuments = false;
  bool _loadingMoreNotes = false;
  bool _loadingMoreExcerpts = false;
  bool _loading = true;
  bool _uploading = false;
  String? _exportMessage;
  Timer? _pollTimer;

  // Phase 7: project-wide search.
  final _searchController = TextEditingController();
  SearchResults? _searchResults;
  bool _searching = false;
  String? _searchError;
  String? _searchOpenError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 4),
    );
    _reload();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final results = await ProjectApi.search(widget.project.id, q);
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _searching = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _searchError = apiErrorMessage(err);
        _searching = false;
      });
    }
  }

  Future<void> _openDocumentAtPage(String? documentId, int? pageNumber) async {
    ReaderDocument? doc;
    for (final d in _documents) {
      if (d.id == documentId) {
        doc = d;
        break;
      }
    }
    if (doc == null) {
      setState(
        () => _searchOpenError =
            'Open this document from the Documents tab first.',
      );
      return;
    }
    final resolvedDoc = doc;
    setState(() => _searchOpenError = null);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfReaderScreen(
          document: resolvedDoc,
          initialPage: pageNumber,
          onSwitchToWorkspace: () => _tabController.animateTo(3),
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final documents = await ProjectApi.listDocuments(widget.project.id);
    final notes = await ProjectApi.listNotes(widget.project.id);
    final excerpts = await ProjectApi.listExcerpts(widget.project.id);
    if (!mounted) return;
    setState(() {
      _documents = documents.data;
      _documentsMeta = documents.meta;
      _notes = notes.data;
      _notesMeta = notes.meta;
      _excerpts = excerpts.data;
      _excerptsMeta = excerpts.meta;
      _loading = false;
    });
    _scheduleDocumentPoll();
  }

  // Documents move processing -> ready/failed in the background (see
  // ProcessDocumentJob on the backend); poll gently while any loaded
  // document is still processing, same as the web app's refetchInterval.
  void _scheduleDocumentPoll() {
    _pollTimer?.cancel();
    if (_documents.any((d) => d.status == 'processing')) {
      _pollTimer = Timer(const Duration(milliseconds: 2500), () {
        if (mounted) _reload();
      });
    }
  }

  // BUG-006 (mobile): these endpoints are paginated (20/page) on the
  // backend, same as projects - without "Load more", anything past the
  // first page was silently invisible.
  Future<void> _loadMoreDocuments() async {
    final meta = _documentsMeta;
    if (meta == null || !meta.hasMore || _loadingMoreDocuments) return;
    setState(() => _loadingMoreDocuments = true);
    final result = await ProjectApi.listDocuments(
      widget.project.id,
      page: meta.currentPage + 1,
    );
    if (!mounted) return;
    setState(() {
      _documents = [..._documents, ...result.data];
      _documentsMeta = result.meta;
      _loadingMoreDocuments = false;
    });
  }

  Future<void> _loadMoreExcerpts() async {
    final meta = _excerptsMeta;
    if (meta == null || !meta.hasMore || _loadingMoreExcerpts) return;
    setState(() => _loadingMoreExcerpts = true);
    final result = await ProjectApi.listExcerpts(
      widget.project.id,
      page: meta.currentPage + 1,
    );
    if (!mounted) return;
    setState(() {
      _excerpts = [..._excerpts, ...result.data];
      _excerptsMeta = result.meta;
      _loadingMoreExcerpts = false;
    });
  }

  Future<void> _loadMoreNotes() async {
    final meta = _notesMeta;
    if (meta == null || !meta.hasMore || _loadingMoreNotes) return;
    setState(() => _loadingMoreNotes = true);
    final result = await ProjectApi.listNotes(
      widget.project.id,
      page: meta.currentPage + 1,
    );
    if (!mounted) return;
    setState(() {
      _notes = [..._notes, ...result.data];
      _notesMeta = result.meta;
      _loadingMoreNotes = false;
    });
  }

  Future<void> _uploadPdf() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = result?.files.single.path;
    if (path == null) return;

    setState(() => _uploading = true);
    try {
      await ProjectApi.uploadDocument(widget.project.id, File(path));
      await _reload();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(apiErrorMessage(err))));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _openDocument(ReaderDocument doc) async {
    // Reading a document can create excerpts (text selection -> save); the
    // Excerpts tab here needs those on return, same reasoning as the
    // projects list refreshing after a project visit.
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfReaderScreen(
          document: doc,
          onSwitchToWorkspace: () => _tabController.animateTo(3),
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _addNote() async {
    final controller = TextEditingController();
    final content = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New note'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (content == null || content.isEmpty) return;

    final note = await ProjectApi.createNote(widget.project.id, content);
    await _placeOnCanvas('note', note.id);
    await _reload();
  }

  // A fresh excerpt/note has no workspace_item yet, so it would never
  // appear on the canvas (web's or this one) until positioned - matches
  // web's nextCanvasPosition() (ProjectWorkspacePage.tsx), with the same
  // small cascading offset so new cards don't all stack on top of each
  // other.
  Future<void> _placeOnCanvas(String itemType, String targetId) async {
    final offset = (DateTime.now().millisecondsSinceEpoch % 10) * 24.0;
    await ProjectApi.saveWorkspaceBatch(widget.project.id, [
      {
        'item_type': itemType,
        'target_id': targetId,
        'x': 40.0 + offset,
        'y': 40.0 + offset,
      },
    ]);
  }

  Future<void> _startExport() async {
    setState(() => _exportMessage = 'Export queued…');
    try {
      final job = await ProjectApi.startExport(widget.project.id);
      _pollExport(job['id'] as String);
    } catch (err) {
      setState(() => _exportMessage = apiErrorMessage(err));
    }
  }

  Future<void> _pollExport(String exportId) async {
    for (var i = 0; i < 20; i++) {
      await Future.delayed(const Duration(seconds: 1));
      final job = await ProjectApi.exportStatus(exportId);
      if (job['status'] == 'ready') {
        setState(
          () => _exportMessage =
              'Export ready (download from the web app for now).',
        );
        return;
      }
      if (job['status'] == 'failed') {
        setState(
          () => _exportMessage = 'Export failed: ${job['failure_reason']}',
        );
        return;
      }
    }
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        String format = 'docx';
        bool exporting = false;
        String? statusMsg;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xff0f172a),
              title: const Text('Export Synthesis Report', style: TextStyle(color: Colors.white, fontSize: 16)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Compile notes, evidentiary citations, and defined terms into a clean synthesis brief.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Output Format', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70)),
                  const SizedBox(height: 8),
                  RadioListTile<String>(
                    value: 'docx',
                    groupValue: format,
                    activeColor: Colors.blueAccent,
                    title: const Text('Microsoft Word (.docx)', style: TextStyle(color: Colors.white, fontSize: 13)),
                    subtitle: const Text('LiquidText + Word integration with table of citations', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    onChanged: (val) => setDialogState(() => format = val!),
                  ),
                  RadioListTile<String>(
                    value: 'pdf',
                    groupValue: format,
                    activeColor: Colors.blueAccent,
                    title: const Text('Compiled Research (PDF)', style: TextStyle(color: Colors.white, fontSize: 13)),
                    subtitle: const Text('Court-ready PDF brief with page citations', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    onChanged: (val) => setDialogState(() => format = val!),
                  ),
                  if (statusMsg != null) ...[
                    const SizedBox(height: 12),
                    Text(statusMsg!, style: const TextStyle(fontSize: 12, color: Colors.cyanAccent)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                FilledButton(
                  onPressed: exporting
                      ? null
                      : () async {
                          setDialogState(() {
                            exporting = true;
                            statusMsg = 'Generating $format synthesis...';
                          });
                          try {
                            await ProjectApi.startExport(widget.project.id, format: format);
                            setDialogState(() {
                              statusMsg = 'Export queued successfully!';
                            });
                            Future.delayed(const Duration(seconds: 2), () {
                              if (ctx.mounted) Navigator.pop(ctx);
                            });
                          } catch (e) {
                            setDialogState(() {
                              exporting = false;
                              statusMsg = 'Export failed: $e';
                            });
                          }
                        },
                  child: Text(exporting ? 'Processing...' : 'Generate Export'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Documents'),
            Tab(text: 'Excerpts'),
            Tab(text: 'Notes'),
            Tab(text: 'Canvas'),
            Tab(text: 'Search'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.description_outlined),
            tooltip: 'Export Synthesis (Word / PDF)',
            onPressed: _showExportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.link),
            tooltip: 'Share links',
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => ShareManager(projectId: widget.project.id),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Export',
            onPressed: _startExport,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_exportMessage != null)
            Container(
              width: double.infinity,
              color: Colors.cyan.withValues(alpha: 0.1),
              padding: const EdgeInsets.all(8),
              child: Text(_exportMessage!, textAlign: TextAlign.center),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDocumentsTab(),
                      _buildExcerptsTab(),
                      _buildNotesTab(),
                      ProjectCanvas(
                        projectId: widget.project.id,
                        excerpts: _excerpts,
                        notes: _notes,
                        initialCardId: widget.initialCardId,
                        onTagsChanged: _reload,
                        onNavigateToExcerpt: (excerpt) {
                          final doc = _documents.where((d) => d.id == excerpt.documentId).firstOrNull;
                          if (doc != null) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PdfReaderScreen(
                                  document: doc,
                                  initialPage: excerpt.pageNumber,
                                  onSwitchToWorkspace: () => _tabController.animateTo(3),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      _buildSearchTab(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _loadMoreButton({
    required PageMeta? meta,
    required int loadedCount,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    if (!(meta?.hasMore ?? false)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: loading
            ? const CircularProgressIndicator()
            : OutlinedButton(
                onPressed: onPressed,
                child: Text('Load more ($loadedCount of ${meta!.total})'),
              ),
      ),
    );
  }

  Widget _buildDocumentsTab() {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_documents.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text('No documents yet. Upload a PDF below.'),
                  ),
                ),
              for (final doc in _documents)
                Card(
                  child: InkWell(
                    onTap: doc.status == 'ready'
                        ? () => _openDocument(doc)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.originalFilename,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doc.status == 'ready'
                                ? '${doc.pageCount ?? '?'} pages'
                                : doc.status == 'failed'
                                ? 'Failed: ${doc.failureReason}'
                                : 'Processing…',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (doc.status == 'ready') ...[
                            const SizedBox(height: 6),
                            CitationEditor(
                              document: doc,
                              onUpdated: (updated) {
                                setState(() {
                                  final idx = _documents.indexWhere(
                                    (d) => d.id == updated.id,
                                  );
                                  if (idx != -1) _documents[idx] = updated;
                                });
                              },
                            ),
                            const SizedBox(height: 6),
                            AiDocumentPanel(
                              document: doc,
                              onSummaryUpdated: (summary) {
                                setState(() {
                                  final idx = _documents.indexWhere(
                                    (d) => d.id == doc.id,
                                  );
                                  if (idx != -1) {
                                    _documents[idx] = doc.copyWith(
                                      aiSummary: summary,
                                    );
                                  }
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              _loadMoreButton(
                meta: _documentsMeta,
                loadedCount: _documents.length,
                loading: _loadingMoreDocuments,
                onPressed: _loadMoreDocuments,
              ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _uploading ? null : _uploadPdf,
            icon: _uploading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file),
            label: Text(_uploading ? 'Uploading…' : 'Upload PDF'),
          ),
        ),
      ],
    );
  }

  Widget _buildExcerptsTab() {
    if (_excerpts.isEmpty) {
      return const Center(
        child: Text('No excerpts yet. Select text in a document to save one.'),
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final excerpt in _excerpts)
            Card(
              child: ListTile(
                title: Text(
                  excerpt.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text('Page ${excerpt.pageNumber}'),
              ),
            ),
          _loadMoreButton(
            meta: _excerptsMeta,
            loadedCount: _excerpts.length,
            loading: _loadingMoreExcerpts,
            onPressed: _loadMoreExcerpts,
          ),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_notes.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: Text('No notes yet.')),
                ),
              for (final note in _notes)
                Card(
                  child: ListTile(
                    title: Text(note.title ?? 'Note'),
                    subtitle: Text(
                      note.content ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              _loadMoreButton(
                meta: _notesMeta,
                loadedCount: _notes.length,
                loading: _loadingMoreNotes,
                onPressed: _loadMoreNotes,
              ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: _addNote,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchTab() {
    final results = _searchResults;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText:
                        'Search document text, excerpts, notes, highlights…',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _runSearch(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _searching ? null : _runSearch,
                child: _searching
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Search'),
              ),
            ],
          ),
          if (_searchError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _searchError!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          if (_searchOpenError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _searchOpenError!,
                style: const TextStyle(color: Colors.amber),
              ),
            ),
          if (results != null)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 12),
                children: [
                  ..._searchResultSection(
                    'Document pages',
                    results.documentPages,
                    (r) =>
                        '${r.documentName ?? 'Document'} · page ${r.pageNumber}',
                    (r) => null,
                    (r) => _openDocumentAtPage(r.documentId, r.pageNumber),
                  ),
                  ..._searchResultSection(
                    'Excerpts',
                    results.excerpts,
                    (r) => 'Page ${r.pageNumber}',
                    (r) => r.snippet,
                    (r) => _openDocumentAtPage(r.documentId, r.pageNumber),
                  ),
                  ..._searchResultSection(
                    'Highlights & comments',
                    results.annotations,
                    (r) => '${r.annotationType} · page ${r.pageNumber}',
                    (r) => r.snippet,
                    (r) => _openDocumentAtPage(r.documentId, r.pageNumber),
                  ),
                  ..._searchResultSection(
                    'Notes',
                    results.notes,
                    (r) => r.title ?? 'Untitled note',
                    (r) => r.snippet,
                    (r) => _tabController.animateTo(3),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _searchResultSection(
    String title,
    List<SearchResult> items,
    String Function(SearchResult) meta,
    String? Function(SearchResult) snippet,
    void Function(SearchResult) onTap,
  ) {
    if (items.isEmpty) return [];

    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
      for (final r in items)
        Card(
          child: ListTile(
            title: Text(meta(r)),
            subtitle: snippet(r) != null
                ? Text(
                    snippet(r)!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            onTap: () => onTap(r),
          ),
        ),
    ];
  }
}
