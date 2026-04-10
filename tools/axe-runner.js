#!/usr/bin/env node
/**
 * axe-runner.js — run axe-core against local files or URL
 *
 * Usage:
 *   node tools/axe-runner.js --url http://localhost:3000
 *   node tools/axe-runner.js --url http://localhost:3000/checkout --level aa
 *   node tools/axe-runner.js --file ./build/index.html
 *   AXE_URL=http://localhost:3000 node tools/axe-runner.js
 *
 * Output: structured JSON + human-readable summary
 * Exit:   0 = no violations, 1 = violations found, 2 = tool error
 *
 * Install deps: npm install axe-core axe-playwright playwright
 */

'use strict'

const { execSync, spawnSync } = require('child_process')
const path = require('path')
const fs = require('fs')

// ─── Config ───────────────────────────────────────────────────────────────────

const args = process.argv.slice(2)
const getArg = (flag) => {
  const i = args.indexOf(flag)
  return i !== -1 ? args[i + 1] : null
}

const config = {
  url: getArg('--url') || process.env.AXE_URL || null,
  file: getArg('--file') || null,
  level: (getArg('--level') || 'aa').toLowerCase(),
  tags: getArg('--tags') || null,
  output: getArg('--output') || null,
  quiet: args.includes('--quiet'),
}

