import assert from "node:assert/strict"
import { readdirSync } from "node:fs"
import { tmpdir } from "node:os"
import { test } from "node:test"

import { runIsolatedQuestionTest } from "../../scripts/test-question.mjs"

function questionTestDirectories() {
  return readdirSync(tmpdir(), { withFileTypes: true })
    .filter(entry =>
      entry.isDirectory() &&
      entry.name.startsWith("eqb-question-test-")
    )
    .map(entry => entry.name)
    .sort()
}

test("原有题目工作流断言在隔离数据库中通过并清理数据库", () => {
  const before = questionTestDirectories()

  runIsolatedQuestionTest()

  assert.deepEqual(questionTestDirectories(), before)
})

test("题目测试失败时也清理临时数据库", () => {
  const before = questionTestDirectories()
  const expectedError = new Error("injected question-test failure")

  assert.throws(
    () => runIsolatedQuestionTest({
      runTest() {
        throw expectedError
      }
    }),
    error => error === expectedError
  )

  assert.deepEqual(questionTestDirectories(), before)
})
