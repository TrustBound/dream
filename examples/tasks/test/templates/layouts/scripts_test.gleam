//// Rendering contracts for templates/layouts/scripts.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/scripts.{render, render_tree}

const expected =
  "<script src=\"https://unpkg.com/htmx.org@2.0.3\"></script>\n<script src=\"https://unpkg.com/lucide@latest\"></script>\n<script>lucide.createIcons();</script>\n<script>\n// A DELETE answers 204 No Content. htmx 2 does not swap a 204 answer by\n// default, so the Delete buttons swap in its empty body here, which removes\n// the article.\nhtmx.config.responseHandling = [{code: '204', swap: true}].concat(\n  htmx.config.responseHandling.filter(rule => rule.code !== '204')\n);\n\ndocument.addEventListener('keydown', function(e) {\n  const isTyping = ['INPUT', 'TEXTAREA'].includes(e.target.tagName);\n  const isTitleInput = e.target.matches('input[name=\"title\"]');\n  \n  if ((e.metaKey && e.key === 'n') || (e.key === 'n' && !isTyping)) {\n    e.preventDefault();\n    insertNewTask();\n  }\n  \n  if (e.key === 'Escape' && isTyping) {\n    closeEditor();\n  }\n  \n  // Enter in title input saves, closes editor, and creates new task\n  if (e.key === 'Enter' && isTitleInput) {\n    e.preventDefault();\n    \n    const editor = e.target.closest('article');\n    const taskId = editor.id.replace('task-', '');\n    const value = e.target.value;\n    \n    if (taskId && taskId !== '0') {\n      // Manually save the title with correct field name\n      const values = { field: 'title' };\n      values['title'] = value;\n      \n      // htmx 2 rejects an ajax call that has neither a source nor a target\n      htmx.ajax('POST', '/tasks/' + taskId + '/update-field', {\n        source: editor,\n        values: values,\n        swap: 'none'\n      }).then(() => {\n        // Once saved, insert new task (which closes this one)\n        insertNewTask();\n      });\n    } else {\n      insertNewTask();\n    }\n  }\n});\n\nfunction closeAllEditors() {\n  const editors = document.querySelectorAll('article:has(input[name=\"title\"])');\n  const promises = [];\n  \n  editors.forEach(editor => {\n    const taskId = editor.id.replace('task-', '');\n    if (taskId && taskId !== '0') {\n      promises.push(htmx.ajax('GET', '/tasks/' + taskId + '.htmx', {\n        target: '#' + editor.id,\n        swap: 'outerHTML'\n      }));\n    } else {\n      editor.remove();\n    }\n  });\n  \n  return Promise.all(promises);\n}\n\nfunction insertNewTask() {\n  // Close any open editors first\n  closeAllEditors().then(() => {\n    const selected = document.querySelector('article[data-selected]');\n    const target = selected || document.querySelector('#task-list');\n    \n    // Detect if we're on a project page and get project_id\n    const urlMatch = window.location.pathname.match(/\\/projects\\/(\\d+)/);\n    const projectId = urlMatch ? urlMatch[1] : null;\n    const url = projectId ? '/tasks/new-inline?project_id=' + projectId : '/tasks/new-inline';\n    \n    htmx.ajax('GET', url, {\n      target: selected ? '#' + selected.id : '#task-list',\n      swap: selected ? 'afterend' : 'afterbegin'\n    });\n  });\n}\n\nfunction closeEditor() {\n  const editor = document.querySelector('article:has(input[name=\"title\"])');\n  if (editor) {\n    const taskId = editor.id.replace('task-', '');\n    htmx.ajax('GET', '/tasks/' + taskId + '.htmx', {\n      target: '#' + editor.id,\n      swap: 'outerHTML'\n    });\n  }\n}\n\ndocument.addEventListener('click', function(e) {\n  const article = e.target.closest('article');\n  if (article && !e.target.matches('button, a, input[type=\"checkbox\"], input, textarea')) {\n    document.querySelectorAll('article[data-selected]').forEach(el => {\n      el.removeAttribute('data-selected');\n    });\n    article.setAttribute('data-selected', 'true');\n  }\n});\n\n// Handle double-click to edit (called from onclick in template)\nfunction closeAllEditorsBeforeEdit(event, element) {\n  // Only intercept double-clicks\n  if (event.detail === 2) {\n    event.stopPropagation();\n    event.preventDefault();\n    \n    // Close all editors first\n    closeAllEditors().then(() => {\n      const taskId = element.id.replace('task-', '');\n      htmx.ajax('GET', '/tasks/' + taskId + '/edit', {\n        target: '#' + element.id,\n        swap: 'outerHTML'\n      });\n    });\n  }\n}\n</script>"

pub fn tests() -> TestSuite {
  describe("templates/layouts/scripts", [
    it("renders the scripts as text with its supplied values", fn() {
      // Act
      let html = render()

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/scripts")
    }),
    it("renders the scripts as a tree with its supplied values", fn() {
      // Act
      let html = render_tree() |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/scripts")
    }),
  ])
}
