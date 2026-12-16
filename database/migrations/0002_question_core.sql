-- ============================================================
-- EduQuestionBank
-- Migration 0002
-- Core Question Model
-- ============================================================

-- C01 题目身份表

CREATE TABLE questions (
    id TEXT PRIMARY KEY
        CHECK(length(id) = 36),

    question_no TEXT NOT NULL UNIQUE
        CHECK(trim(question_no) <> ''),

    current_version_no INTEGER NOT NULL
        CHECK(current_version_no >= 1),

    created_at INTEGER NOT NULL,

    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    deleted_at INTEGER,

    deletion_reason TEXT,

    CHECK(
        deleted_at IS NOT NULL
        OR deletion_reason IS NULL
    ),

    FOREIGN KEY(id, current_version_no)
        REFERENCES question_versions(
            question_id,
            version_no
        )
        DEFERRABLE INITIALLY DEFERRED
) STRICT;


CREATE INDEX idx_questions_active_updated
ON questions(updated_at DESC, id)
WHERE deleted_at IS NULL;


CREATE INDEX idx_questions_deleted
ON questions(deleted_at DESC, id)
WHERE deleted_at IS NOT NULL;


-- ============================================================
-- C02 题目正式版本
-- ============================================================

CREATE TABLE question_versions (
    id TEXT PRIMARY KEY
        CHECK(length(id) = 36),

    question_id TEXT NOT NULL,

    version_no INTEGER NOT NULL
        CHECK(version_no > 0),

    subject_id TEXT NOT NULL,

    primary_chapter_id TEXT NOT NULL,

    answer_type_id TEXT NOT NULL,

    question_type_id TEXT,

    difficulty_id TEXT,

    score_units INTEGER NOT NULL DEFAULT 0
        CHECK(score_units >= 0),

    schema_version INTEGER NOT NULL DEFAULT 1
        CHECK(schema_version >= 1),

    content_json TEXT NOT NULL
        CHECK(json_valid(content_json)),

    classification_snapshot_json TEXT NOT NULL
        CHECK(json_valid(classification_snapshot_json)),

    content_hash TEXT NOT NULL
        CHECK(
            length(content_hash) = 64
            AND content_hash NOT GLOB '*[^0-9a-f]*'
        ),

    revision_note TEXT,

    restored_from_version_no INTEGER,

    created_at INTEGER NOT NULL,

    CHECK(
        restored_from_version_no IS NULL
        OR (
            restored_from_version_no >= 1
            AND restored_from_version_no < version_no
        )
    ),

    CHECK(
        json_type(content_json, '$')
        IS 'object'
    ),

    CHECK(
        json_type(content_json, '$.root')
        IS 'object'
    ),

    CHECK(
        json_type(content_json, '$.subQuestions')
        IS 'array'
    ),

    CHECK(
        json_type(content_json, '$.schemaVersion')
        IS 'integer'
        AND json_extract(
            content_json,
            '$.schemaVersion'
        ) = schema_version
    ),

    CHECK(
        json_type(content_json, '$.root.scoreUnits')
        IS 'integer'
        AND json_extract(
            content_json,
            '$.root.scoreUnits'
        ) = score_units
    ),

    CHECK(
        json_type(
            classification_snapshot_json,
            '$'
        ) IS 'object'
    ),

    UNIQUE(question_id, version_no),

    UNIQUE(subject_id, id),

    FOREIGN KEY(question_id)
        REFERENCES questions(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, primary_chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(answer_type_id)
        REFERENCES answer_types(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, question_type_id)
        REFERENCES question_types(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(difficulty_id)
        REFERENCES difficulty_levels(id)
        ON DELETE RESTRICT
) STRICT;


CREATE INDEX idx_question_versions_chapter
ON question_versions(
    primary_chapter_id,
    question_id,
    version_no
);


CREATE INDEX idx_question_versions_subject
ON question_versions(
    subject_id,
    created_at DESC
);


CREATE INDEX idx_question_versions_type
ON question_versions(question_type_id);


CREATE INDEX idx_question_versions_answer_type
ON question_versions(answer_type_id);


CREATE INDEX idx_question_versions_difficulty
ON question_versions(difficulty_id);


CREATE INDEX idx_question_versions_hash
ON question_versions(content_hash);


-- 正式版本主记录禁止直接修改

CREATE TRIGGER trg_question_versions_immutable
BEFORE UPDATE ON question_versions
BEGIN
    SELECT RAISE(
        ABORT,
        'question_version_is_immutable'
    );
END;


-- ============================================================
-- C03 题目关联章节
-- ============================================================

CREATE TABLE question_version_chapters (
    version_id TEXT NOT NULL,

    chapter_id TEXT NOT NULL,

    subject_id TEXT NOT NULL,

    PRIMARY KEY(version_id, chapter_id),

    FOREIGN KEY(subject_id, version_id)
        REFERENCES question_versions(subject_id, id)
        ON DELETE CASCADE,

    FOREIGN KEY(subject_id, chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_chapters_reverse
ON question_version_chapters(
    chapter_id,
    version_id
);


-- 关联章节不能重复包含主章节

CREATE TRIGGER trg_question_chapters_no_primary_insert
BEFORE INSERT ON question_version_chapters
WHEN EXISTS (
    SELECT 1
    FROM question_versions
    WHERE id = NEW.version_id
      AND primary_chapter_id = NEW.chapter_id
)
BEGIN
    SELECT RAISE(
        ABORT,
        'primary_chapter_duplicated'
    );
END;


CREATE TRIGGER trg_question_chapters_no_primary_update
BEFORE UPDATE ON question_version_chapters
WHEN EXISTS (
    SELECT 1
    FROM question_versions
    WHERE id = NEW.version_id
      AND primary_chapter_id = NEW.chapter_id
)
BEGIN
    SELECT RAISE(
        ABORT,
        'primary_chapter_duplicated'
    );
END;


-- ============================================================
-- C04 题目知识点关联
-- ============================================================

CREATE TABLE question_version_knowledge_points (
    version_id TEXT NOT NULL,

    knowledge_point_id TEXT NOT NULL,

    subject_id TEXT NOT NULL,

    PRIMARY KEY(
        version_id,
        knowledge_point_id
    ),

    FOREIGN KEY(subject_id, version_id)
        REFERENCES question_versions(subject_id, id)
        ON DELETE CASCADE,

    FOREIGN KEY(subject_id, knowledge_point_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_knowledge_reverse
ON question_version_knowledge_points(
    knowledge_point_id,
    version_id
);


-- ============================================================
-- C05 题目内容特征关联
-- ============================================================

CREATE TABLE question_version_features (
    version_id TEXT NOT NULL,

    feature_id TEXT NOT NULL,

    PRIMARY KEY(version_id, feature_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(feature_id)
        REFERENCES content_features(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_features_reverse
ON question_version_features(
    feature_id,
    version_id
);


-- ============================================================
-- C06 题目标签关联
-- ============================================================

CREATE TABLE question_version_tags (
    version_id TEXT NOT NULL,

    tag_id TEXT NOT NULL,

    PRIMARY KEY(version_id, tag_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(tag_id)
        REFERENCES tags(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE INDEX idx_question_version_tags_reverse
ON question_version_tags(
    tag_id,
    version_id
);


-- ============================================================
-- C07 题目来源关联
-- ============================================================

CREATE TABLE question_version_sources (
    version_id TEXT NOT NULL,

    source_id TEXT NOT NULL,

    original_question_no TEXT,

    page_reference TEXT,

    is_primary INTEGER NOT NULL DEFAULT 0
        CHECK(is_primary IN (0, 1)),

    notes TEXT,

    PRIMARY KEY(version_id, source_id),

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE,

    FOREIGN KEY(source_id)
        REFERENCES sources(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;


CREATE UNIQUE INDEX uq_question_version_primary_source
ON question_version_sources(version_id)
WHERE is_primary = 1;


CREATE INDEX idx_question_version_sources_reverse
ON question_version_sources(
    source_id,
    version_id
);


-- ============================================================
-- C08 题目个人属性
-- ============================================================

CREATE TABLE question_user_states (
    question_id TEXT PRIMARY KEY,

    is_favorite INTEGER NOT NULL DEFAULT 0
        CHECK(is_favorite IN (0, 1)),

    is_important INTEGER NOT NULL DEFAULT 0
        CHECK(is_important IN (0, 1)),

    personal_note TEXT,

    updated_at INTEGER NOT NULL,

    FOREIGN KEY(question_id)
        REFERENCES questions(id)
        ON DELETE CASCADE
) STRICT;


CREATE INDEX idx_question_states_favorites
ON question_user_states(question_id)
WHERE is_favorite = 1;


CREATE INDEX idx_question_states_important
ON question_user_states(question_id)
WHERE is_important = 1;


-- ============================================================
-- C09 题目版本锁定控制
-- ============================================================

CREATE TABLE question_version_controls (
    version_id TEXT PRIMARY KEY,

    is_locked INTEGER NOT NULL DEFAULT 0
        CHECK(is_locked IN (0, 1)),

    lock_note TEXT,

    updated_at INTEGER NOT NULL,

    FOREIGN KEY(version_id)
        REFERENCES question_versions(id)
        ON DELETE CASCADE
) STRICT;


-- 删除版本前检查锁定状态

CREATE TRIGGER trg_question_versions_protect_locked
BEFORE DELETE ON question_versions
WHEN EXISTS (
    SELECT 1
    FROM question_version_controls
    WHERE version_id = OLD.id
      AND is_locked = 1
)
BEGIN
    SELECT RAISE(
        ABORT,
        'question_version_is_locked'
    );
END;


-- ============================================================
-- CV01 当前题目视图
-- ============================================================

CREATE VIEW current_questions AS
SELECT
    q.id AS question_id,
    q.question_no,
    q.current_version_no,

    v.id AS version_id,
    v.subject_id,
    v.primary_chapter_id,
    v.answer_type_id,
    v.question_type_id,
    v.difficulty_id,

    v.score_units,
    v.schema_version,
    v.content_json,
    v.classification_snapshot_json,
    v.content_hash,
    v.revision_note,

    q.created_at,
    q.updated_at,

    COALESCE(us.is_favorite, 0) AS is_favorite,
    COALESCE(us.is_important, 0) AS is_important,

    us.personal_note

FROM questions AS q

JOIN question_versions AS v
    ON v.question_id = q.id
   AND v.version_no = q.current_version_no

LEFT JOIN question_user_states AS us
    ON us.question_id = q.id

WHERE q.deleted_at IS NULL;
