

-- ============================================================
-- B01 学段表
-- ============================================================

CREATE TABLE education_stages (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B02 学科表
-- ============================================================

CREATE TABLE subjects (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B03 学段学科关联表
-- ============================================================

CREATE TABLE stage_subjects (
    stage_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    PRIMARY KEY(stage_id, subject_id),

    FOREIGN KEY(stage_id)
        REFERENCES education_stages(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;

CREATE INDEX idx_stage_subjects_subject
ON stage_subjects(subject_id, stage_id);

-- ============================================================
-- B04 年级表
-- ============================================================

CREATE TABLE grades (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    stage_id TEXT NOT NULL,
    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(stage_id, code),
    UNIQUE(stage_id, id),

    FOREIGN KEY(stage_id)
        REFERENCES education_stages(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_grades_stage_sort
ON grades(stage_id, sort_order, id);

-- ============================================================
-- B05 教材版本表
-- ============================================================

CREATE TABLE textbook_editions (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    publisher TEXT,
    revision_label TEXT,
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B06 教材册别表
-- ============================================================

CREATE TABLE textbook_volumes (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B07 教材表
-- ============================================================

CREATE TABLE textbooks (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),
    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    stage_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    grade_id TEXT NOT NULL,
    edition_id TEXT NOT NULL,
    volume_id TEXT NOT NULL,

    isbn TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(grade_id, subject_id, edition_id, volume_id),
    UNIQUE(subject_id, id),

    FOREIGN KEY(stage_id, subject_id)
        REFERENCES stage_subjects(stage_id, subject_id)
        ON DELETE RESTRICT,

    FOREIGN KEY(stage_id, grade_id)
        REFERENCES grades(stage_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(edition_id)
        REFERENCES textbook_editions(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(volume_id)
        REFERENCES textbook_volumes(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_textbooks_stage_subject_grade
ON textbooks(
    stage_id,
    subject_id,
    grade_id,
    sort_order,
    id
);

CREATE INDEX idx_textbooks_edition
ON textbooks(edition_id);

CREATE INDEX idx_textbooks_volume
ON textbooks(volume_id);

-- ============================================================
-- B08 章节目录表
-- ============================================================

CREATE TABLE chapters (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,
    textbook_id TEXT NOT NULL,
    parent_id TEXT,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(parent_id IS NULL OR parent_id <> id),

    UNIQUE(textbook_id, code),
    UNIQUE(textbook_id, id),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id, textbook_id)
        REFERENCES textbooks(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(textbook_id, parent_id)
        REFERENCES chapters(textbook_id, id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_chapters_textbook_parent_sort
ON chapters(textbook_id, parent_id, sort_order, id);

-- ============================================================
-- 章节新增防环触发器
-- ============================================================

CREATE TRIGGER trg_chapters_insert_cycle
AFTER INSERT ON chapters
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'chapter_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT c.parent_id
            FROM chapters AS c
            JOIN ancestors AS a ON c.id = a.id
            WHERE c.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- 章节移动防环触发器
-- ============================================================

CREATE TRIGGER trg_chapters_update_cycle
AFTER UPDATE OF id, parent_id, textbook_id ON chapters
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'chapter_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT c.parent_id
            FROM chapters AS c
            JOIN ancestors AS a ON c.id = a.id
            WHERE c.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- B09 知识点表
-- ============================================================

CREATE TABLE knowledge_points (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,
    parent_id TEXT,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    description TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(parent_id IS NULL OR parent_id <> id),

    UNIQUE(subject_id, code),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, parent_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_knowledge_points_subject_parent_sort
ON knowledge_points(subject_id, parent_id, sort_order, id);

-- ============================================================
-- 知识点新增防环触发器
-- ============================================================

CREATE TRIGGER trg_knowledge_points_insert_cycle
AFTER INSERT ON knowledge_points
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'knowledge_point_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT k.parent_id
            FROM knowledge_points AS k
            JOIN ancestors AS a ON k.id = a.id
            WHERE k.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- 知识点移动防环触发器
-- ============================================================

CREATE TRIGGER trg_knowledge_points_update_cycle
AFTER UPDATE OF id, parent_id, subject_id ON knowledge_points
WHEN NEW.parent_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'knowledge_point_cycle')
    WHERE NEW.id IN (
        WITH RECURSIVE ancestors(id) AS (
            SELECT NEW.parent_id

            UNION

            SELECT k.parent_id
            FROM knowledge_points AS k
            JOIN ancestors AS a ON k.id = a.id
            WHERE k.parent_id IS NOT NULL
        )
        SELECT id FROM ancestors
    );
END;

-- ============================================================
-- B10 章节知识点关联表
-- ============================================================

CREATE TABLE chapter_knowledge_points (
    chapter_id TEXT NOT NULL,
    knowledge_point_id TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    created_at INTEGER NOT NULL,

    PRIMARY KEY(chapter_id, knowledge_point_id),

    FOREIGN KEY(subject_id, chapter_id)
        REFERENCES chapters(subject_id, id)
        ON DELETE RESTRICT,

    FOREIGN KEY(subject_id, knowledge_point_id)
        REFERENCES knowledge_points(subject_id, id)
        ON DELETE RESTRICT
) STRICT, WITHOUT ROWID;

CREATE INDEX idx_chapter_knowledge_points_reverse
ON chapter_knowledge_points(knowledge_point_id, chapter_id);

-- ============================================================
-- B11 作答类型表
-- ============================================================

CREATE TABLE answer_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B12 业务题型表
-- ============================================================

CREATE TABLE question_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    subject_id TEXT NOT NULL,

    code TEXT NOT NULL CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    description TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    UNIQUE(subject_id, code),
    UNIQUE(subject_id, id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_question_types_subject_sort
ON question_types(subject_id, sort_order, id);

-- ============================================================
-- B13 内容特征表
-- ============================================================

CREATE TABLE content_features (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B14 难度等级表
-- ============================================================

CREATE TABLE difficulty_levels (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    level_no INTEGER NOT NULL UNIQUE
        CHECK(level_no > 0),

    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B15 标签分类表
-- ============================================================

CREATE TABLE tag_categories (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B16 标签表
-- ============================================================

CREATE TABLE tags (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    category_id TEXT,
    name TEXT NOT NULL CHECK(trim(name) <> ''),
    color TEXT,

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    CHECK(
        color IS NULL OR (
            length(color) = 7
            AND substr(color, 1, 1) = '#'
            AND substr(color, 2)
                NOT GLOB '*[^0-9A-Fa-f]*'
        )
    ),

    FOREIGN KEY(category_id)
        REFERENCES tag_categories(id)
        ON DELETE RESTRICT
) STRICT;

CREATE UNIQUE INDEX uq_tags_grouped_name
ON tags(category_id, name)
WHERE category_id IS NOT NULL;

CREATE UNIQUE INDEX uq_tags_ungrouped_name
ON tags(name)
WHERE category_id IS NULL;

CREATE INDEX idx_tags_category_sort
ON tags(category_id, sort_order, id);

-- ============================================================
-- B17 来源类型表
-- ============================================================

CREATE TABLE source_types (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    code TEXT NOT NULL UNIQUE CHECK(trim(code) <> ''),
    name TEXT NOT NULL CHECK(trim(name) <> ''),

    sort_order INTEGER NOT NULL DEFAULT 0
        CHECK(sort_order >= 0),
    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at)
) STRICT;

-- ============================================================
-- B18 题目来源表
-- ============================================================

CREATE TABLE sources (
    id TEXT PRIMARY KEY CHECK(length(id) = 36),

    source_type_id TEXT NOT NULL,
    textbook_id TEXT,

    name TEXT NOT NULL CHECK(trim(name) <> ''),
    source_year INTEGER
        CHECK(source_year BETWEEN 1 AND 9999),

    region TEXT,
    organization TEXT,
    notes TEXT,

    is_enabled INTEGER NOT NULL DEFAULT 1
        CHECK(is_enabled IN (0, 1)),

    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
        CHECK(updated_at >= created_at),

    FOREIGN KEY(source_type_id)
        REFERENCES source_types(id)
        ON DELETE RESTRICT,

    FOREIGN KEY(textbook_id)
        REFERENCES textbooks(id)
        ON DELETE RESTRICT
) STRICT;

CREATE INDEX idx_sources_type_year
ON sources(source_type_id, source_year DESC, id);

CREATE INDEX idx_sources_textbook
ON sources(textbook_id);

