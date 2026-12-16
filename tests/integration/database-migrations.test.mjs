import assert from "node:assert/strict"
import { randomUUID } from "node:crypto"
import {
  existsSync,
  mkdirSync,
  mkdtempSync,
  rmSync,
  writeFileSync
} from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join, resolve, sep } from "node:path"
import { DatabaseSync } from "node:sqlite"
import { test } from "node:test"
import { fileURLToPath } from "node:url"

import { initializeDatabase } from "../../scripts/init-db.mjs"

const currentFile = fileURLToPath(import.meta.url)
const projectRoot = dirname(dirname(dirname(currentFile)))
const migrationsDir = join(projectRoot, "database", "migrations")
const developmentDatabasePath = resolve(
  projectRoot,
  "dev-data",
  "database",
  "edu-question-bank.sqlite"
)

function createTestDirectory(t) {
  const directory = mkdtempSync(join(tmpdir(), "eqb-migrations-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  return directory
}

function createTestDatabase(t) {
  const directory = createTestDirectory(t)
  const databasePath = resolve(directory, "test.sqlite")
  const temporaryRoot = resolve(tmpdir()) + sep

  assert.ok(databasePath.startsWith(temporaryRoot))
  assert.notEqual(
    databasePath.toLowerCase(),
    developmentDatabasePath.toLowerCase()
  )
  assert.equal(existsSync(databasePath), false)

  return { directory, databasePath }
}

function openTestDatabase(databasePath) {
  const db = new DatabaseSync(databasePath)
  db.exec("PRAGMA foreign_keys = ON")
  return db
}

function readSchema(db) {
  return db.prepare(`
    SELECT type, name, tbl_name, sql
    FROM sqlite_schema
    WHERE name NOT LIKE 'sqlite_%'
    ORDER BY type, name
  `).all()
}

test("空数据库按顺序迁移并校验结构、约束及完整性", t => {
  const { databasePath } = createTestDatabase(t)

  const result = initializeDatabase({
    databasePath,
    migrationsDir,
    logger: () => {}
  })

  assert.equal(result.databasePath, databasePath)
  assert.equal(result.appliedMigrations, 2)
  assert.equal(result.skippedMigrations, 0)
  assert.equal(result.tables, 28)
  assert.equal(result.views, 1)
  assert.equal(result.triggers, 8)

  const db = openTestDatabase(databasePath)

  try {
    const migrations = db.prepare(`
      SELECT version, file_name
      FROM schema_migrations
      ORDER BY version
    `).all().map(row => ({
      version: row.version,
      file_name: row.file_name
    }))

    assert.deepEqual(migrations, [
      { version: 1, file_name: "0001_education_foundation.sql" },
      { version: 2, file_name: "0002_question_core.sql" }
    ])

    const tables = db.prepare(`
      SELECT COUNT(*) AS count
      FROM sqlite_schema
      WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
    `).get()
    const views = db.prepare(`
      SELECT name FROM sqlite_schema WHERE type = 'view'
    `).all()
    const triggers = db.prepare(`
      SELECT COUNT(*) AS count
      FROM sqlite_schema
      WHERE type = 'trigger'
    `).get()

    assert.equal(tables.count, 28)
    assert.deepEqual(views.map(view => view.name), ["current_questions"])
    assert.equal(triggers.count, 8)

    const indexes = new Set(
      db.prepare(`
        SELECT name FROM sqlite_schema WHERE type = 'index'
      `).all().map(index => index.name)
    )

    for (const indexName of [
      "idx_stage_subjects_subject",
      "idx_chapters_textbook_parent_sort",
      "uq_tags_grouped_name",
      "idx_questions_active_updated",
      "idx_question_versions_chapter",
      "uq_question_version_primary_source",
      "idx_question_states_favorites"
    ]) {
      assert.ok(indexes.has(indexName), `Missing index ${indexName}`)
    }

    const stageSql = db.prepare(`
      SELECT sql FROM sqlite_schema
      WHERE type = 'table' AND name = 'education_stages'
    `).get().sql
    assert.match(stageSql, /STRICT/)
    assert.match(stageSql, /CHECK\(trim\(code\) <> ''\)/)

    const insertStage = db.prepare(`
      INSERT INTO education_stages (
        id, code, name, sort_order, created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?)
    `)
    const stageId = randomUUID()

    assert.throws(() => insertStage.run(
      randomUUID(), "", "Invalid", 0, 1, 1
    ))
    assert.throws(() => insertStage.run(
      randomUUID(), "NEGATIVE", "Invalid", -1, 1, 1
    ))

    insertStage.run(stageId, "STAGE-1", "Stage", 0, 1, 1)
    assert.throws(() => insertStage.run(
      randomUUID(), "STAGE-1", "Duplicate", 0, 1, 1
    ))

    assert.throws(() => db.prepare(`
      INSERT INTO grades (id, stage_id, code, name, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?)
    `).run(randomUUID(), "missing-stage", "G1", "Grade 1", 1, 1))

    assert.equal(
      db.prepare("PRAGMA foreign_keys").get().foreign_keys,
      1
    )
    assert.deepEqual(db.prepare("PRAGMA foreign_key_check").all(), [])
    assert.equal(
      db.prepare("PRAGMA integrity_check").get().integrity_check,
      "ok"
    )
  } finally {
    db.close()
  }
})

test("重复初始化跳过已应用迁移且数据库结构不变", t => {
  const { databasePath } = createTestDatabase(t)

  initializeDatabase({ databasePath, migrationsDir, logger: () => {} })

  const before = openTestDatabase(databasePath)
  let schemaBefore
  let migrationsBefore

  try {
    schemaBefore = readSchema(before)
    migrationsBefore = before.prepare(`
      SELECT version, file_name, checksum, applied_at
      FROM schema_migrations
      ORDER BY version
    `).all()
  } finally {
    before.close()
  }

  const repeated = initializeDatabase({
    databasePath,
    migrationsDir,
    logger: () => {}
  })

  assert.equal(repeated.appliedMigrations, 0)
  assert.equal(repeated.skippedMigrations, 2)

  const after = openTestDatabase(databasePath)

  try {
    assert.deepEqual(readSchema(after), schemaBefore)
    assert.deepEqual(after.prepare(`
      SELECT version, file_name, checksum, applied_at
      FROM schema_migrations
      ORDER BY version
    `).all(), migrationsBefore)
    assert.deepEqual(after.prepare("PRAGMA foreign_key_check").all(), [])
    assert.equal(
      after.prepare("PRAGMA integrity_check").get().integrity_check,
      "ok"
    )
  } finally {
    after.close()
  }
})

test("失败迁移事务回滚其DDL并保留此前成功迁移", t => {
  const { directory, databasePath } = createTestDatabase(t)
  const isolatedMigrationsDir = join(directory, "migrations")
  mkdirSync(isolatedMigrationsDir)

  writeFileSync(
    join(isolatedMigrationsDir, "0001_valid.sql"),
    "CREATE TABLE committed_marker (id INTEGER PRIMARY KEY) STRICT;\n",
    "utf8"
  )
  writeFileSync(
    join(isolatedMigrationsDir, "0002_failure.sql"),
    [
      "CREATE TABLE rolled_back_marker (id INTEGER PRIMARY KEY) STRICT;",
      "INSERT INTO missing_table (id) VALUES (1);",
      ""
    ].join("\n"),
    "utf8"
  )

  assert.throws(() => initializeDatabase({
    databasePath,
    migrationsDir: isolatedMigrationsDir,
    logger: () => {}
  }))

  assert.equal(existsSync(databasePath), true)

  const db = openTestDatabase(databasePath)

  try {
    const tables = new Set(
      db.prepare(`
        SELECT name FROM sqlite_schema WHERE type = 'table'
      `).all().map(table => table.name)
    )

    assert.ok(tables.has("committed_marker"))
    assert.ok(!tables.has("rolled_back_marker"))
    assert.deepEqual(db.prepare(`
      SELECT version, file_name FROM schema_migrations ORDER BY version
    `).all().map(row => ({
      version: row.version,
      file_name: row.file_name
    })), [
      { version: 1, file_name: "0001_valid.sql" }
    ])
    assert.deepEqual(db.prepare("PRAGMA foreign_key_check").all(), [])
    assert.equal(
      db.prepare("PRAGMA integrity_check").get().integrity_check,
      "ok"
    )
  } finally {
    db.close()
  }
})
