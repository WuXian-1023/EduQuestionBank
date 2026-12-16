import { DatabaseSync } from "node:sqlite"

import {
  mkdirSync,
  readFileSync,
  readdirSync
} from "node:fs"

import {
  dirname,
  join,
  resolve
} from "node:path"

import { fileURLToPath } from "node:url"
import { createHash } from "node:crypto"

const currentFile = fileURLToPath(import.meta.url)
const projectRoot = dirname(dirname(currentFile))
const defaultMigrationsDir = join(
  projectRoot,
  "database",
  "migrations"
)
const defaultDatabasePath = join(
  projectRoot,
  "dev-data",
  "database",
  "edu-question-bank.sqlite"
)

export function initializeDatabase({
  databasePath = defaultDatabasePath,
  migrationsDir = defaultMigrationsDir,
  logger = console.log
} = {}) {
  const resolvedDatabasePath = resolve(databasePath)
  const resolvedMigrationsDir = resolve(migrationsDir)

  mkdirSync(dirname(resolvedDatabasePath), {
    recursive: true
  })

  logger("")
  logger("========================================")
  logger("EduQuestionBank Database Initialization")
  logger("========================================")
  logger("")
  logger("Database:", resolvedDatabasePath)

  const db = new DatabaseSync(resolvedDatabasePath)

  try {
    db.exec(`
      PRAGMA foreign_keys = ON;
      PRAGMA busy_timeout = 5000;
      PRAGMA journal_mode = WAL;
      PRAGMA synchronous = FULL;
    `)

    const foreignKeys = db.prepare(
      "PRAGMA foreign_keys"
    ).get()

    if (foreignKeys.foreign_keys !== 1) {
      throw new Error(
        "SQLite foreign keys are disabled"
      )
    }

    const version = db.prepare(
      "SELECT sqlite_version() AS version"
    ).get()

    logger("SQLite version:", version.version)

    const jsonSupport = db.prepare(
      "SELECT json_valid('{}') AS supported"
    ).get()

    if (jsonSupport.supported !== 1) {
      throw new Error(
        "SQLite JSON functions are unavailable"
      )
    }

    db.exec(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER PRIMARY KEY,

        file_name TEXT NOT NULL UNIQUE,

        checksum TEXT NOT NULL,

        applied_at INTEGER NOT NULL
      ) STRICT;
    `)

    const migrationFiles = readdirSync(resolvedMigrationsDir)
      .filter(
        file => /^\d{4}_[a-z0-9_]+\.sql$/.test(file)
      )
      .sort()

    if (migrationFiles.length === 0) {
      throw new Error(
        "No migration files found"
      )
    }

    let expectedVersion = 1
    let appliedMigrations = 0
    let skippedMigrations = 0

    for (const file of migrationFiles) {
      const migrationVersion = Number(
        file.slice(0, 4)
      )

      if (migrationVersion !== expectedVersion) {
        throw new Error(
          `Unexpected migration order: ${file}`
        )
      }

      expectedVersion += 1

      const fullPath = join(
        resolvedMigrationsDir,
        file
      )

      const sql = readFileSync(
        fullPath,
        "utf8"
      )
        .replace(/^\uFEFF/, "")
        .replace(/\r\n/g, "\n")

      if (!sql.trim()) {
        throw new Error(
          `Empty migration: ${file}`
        )
      }

      const checksum = createHash("sha256")
        .update(sql)
        .digest("hex")

      const existing = db.prepare(`
        SELECT
          version,
          file_name,
          checksum

        FROM schema_migrations

        WHERE version = ?
      `).get(migrationVersion)

      if (existing) {
        if (
          existing.file_name !== file ||
          existing.checksum !== checksum
        ) {
          throw new Error(
            `Applied migration changed: ${file}`
          )
        }

        skippedMigrations += 1
        logger("[SKIP]", file)

        continue
      }

      logger("[APPLY]", file)

      db.exec("BEGIN IMMEDIATE")

      try {
        db.exec(sql)

        const errors = db.prepare(
          "PRAGMA foreign_key_check"
        ).all()

        if (errors.length > 0) {
          throw new Error(
            `Foreign key errors: ${
              JSON.stringify(errors)
            }`
          )
        }

        db.prepare(`
          INSERT INTO schema_migrations (
            version,
            file_name,
            checksum,
            applied_at
          )
          VALUES (?, ?, ?, ?)
        `).run(
          migrationVersion,
          file,
          checksum,
          Date.now()
        )

        db.exec("COMMIT")

        appliedMigrations += 1
        logger("[SUCCESS]", file)

      } catch (error) {
        db.exec("ROLLBACK")

        throw error
      }
    }

    const integrity = db.prepare(
      "PRAGMA integrity_check"
    ).get()

    if (integrity.integrity_check !== "ok") {
      throw new Error(
        "Database integrity check failed"
      )
    }

    const tableCount = db.prepare(`
      SELECT COUNT(*) AS total

      FROM sqlite_schema

      WHERE type = 'table'

        AND name NOT LIKE 'sqlite_%'
    `).get()

    const viewCount = db.prepare(`
      SELECT COUNT(*) AS total

      FROM sqlite_schema

      WHERE type = 'view'
    `).get()

    const triggerCount = db.prepare(`
      SELECT COUNT(*) AS total

      FROM sqlite_schema

      WHERE type = 'trigger'
    `).get()

    logger("")
    logger("Tables:", tableCount.total)
    logger("Views:", viewCount.total)
    logger("Triggers:", triggerCount.total)
    logger("Integrity: OK")
    logger("")
    logger("Database initialization completed.")
    logger("")

    return {
      databasePath: resolvedDatabasePath,
      sqliteVersion: version.version,
      appliedMigrations,
      skippedMigrations,
      tables: tableCount.total,
      views: viewCount.total,
      triggers: triggerCount.total
    }
  } finally {
    db.close()
  }
}

if (resolve(process.argv[1] ?? "") === currentFile) {
  try {
    initializeDatabase()
  } catch (error) {
    console.error("")
    console.error("Database initialization failed.")
    console.error(error)

    process.exitCode = 1
  }
}
