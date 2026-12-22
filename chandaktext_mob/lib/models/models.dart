/// Pagination metadata. The backend's paginated endpoints (Project/
/// Document/Excerpt/Note controllers) return `response()->json($paginator)`
/// directly, i.e. Laravel's native flat LengthAwarePaginator shape -
/// current_page/last_page/total etc. sit at the TOP LEVEL alongside `data`,
/// there is no nested `meta` object (confirmed against a live response,
/// not assumed from the in-code comments claiming otherwise).
class PageMeta {
  final int currentPage;
  final int lastPage;
  final int total;

  PageMeta({required this.currentPage, required this.lastPage, required this.total});

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        currentPage: json['current_page'] as int,
        lastPage: json['last_page'] as int,
        total: json['total'] as int,
      );

  bool get hasMore => currentPage < lastPage;
}

class Paginated<T> {
  final List<T> data;
  final PageMeta meta;

  Paginated({required this.data, required this.meta});
}

class AuthUser {
  final int id;
  final String name;
  final String email;

  AuthUser({required this.id, required this.name, required this.email});

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
      );
}

class OrganizationSummary {
  final String id;
  final String name;
  final String role;

  OrganizationSummary({required this.id, required this.name, required this.role});

  factory OrganizationSummary.fromMembershipJson(Map<String, dynamic> json) =>
      OrganizationSummary(
        id: json['organization']['id'] as String,
        name: json['organization']['name'] as String,
        role: json['role'] as String,
      );
}

class Project {
  final String id;
  final String name;
  final String? description;
  final int documentsCount;
  final int notesCount;
  final int excerptsCount;

  Project({
    required this.id,
    required this.name,
    this.description,
    this.documentsCount = 0,
    this.notesCount = 0,
    this.excerptsCount = 0,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        documentsCount: (json['documents_count'] as int?) ?? 0,
        notesCount: (json['notes_count'] as int?) ?? 0,
        excerptsCount: (json['excerpts_count'] as int?) ?? 0,
      );
}

class ReaderDocument {
  final String id;
  final String projectId;
  final String originalFilename;
  final int? pageCount;
  final String status;
  final String? failureReason;
  final Map<String, dynamic>? citationMetadata;
  final String? citationApa;
  final String? citationMla;
  final String? aiSummary;

  ReaderDocument({
    required this.id,
    required this.projectId,
    required this.originalFilename,
    required this.status,
    this.pageCount,
    this.failureReason,
    this.citationMetadata,
    this.citationApa,
    this.citationMla,
    this.aiSummary,
  });

  ReaderDocument copyWith({String? aiSummary}) => ReaderDocument(
        id: id,
        projectId: projectId,
        originalFilename: originalFilename,
        status: status,
        pageCount: pageCount,
        failureReason: failureReason,
        citationMetadata: citationMetadata,
        citationApa: citationApa,
        citationMla: citationMla,
        aiSummary: aiSummary ?? this.aiSummary,
      );

  factory ReaderDocument.fromJson(Map<String, dynamic> json) => ReaderDocument(
        id: json['id'] as String,
        projectId: json['project_id'] as String,
        originalFilename: json['original_filename'] as String,
        pageCount: json['page_count'] as int?,
        status: json['status'] as String,
        failureReason: json['failure_reason'] as String?,
        aiSummary: json['ai_summary'] as String?,
        citationMetadata: (json['citation_metadata'] as Map?)?.cast<String, dynamic>(),
        citationApa: json['citation_apa'] as String?,
        citationMla: json['citation_mla'] as String?,
      );
}

class Tag {
  final String id;
  final String name;

  Tag({required this.id, required this.name});

  factory Tag.fromJson(Map<String, dynamic> json) => Tag(
        id: json['id'] as String,
        name: json['name'] as String,
      );
}

List<Tag> _tagsFromJson(Map<String, dynamic> json) =>
    (json['tags'] as List?)?.map((t) => Tag.fromJson(t as Map<String, dynamic>)).toList() ?? [];

class Excerpt {
  final String id;
  final String documentId;
  final int pageNumber;
  final String text;
  final List<Tag> tags;