if (!config.url && !config.file) {
  console.error('Usage: node tools/axe-runner.js --url http://localhost:3000')
  console.error('       node tools/axe-runner.js --file ./build/index.html')
  process.exit(2)
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

const SEVERITY_MAP = {
  critical: 'Critical',
  serious:  'High',
  moderate: 'Medium',
  minor:    'Low',
}

const WCAG_MAP = {
  'wcag2a':   'WCAG 2.0 A',
  'wcag2aa':  'WCAG 2.0 AA',
  'wcag21a':  'WCAG 2.1 A',
  'wcag21aa': 'WCAG 2.1 AA',
  'wcag22aa': 'WCAG 2.2 AA',
}

function formatViolation(v) {
  const severity = SEVERITY_MAP[v.impact] || 'Medium'
  const wcagTags = v.tags.filter(t => t.startsWith('wcag') && /wcag\d/.test(t))
  const wcag = wcagTags.map(t => WCAG_MAP[t] || t).join(', ') || 'WCAG'
  const criterion = v.tags.find(t => /^\d+\.\d+\.\d+$/.test(t)) || ''

  return {
    id: v.id,
    severity,
    wcag,
    criterion,
    description: v.description,
    help: v.help,
    helpUrl: v.helpUrl,
    nodes: v.nodes.map(n => ({
      selector: n.target.join(', '),
      html: n.html.substring(0, 200),
      failureSummary: n.failureSummary,
    })),
  }
}

function printReport(violations, passes, incomplete, url) {
  if (config.quiet) return

  const line = '─'.repeat(72)
  console.log(`\n╔${'═'.repeat(72)}╗`)
  console.log(`║  axe-core Accessibility Report`.padEnd(73) + '║')
  console.log(`╚${'═'.repeat(72)}╝`)
  console.log(`  URL:        ${url}`)
  console.log(`  Level:      WCAG ${config.level.toUpperCase()}`)
  console.log(`  Violations: ${violations.length}`)
  console.log(`  Passes:     ${passes}`)
  console.log(`  Incomplete: ${incomplete} (needs manual review)`)
  console.log('')

  if (violations.length === 0) {
    console.log('  No violations found by axe-core.')
    console.log('  Note: axe covers ~35% of WCAG issues. Manual review still required.')
    return
  }

  // Group by severity
  const groups = { Critical: [], High: [], Medium: [], Low: [] }
  violations.forEach(v => {
    const formatted = formatViolation(v)
    groups[formatted.severity].push(formatted)
  })

  for (const [sev, items] of Object.entries(groups)) {
    if (items.length === 0) continue
    console.log(`\n${line}`)
    console.log(`  [${sev.toUpperCase()}] — ${items.length} issue(s)`)
    console.log(line)

    items.forEach(item => {
      console.log(`\n  ${item.criterion ? `WCAG ${item.criterion} — ` : ''}${item.id}`)
      console.log(`  ${item.description}`)
      console.log(`  Fix: ${item.help}`)
      console.log(`  Ref: ${item.helpUrl}`)

      item.nodes.slice(0, 3).forEach((node, i) => {
        console.log(`\n  Occurrence ${i + 1}: ${node.selector}`)
        if (node.html) {
          console.log(`  HTML: ${node.html}`)
        }
        if (node.failureSummary) {
          node.failureSummary.split('\n').slice(0, 4).forEach(line => {
            console.log(`  ${line}`)
          })
        }
      })

      if (item.nodes.length > 3) {
        console.log(`  ... and ${item.nodes.length - 3} more occurrences`)
      }
    })
  }

  console.log(`\n${line}`)
  console.log('  Tool coverage: ~35% of WCAG issues.')
  console.log('  Run wcag-auditor for LLM analysis of context-dependent issues.')
  console.log('')
}

// ─── Runner using axe-playwright ──────────────────────────────────────────────

async function runAxe() {
  // Try to require dependencies
  let playwright, AxeBuilder

  try {
    playwright = require('playwright')
  } catch {
    console.error('Missing: npm install playwright')
    console.error('Fallback: npx axe-cli --reporter json ' + (config.url || config.file))
    process.exit(2)
  }

  try {
    AxeBuilder = require('@axe-core/playwright').AxeBuilder
  } catch {
    // Fallback to axe-cli
    const target = config.url || `file://${path.resolve(config.file)}`
    const tags = config.tags || (config.level === 'aaa' ? 'wcag2a,wcag2aa,wcag2aaa' : 'wcag2a,wcag2aa,wcag21aa,wcag22aa')
    const result = spawnSync('npx', ['axe', target, '--tags', tags, '--reporter', 'json'], {
      encoding: 'utf8',
      timeout: 60000,
    })
    if (result.status !== 0 && !result.stdout) {
      console.error('axe-cli failed. Install: npm install -g @axe-core/cli')
      process.exit(2)
    }
    try {
      const data = JSON.parse(result.stdout)
      const violations = data.violations || []
      printReport(violations, (data.passes || []).length, (data.incomplete || []).length, target)
      if (config.output) {
        fs.writeFileSync(config.output, JSON.stringify({ violations: violations.map(formatViolation) }, null, 2))
      }
      process.exit(violations.length > 0 ? 1 : 0)
    } catch {
      console.error('Could not parse axe-cli output')
      process.exit(2)
    }
  }

  const target = config.url || `file://${path.resolve(config.file)}`
  const browser = await playwright.chromium.launch()
  const page = await browser.newPage()

  try {
    await page.goto(target, { waitUntil: 'networkidle', timeout: 30000 })

    const tags = config.tags
      ? config.tags.split(',')
      : config.level === 'aaa'
        ? ['wcag2a', 'wcag2aa', 'wcag2aaa']
        : ['wcag2a', 'wcag2aa', 'wcag21aa', 'wcag22aa']

    const axe = new AxeBuilder({ page }).withTags(tags)
    const results = await axe.analyze()

    printReport(results.violations, results.passes.length, results.incomplete.length, target)

    if (config.output) {
      const report = {
        url: target,
        level: config.level.toUpperCase(),
        date: new Date().toISOString(),
        summary: {
          violations: results.violations.length,
          passes: results.passes.length,
          incomplete: results.incomplete.length,
        },
        violations: results.violations.map(formatViolation),
        incomplete: results.incomplete.map(v => ({ id: v.id, description: v.description })),
      }
      fs.writeFileSync(config.output, JSON.stringify(report, null, 2))
      if (!config.quiet) console.log(`  Report saved: ${config.output}`)
    }

    await browser.close()
    process.exit(results.violations.length > 0 ? 1 : 0)

  } catch (err) {
    await browser.close()
    console.error('axe-runner error:', err.message)
    process.exit(2)
  }
}

runAxe()
