import { DatabaseSync } from "node:sqlite"

import {
  randomUUID,
  createHash
} from "node:crypto"

import { fileURLToPath } from "node:url"
import {
  mkdtempSync,
  rmSync
} from "node:fs"
import { tmpdir } from "node:os"
import {
  dirname,
  join,
  resolve,
  sep
} from "node:path"
import assert from "node:assert/strict"
import { initializeDatabase } from "./init-db.mjs"

const currentFile = fileURLToPath(import.meta.url)
const projectRoot = dirname(dirname(currentFile))
const migrationsDir = join(projectRoot, "database", "migrations")
const developmentDatabasePath = resolve(
  projectRoot,
  "dev-data",
  "database",
  "edu-question-bank.sqlite"
)

export function runQuestionTests(databasePath) {
  const resolvedDatabasePath = resolve(databasePath)

  if (
    resolvedDatabasePath.toLowerCase() ===
    developmentDatabasePath.toLowerCase()
  ) {
    throw new Error("Question tests cannot use the development database")
  }

  const db = new DatabaseSync(resolvedDatabasePath)

  try {
    db.exec(`
      PRAGMA foreign_keys = ON;
      PRAGMA busy_timeout = 5000;
    `)

    const now = Date.now()

    function run(sql, ...params) {
      return db.prepare(sql).run(...params)
    }

    function get(sql, ...params) {
      return db.prepare(sql).get(...params)
    }

    function addBase(table, code, name, extra = {}) {
      const row = {
        id: randomUUID(),
        code,
        name,
        created_at: now,
        updated_at: now,
        ...extra
      }

      const keys = Object.keys(row)

      const placeholders = keys
        .map(() => "?")
        .join(",")

      run(
        `INSERT INTO ${table}
         (${keys.join(",")})
         VALUES (${placeholders})`,
        ...Object.values(row)
      )

      return row.id
    }

    function math(latex) {
      return {
        type: "mathBlock",
        latex
      }
    }

    function paragraph(text) {
      return {
        type: "paragraph",
        content: [
          {
            type: "text",
            text
          }
        ]
      }
    }

    db.exec("BEGIN IMMEDIATE")

    const suffix = randomUUID()
      .slice(0, 8)
      .toUpperCase()

    const stageId = addBase(
      "education_stages",
      `TEST_JUNIOR_${suffix}`,
      "初中（测试）"
    )

    const subjectId = addBase(
      "subjects",
      `TEST_MATH_${suffix}`,
      "数学（测试）"
    )

    run(`
      INSERT INTO stage_subjects (
        stage_id,
        subject_id,
        created_at,
        updated_at
      )
      VALUES (?, ?, ?, ?)
    `, stageId, subjectId, now, now)

    const gradeId = addBase(
      "grades",
      "G09",
      "九年级",
      {
        stage_id: stageId
      }
    )

    const editionId = addBase(
      "textbook_editions",
      `TEST_EDITION_${suffix}`,
      "示例教材版本"
    )

    const volumeId = addBase(
      "textbook_volumes",
      `TEST_VOLUME_${suffix}`,
      "上册（测试）"
    )

    const textbookId = addBase(
      "textbooks",
      `TEST_BOOK_${suffix}`,
      "九年级数学上册（测试）",
      {
        stage_id: stageId,
        subject_id: subjectId,
        grade_id: gradeId,
        edition_id: editionId,
        volume_id: volumeId
      }
    )

    const chapterId = addBase(
      "chapters",
      "CH22",
      "二次函数",
      {
        subject_id: subjectId,
        textbook_id: textbookId
      }
    )

    const pointId = addBase(
      "knowledge_points",
      "QUADRATIC_FUNCTION",
      "二次函数的图象和性质",
      {
        subject_id: subjectId
      }
    )

    function getAnswerType(code, name) {
      const existing = get(`
        SELECT id
        FROM answer_types
        WHERE code = ?
      `, code)

      if (existing) {
        return existing.id
      }

      return addBase(
        "answer_types",
        code,
        name
      )
    }

    const answerTypeId = getAnswerType(
      "COMPOSITE",
      "组合题"
    )

    getAnswerType(
      "WRITTEN",
      "主观作答"
    )

    const questionId = randomUUID()

    const questionNo = `TEST-${suffix}`

    const document = {
      schemaVersion: 1,

      root: {
        id: "root",

        answerType: "COMPOSITE",

        scoreUnits: 1000,

        stem: [
          paragraph("已知二次函数："),
          math("y=x^2-4x+3")
        ],

        options: [],
        blanks: [],
        answers: [],
        solutions: []
      },

      subQuestions: [
        {
          id: "sub-1",

          answerType: "WRITTEN",

          scoreUnits: 400,

          stem: [
            paragraph("求该函数图象的顶点坐标。")
          ],

          options: [],
          blanks: [],

          answers: [
            {
              id: "answer-1",
              kind: "written",
              content: [
                math("(2,-1)")
              ]
            }
          ],

          solutions: [
            {
              id: "solution-1",
              title: "配方法",

              steps: [
                math("y=(x-2)^2-1"),
                paragraph("所以顶点坐标为："),
                math("(2,-1)")
              ]
            }
          ]
        },

        {
          id: "sub-2",

          answerType: "WRITTEN",

          scoreUnits: 600,

          stem: [
            paragraph("求该函数图象与x轴的交点坐标。")
          ],

          options: [],
          blanks: [],

          answers: [
            {
              id: "answer-2",

              kind: "written",

              content: [
                math("(1,0),\\quad(3,0)")
              ]
            }
          ],

          solutions: [
            {
              id: "solution-2",

              title: "因式分解法",

              steps: [
                math("x^2-4x+3=0"),
                math("(x-1)(x-3)=0"),
                math("x_1=1,\\quad x_2=3")
              ]
            }
          ]
        }
      ]
    }

    const totalScore = document.subQuestions
      .reduce(
        (sum, item) => sum + item.scoreUnits,
        0
      )

    assert.equal(
      totalScore,
      document.root.scoreUnits
    )

    run(`
      INSERT INTO questions (
        id,
        question_no,
        current_version_no,
        created_at,
        updated_at
      )
      VALUES (?, ?, 1, ?, ?)
    `, questionId, questionNo, now, now)

    function saveVersion(
      versionNo,
      content,
      note,
      restoredFrom = null
    ) {
      const versionId = randomUUID()

      const contentJson = JSON.stringify(content)

      const hash = createHash("sha256")
        .update(contentJson)
        .digest("hex")

      const snapshot = JSON.stringify({
        subject: {
          id: subjectId,
          name: "数学（测试）"
        },

        primaryChapter: {
          id: chapterId,
          name: "二次函数"
        },

        knowledgePoints: [
          {
            id: pointId,
            name: "二次函数的图象和性质"
          }
        ]
      })

      run(`
        INSERT INTO question_versions (
          id,
          question_id,
          version_no,
          subject_id,
          primary_chapter_id,
          answer_type_id,
          score_units,
          schema_version,
          content_json,
          classification_snapshot_json,
          content_hash,
          revision_note,
          restored_from_version_no,
          created_at
        )
        VALUES (
          ?, ?, ?, ?, ?, ?, ?,
          ?, ?, ?, ?, ?, ?, ?
        )
      `,
        versionId,
        questionId,
        versionNo,
        subjectId,
        chapterId,
        answerTypeId,
        content.root.scoreUnits,
        content.schemaVersion,
        contentJson,
        snapshot,
        hash,
        note,
        restoredFrom,
        Date.now()
      )

      run(`
        INSERT INTO question_version_knowledge_points (
          version_id,
          knowledge_point_id,
          subject_id
        )
        VALUES (?, ?, ?)
      `, versionId, pointId, subjectId)

      run(`
        UPDATE questions

        SET current_version_no = ?,
            updated_at = ?

        WHERE id = ?
      `, versionNo, Date.now(), questionId)

      return versionId
    }

    const firstVersionId = saveVersion(
      1,
      document,
      "初始录入"
    )

    const documentV2 = structuredClone(document)

    documentV2.subQuestions[0].solutions.push({
      id: "solution-3",

      title: "顶点公式法",

      steps: [
        math("x=-\\frac{b}{2a}=2"),
        math("y=2^2-4\\times2+3=-1"),
        math("(2,-1)")
      ]
    })

    saveVersion(
      2,
      documentV2,
      "增加顶点公式法"
    )

    const original = get(`
      SELECT content_json

      FROM question_versions

      WHERE id = ?
    `, firstVersionId)

    saveVersion(
      3,
      JSON.parse(original.content_json),
      "从V1恢复",
      1
    )

    const versionCount = get(`
      SELECT COUNT(*) AS total

      FROM question_versions

      WHERE question_id = ?
    `, questionId)

    assert.equal(
      versionCount.total,
      3
    )

    const currentVersion = get(`
      SELECT *

      FROM current_questions

      WHERE question_id = ?
    `, questionId)

    assert.equal(
      currentVersion.current_version_no,
      3
    )

    assert.equal(
      currentVersion.score_units,
      1000
    )

    assert.equal(
      currentVersion.content_json,
      original.content_json
    )

    // 正式版本不可直接修改

    assert.throws(
      () => run(`
        UPDATE question_versions

        SET revision_note = '直接覆盖历史版本'

        WHERE id = ?
      `, firstVersionId),

      /question_version_is_immutable/
    )

    // 主章节不能作为关联章节重复加入

    assert.throws(
      () => run(`
        INSERT INTO question_version_chapters (
          version_id,
          chapter_id,
          subject_id
        )
        VALUES (?, ?, ?)
      `, firstVersionId, chapterId, subjectId),

      /primary_chapter_duplicated/
    )

    // 测试收藏

    run(`
      INSERT INTO question_user_states (
        question_id,
        is_favorite,
        updated_at
      )
      VALUES (?, 1, ?)
    `, questionId, Date.now())

    assert.equal(
      get(`
        SELECT is_favorite
        FROM current_questions
        WHERE question_id = ?
      `, questionId).is_favorite,

      1
    )

    // 进入回收站

    run(`
      UPDATE questions

      SET deleted_at = ?,
          deletion_reason = '回收站测试'

      WHERE id = ?
    `, Date.now(), questionId)

    assert.equal(
      get(`
        SELECT COUNT(*) AS total
        FROM current_questions
        WHERE question_id = ?
      `, questionId).total,

      0
    )

    // 恢复回收站题目

    run(`
      UPDATE questions

      SET deleted_at = NULL,
          deletion_reason = NULL,
          updated_at = ?

      WHERE id = ?
    `, Date.now(), questionId)

    assert.equal(
      get(`
        SELECT COUNT(*) AS total
        FROM current_questions
        WHERE question_id = ?
      `, questionId).total,

      1
    )

    // 锁定V1

    run(`
      INSERT INTO question_version_controls (
        version_id,
        is_locked,
        lock_note,
        updated_at
      )
      VALUES (?, 1, ?, ?)
    `,
      firstVersionId,
      "保留初始版本",
      Date.now()
    )

    assert.throws(
      () => run(`
        DELETE FROM question_versions
        WHERE id = ?
      `, firstVersionId),

      /question_version_is_locked/
    )

    const foreignKeyErrors = db.prepare(
      "PRAGMA foreign_key_check"
    ).all()

    assert.equal(
      foreignKeyErrors.length,
      0
    )

    assert.equal(
      get(
        "PRAGMA integrity_check"
      ).integrity_check,

      "ok"
    )

    db.exec("ROLLBACK")

    console.log("")
    console.log("====================================")
    console.log("EduQuestionBank Question Test")
    console.log("====================================")

    console.log("Question No:", questionNo)
    console.log("Question:", "二次函数综合题")
    console.log("Score:", "10分")
    console.log("SubQuestions:", 2)
    console.log("Versions:", 3)

    console.log("[PASS] Save question")
    console.log("[PASS] Multiple solutions")
    console.log("[PASS] Restore version")
    console.log("[PASS] Immutable version")
    console.log("[PASS] Chapter validation")
    console.log("[PASS] Favorite")
    console.log("[PASS] Recycle bin")
    console.log("[PASS] Locked version")
    console.log("[PASS] Foreign keys")
    console.log("[PASS] Integrity check")

    console.log("Test data rolled back.")

    console.log("")

  } catch (error) {
    if (db.isTransaction) {
      try {
        db.exec("ROLLBACK")
      } catch (rollbackError) {
        throw new AggregateError(
          [error, rollbackError],
          "Question test failed and its transaction could not be rolled back"
        )
      }
    }

    throw error

  } finally {
    db.close()
  }
}

export function runIsolatedQuestionTest({
  runTest = runQuestionTests
} = {}) {
  const temporaryDirectory = mkdtempSync(
    join(tmpdir(), "eqb-question-test-")
  )
  const databasePath = resolve(
    temporaryDirectory,
    "edu-question-bank.sqlite"
  )
  const temporaryRoot = resolve(tmpdir()) + sep

  if (
    !databasePath.toLowerCase().startsWith(
      temporaryRoot.toLowerCase()
    ) ||
    databasePath.toLowerCase() === developmentDatabasePath.toLowerCase()
  ) {
    rmSync(temporaryDirectory, { recursive: true, force: true })
    throw new Error("Temporary database path is not isolated")
  }

  try {
    initializeDatabase({
      databasePath,
      migrationsDir,
      logger: () => {}
    })
    runTest(databasePath)
  } finally {
    rmSync(temporaryDirectory, { recursive: true, force: true })
  }
}

if (resolve(process.argv[1] ?? "") === currentFile) {
  try {
    if (process.argv.includes("--keep")) {
      throw new Error(
        "--keep is unsupported; the temporary test database is always removed"
      )
    }

    runIsolatedQuestionTest()
  } catch (error) {
    console.error(error)
    process.exitCode = 1
  }
}