  Excerpt({
    required this.id,
    required this.documentId,
    required this.pageNumber,
    required this.text,
    this.tags = const [],
  });

  factory Excerpt.fromJson(Map<String, dynamic> json) => Excerpt(
        id: json['id'] as String,
        documentId: json['document_id'] as String,
        pageNumber: json['page_number'] as int,
        text: json['text'] as String,
        tags: _tagsFromJson(json),
      );
}

/// Mirrors `backend/app/Models/Annotation.php` - `payload` is deliberately
/// untyped JSON (same convention the backend uses), since its shape differs
/// by `type`: highlight/underline carry `{rects: [...], text}` (0-1
/// normalized, same space as `Excerpt.sourceRects`/web's PdfViewer); comment
/// carries `{x, y}`; ink (Phase 2) carries `{points, size, tool}`.
class Annotation {
  final String id;
  final String documentId;
  final int pageNumber;
  final String type;
  final String? color;
  final String? commentText;
  final Map<String, dynamic> payload;

  Annotation({
    required this.id,
    required this.documentId,
    required this.pageNumber,
    required this.type,
    this.color,
    this.commentText,
    required this.payload,
  });

  factory Annotation.fromJson(Map<String, dynamic> json) => Annotation(
        id: json['id'] as String,
        documentId: json['document_id'] as String,
        pageNumber: json['page_number'] as int,
        type: json['type'] as String,
        color: json['color'] as String?,
        commentText: json['comment_text'] as String?,
        payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      );
}

/// Phase 7: one shape for all four of SearchController's result kinds
/// (`document_page`/`excerpt`/`note`/`annotation`) rather than four Dart
/// classes - every field other than `type` is nullable because which ones
/// are populated depends on `type` (mirrors web's SearchResult* union
/// types in types/api.ts, just flattened since Dart has no discriminated
/// union syntax as light as TypeScript's).
class SearchResult {
  final String type;
  final String? id;
  final String? documentId;
  final String? documentName;
  final int? pageNumber;
  final String? annotationType;
  final String? title;
  final String? snippet;

  SearchResult({
    required this.type,
    this.id,
    this.documentId,
    this.documentName,
    this.pageNumber,
    this.annotationType,
    this.title,
    this.snippet,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) => SearchResult(
        type: json['type'] as String,
        id: json['id'] as String?,
        documentId: json['document_id'] as String?,
        documentName: json['document_name'] as String?,
        pageNumber: json['page_number'] as int?,
        annotationType: json['annotation_type'] as String?,
        title: json['title'] as String?,
        snippet: json['snippet'] as String?,
      );
}

class SearchResults {
  final List<SearchResult> documentPages;
  final List<SearchResult> excerpts;
  final List<SearchResult> notes;
  final List<SearchResult> annotations;

  SearchResults({
    required this.documentPages,
    required this.excerpts,
    required this.notes,
    required this.annotations,
  });

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    List<SearchResult> list(String key) =>
        ((json[key] as List?) ?? []).map((e) => SearchResult.fromJson(e as Map<String, dynamic>)).toList();

    return SearchResults(
      documentPages: list('document_pages'),
      excerpts: list('excerpts'),
      notes: list('notes'),
      annotations: list('annotations'),
    );
  }
}

class ResearchNote {
  final String id;
  final String? title;
  final String? content;
  final List<Tag> tags;

  ResearchNote({required this.id, this.title, this.content, this.tags = const []});

  factory ResearchNote.fromJson(Map<String, dynamic> json) => ResearchNote(
        id: json['id'] as String,
        title: json['title'] as String?,
        content: json['content'] as String?,
        tags: _tagsFromJson(json),
      );
}

/// Defined contractual or statutory term (LiquidText Lesson 17 & Corporate Law Demo).
class PhraseDefinition {
  final String id;
  final String projectId;
  final String? documentId;
  final String term;
  final String definition;
  final int? pageNumber;

  PhraseDefinition({
    required this.id,
    required this.projectId,
    this.documentId,
    required this.term,
    required this.definition,
    this.pageNumber,
  });

  factory PhraseDefinition.fromJson(Map<String, dynamic> json) => PhraseDefinition(
        id: json['id'] as String,
        projectId: json['project_id'] as String,
        documentId: json['document_id'] as String?,
        term: json['term'] as String,
        definition: json['definition'] as String,
        pageNumber: json['page_number'] as int?,
      );
}

/// Workspace board within a project (LiquidText Lesson 7: Multiple Workspaces).
class WorkspaceBoard {
  final String id;
  final String projectId;
  final String name;
  final String? color;
  final int orderIndex;
  final int? itemsCount;

  WorkspaceBoard({
    required this.id,
    required this.projectId,
    required this.name,
    this.color,
    required this.orderIndex,
    this.itemsCount,
  });

  factory WorkspaceBoard.fromJson(Map<String, dynamic> json) => WorkspaceBoard(
        id: json['id'] as String,
        projectId: json['project_id'] as String,
        name: json['name'] as String,
        color: json['color'] as String?,
        orderIndex: json['order_index'] as int? ?? 0,
        itemsCount: json['items_count'] as int?,
      );
}

/// A card's position/size on the project canvas (Phase 7: mobile canvas
/// editing, matching web/src/components/WorkspaceCanvas.tsx). `itemType`
/// + `targetId` identify which Excerpt or ResearchNote this card renders -
/// the same typed-pair pattern the backend uses instead of a raw
/// polymorphic FK (see backend's CleansUpWorkspaceReferences doc comment).
class WorkspaceItem {
  final String id;
  final String? workspaceId;
  final String itemType; // 'excerpt' | 'note'
  final String targetId;
  final double x;
  final double y;
  final double width;
  final double height;

  WorkspaceItem({
    required this.id,
    this.workspaceId,
    required this.itemType,
    required this.targetId,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory WorkspaceItem.fromJson(Map<String, dynamic> json) => WorkspaceItem(
        id: json['id'] as String,
        workspaceId: json['workspace_id'] as String?,
        itemType: json['item_type'] as String,
        targetId: json['target_id'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num?)?.toDouble() ?? 240,
        height: (json['height'] as num?)?.toDouble() ?? 120,
      );
}

class ProjectLink {
  final String id;
  final String sourceType;
  final String sourceId;
  final String targetType;
  final String targetId;
  final String? label;

  ProjectLink({
    required this.id,
    required this.sourceType,
    required this.sourceId,
    required this.targetType,
    required this.targetId,
    this.label,
  });

  factory ProjectLink.fromJson(Map<String, dynamic> json) => ProjectLink(
        id: json['id'] as String,
        sourceType: json['source_type'] as String,
        sourceId: json['source_id'] as String,
        targetType: json['target_type'] as String,
        targetId: json['target_id'] as String,
        label: json['label'] as String?,
      );
}

class UsageSummary {
  final String plan;
  final int projectsUsed;
  final int projectsLimit;
  final int storageUsedBytes;
  final int storageLimitBytes;

  UsageSummary({
    required this.plan,
    required this.projectsUsed,
    required this.projectsLimit,
    required this.storageUsedBytes,
    required this.storageLimitBytes,
  });

  factory UsageSummary.fromJson(Map<String, dynamic> json) => UsageSummary(
        plan: json['plan'] as String,
        projectsUsed: json['projects']['used'] as int,
        projectsLimit: json['projects']['limit'] as int,
        storageUsedBytes: json['storage_bytes']['used'] as int,
        storageLimitBytes: json['storage_bytes']['limit'] as int,
      );
}

/// Phase 10: mirrors App\Models\ProjectShare's JSON shape (password_hash is
/// always hidden server-side - see $hidden on that model).
class ProjectShare {
  final String id;
  final String token;
  final DateTime expiresAt;
  final DateTime? revokedAt;

  ProjectShare({required this.id, required this.token, required this.expiresAt, this.revokedAt});

  factory ProjectShare.fromJson(Map<String, dynamic> json) => ProjectShare(
        id: json['id'] as String,
        token: json['token'] as String,
        expiresAt: DateTime.parse(json['expires_at'] as String),
        revokedAt: json['revoked_at'] != null ? DateTime.parse(json['revoked_at'] as String) : null,
      );

  bool get isActive => revokedAt == null && expiresAt.isAfter(DateTime.now());
}
