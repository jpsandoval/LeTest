# LeTest — Command-Line Usage

**LeTest** is a Pharo extension that generates prompts from test classes, then runs, checks, measures coverage and mutation of tests — all **headless** (no UI), invokable from the console.

This guide covers only how to invoke LeTest from the command line.

---

## Prerequisites

- **Pharo VM** (tested with 140-x64)
- A **regular Pharo image** with **LeTest installed**. LeTest doesn't ship with its own image — you need to start from a base Pharo image and install LeTest on it (e.g. via Metacello / the Pharo project catalog).
- **MuTalk** installed on that same image — a mutation-testing framework for Pharo/Smalltalk, required by the subcommands that do mutation testing (`lm`, `gm`, `bm`, `mm`).

---

## General syntax

```bash
<path-to-VM>/Pharo --headless <my-image.image> letest <subcommand> <args...>
```

- `--headless` runs Pharo without a graphical interface.
- `<my-image.image>` is your Pharo image with LeTest (and MuTalk) installed.
- `letest` is the command's **entry point**.
- `<subcommand>` tells LeTest which action to run (see table below).
- After that come the **arguments** for that action: the test class name, and (depending on the subcommand) an input `.st` file and/or an output file.

> Depending on the subcommand, the output is either written directly to the file passed as an argument, **or** printed to stdout and you need to redirect it yourself with `>`. It's worth testing each subcommand once to confirm which of the two it uses.

---

## Subcommand reference

**Prefix convention:** the letter prefix on each subcommand identifies *which test suite* it operates on — `l` = manual/original (local) tests, `g` = LLM-generated tests, `m` = minimized tests, `b` = the combined suite (manual + generated/minimized together). The suffix identifies the *action*: `r` = run, `c` = coverage, `m` = mutation score, `check` = compile check.

| Subcommand | Arguments | Output | Description |
|---|---|---|---|
| `gp` | `<Class>` | stdout / `.json` | Generates the *prompt* to ask an LLM to write tests for that class |
| `lr` | `<Class>` | `.txt` | Runs the class's **manual/original** tests |
| `lc` | `<Class>` | `.json` | Coverage of the **manual/original** tests |
| `lm` | `<Class>` | `.json` | Mutation score of the **manual/original** tests |
| `cg` | `<Class>` `<input.st>` | `.st` | Cleans a generated test: removes test methods that fail to compile or fail when run |
| `gcheck` | `<Class>` `<input>` | `.txt` | Checks whether a generated test compiles/parses correctly |
| `gr` | `<Class>` `<input>` | `.txt` | Runs the **generated** tests |
| `gc` | `<Class>` `<input>` | `.json` | Coverage of the **generated** tests |
| `gm` | `<Class>` `<input>` | `.json` | Mutation score of the **generated** tests |
| `bc` | `<Class>` `<input>` | `.json` | Coverage of the **combined** suite (manual + generated/minimized tests together) |
| `bm` | `<Class>` `<input>` | `.json` | Mutation score of the **combined** suite (manual + generated/minimized tests together) |
| `mg` | `<Class>` `<input>` | `.st` | Minimizes a (cleaned) test: keeps the smallest set of test methods that preserves coverage and mutation score |
| `mcheck` | `<Class>` `<reduced>` | `.txt` | Checks whether a reduced test compiles/parses |
| `mr` | `<Class>` `<reduced>` | `.txt` | Runs the **minimized** tests |
| `mc` | `<Class>` `<reduced>` | `.json` | Coverage of the **minimized** tests |
| `mm` | `<Class>` `<reduced>` | `.json` | Mutation score of the **minimized** tests |

---

## Examples

**Generate the prompt for a class:**
```bash
Pharo --headless my-image.image letest gp AIDinic > AIDinic.json
```

**Run a class's original tests:**
```bash
Pharo --headless my-image.image letest lr AIDFS "results/AIDFS.txt"
```

**Run an externally generated test (e.g. from an LLM) and save the result:**
```bash
Pharo --headless my-image.image letest gr AIDFS "tests/AIDFSTest.st" "results/AIDFS.txt"
```

- `gr` → the "run" subcommand for a generated test
- `AIDFS` → the class under test
- `"tests/AIDFSTest.st"` → the file with the test to run
- `"results/AIDFS.txt"` → the output file with the run result

**Measure coverage of a reduced test:**
```bash
Pharo --headless my-image.image letest mc AIAstar "reduced/AIAstarTest.st" "results/AIAstar.json"
```

---

## Input files: `.st` chunk files

Files ending in `.st` are Pharo **chunk-format** exports — a test class fileout, ready to be `fileIn`'d into an image. They start with `"VERSION:1.0"` and contain one `!`-delimited chunk per method:

```smalltalk
"VERSION:1.0"
TestCase subclass: #LLMGeneratedAIBellmanFordTest
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'AI-Algorithms-Graph-Tests'!

!LLMGeneratedAIBellmanFordTest methodsFor: 'tests'!
testNodeClassReturnsAIPathDistanceNode
	self assert: AIBellmanFord nodeClass equals: AIPathDistanceNode
!
```

These are the files you pass as `<input>` to `cg`, `gcheck`, `gr`, `gc`, `gm`, `bc`, `bm`, and (once reduced by `mg`) to `mcheck`, `mr`, `mc`, `mm`.

A simpler example, for a matrix class (`AIColumnMatrix.st`). Note this variant includes a `stamp:` (timestamp) and `prior:` in each method header — this is what a real Pharo fileOut looks like, as opposed to the more minimal format an LLM might generate directly:

```smalltalk
"VERSION:1.0"!
TestCase subclass: #LLMGeneratedAIColumnMatrixTest
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'AI-MooseLinearAlgebra-Tests'!
LLMGeneratedAIColumnMatrixTest class
	instanceVariableNames: ''!

!LLMGeneratedAIColumnMatrixTest methodsFor: 'tests' stamp: '2026-07-15T21:59:37.067538-04:00' prior: 0!
testAtAndPut
	| matrix cols |
	matrix := AIColumnMatrix new.
	cols := Array with: (AIArrayVector withAll: #(1 2)) with: (AIArrayVector withAll: #(3 4)).
	matrix columns: cols.
	matrix at: 2 and: 1 put: 99.
	self assert: (matrix at: 2 and: 1) equals: 99! !

!LLMGeneratedAIColumnMatrixTest methodsFor: 'tests' stamp: '2026-07-15T21:59:37.067867-04:00' prior: 0!
testCheckInvariantInvalidCollection
	| matrix |
	matrix := AIColumnMatrix new.
	matrix columns: 42.
	self deny: matrix checkInvariant! !
```

Both variants are valid `.st` chunk files LeTest can consume — what matters is the `"VERSION:1.0"` header and the `!`-delimited chunks, not whether each method carries a `stamp:`/`prior:`.

---

## `cg` and `mg`: `.st` → `.st` transformations

Unlike the other subcommands, `cg` and `mg` don't produce a report — they produce a **new `.st` file**, a filtered/reduced version of the input test class:

- **`cg` (clean):** takes the LLM-generated `.st` and writes a new `.st` with the same test class, but **without** the test methods that fail to compile or fail when run. This is the file you should use as input for `gc`, `gm`, `bc`, `bm`, and `mg` — measuring coverage/mutation on a broken test class would give misleading numbers.
- **`mg` (minimize):** takes the cleaned `.st` and writes a new, smaller `.st` that keeps only the minimal subset of test methods needed to **preserve the original coverage and mutation score**. Useful to get a lean test suite without redundant tests. This reduced `.st` is what you then feed into `mcheck`, `mr`, `mc`, `mm`.

```
input.st  --cg-->  cleaned.st  --mg-->  reduced.st
          (drop broken tests)  (drop redundant tests)
```

> **Order matters.** Always run `cg` on a freshly generated `.st` before measuring anything (`gcheck`, `gr`, `gc`, `gm`, `bc`, `bm`) — a test file that still has broken methods will give you misleading coverage/mutation numbers, or `gcheck`/`gr` errors that are really just noise from methods that were never going to be counted. Only run `mg` on an already-cleaned `.st`.

---

## Output examples

### `gp` — generated prompt (JSON)

`gp` prints a JSON object with two top-level keys: `values` (the template variables used to build the prompt — target class name, polymorphism info, related methods, an example test, and the class's source code) and `prompt` (the final prompt text sent to the LLM):

```json
{
  "values": {
    "$NAME": "AIDinic",
    "$POLYMORPHISM": "Use the following polymorphic relationships of classes present in the project...",
    "$METHODS": "Here are some information about other methods and classes used by the class under test...",
    "$TEST_SAMPLE": "\"VERSION:1.0\"!\rTestCase subclass: #LLMGeneratedStackTest ...",
    "$CODE": "\rAIGraphAlgorithm << #AIDinic\r\tslots: { #adjList . #queue . #start . #sink } ..."
  },
  "prompt": "Generate unit tests in Pharo for AIDinic to achieve 100% line coverage for this class.\rDo not use setUp and tearDown methods.\r..."
}
```

### `lc` / `gc` / `mc` / `bc` — coverage (JSON)

Coverage subcommands print a JSON object with the overall coverage percentage, the list of covered/not-covered methods, and the list of covered/not-covered AST nodes:

```json
{
  "coverage": 84.21052631578948,
  "methods": [
    "AIAstar>>end:",
    "AIAstar>>nodeClass",
    "AIAstar>>start:",
    "AIAstar>>runFrom:to:"
  ],
  "notCoveredMethods": [
    "AIAstar>>newPriorityQueue",
    "AIAstar>>end",
    "AIAstar>>removeMostPromisingPair:"
  ],
  "nodes": [
    "OCSequenceNode(current outgoingEdges do: [ :edge | ... ])"
  ],
  "notCoveredNodes": [
    "OCSequenceNode(^ self end pathDistance)",
    "OCSequenceNode(^ start)"
  ]
}
```

### `lm` / `gm` / `mm` / `bm` — mutation score (JSON)

Mutation subcommands print a JSON object with the overall `mutationScore` (percentage of mutants killed), plus four lists of mutant descriptions: `allMutants` (every mutant MuTalk generated), `killedMutants` (mutants a test caught — i.e. made a test fail), `aliveMutants` (mutants that survived — no test caught them, meaning a coverage/test gap), and `terminatedMutants` (mutants discarded for other reasons, e.g. timeout or equivalent mutants):

```json
{
  "mutationScore": 43,
  "allMutants": [
    "Change a message send with #yourself in AIColumnMatrix>>#at:and:put:",
    "Replace #and: receiver with true in AIColumnMatrix>>#checkInvariant",
    "Remove ^ in AIColumnMatrix>>#columns"
  ],
  "aliveMutants": [
    "Replace #and: receiver with true in AIColumnMatrix>>#checkInvariant",
    "Remove ^ in AIColumnMatrix>>#columns"
  ],
  "terminatedMutants": [],
  "killedMutants": [
    "Change a message send with #yourself in AIColumnMatrix>>#at:and:put:",
    "Replace #ifTrue:ifFalse: receiver with true in AIColumnMatrix>>#rowSize"
  ]
}
```

A low `mutationScore` with many `aliveMutants` concentrated in one method (here, most survivors are in `#checkInvariant`) points to a specific method whose test coverage isn't actually exercising its logic — even if line/branch coverage looks fine.

> **Run `cg` before `gm`/`bm`.** If the input `.st` still has test methods that fail to compile or fail to run, those methods can't kill any mutants — they just inflate `aliveMutants` and understate the real mutation score. Always clean the generated test with `cg` first, then run `gc`/`gm`/`bc`/`bm` on the cleaned file.

### `lr` / `gr` / `mr` — test run (text)

A successful run reports how many tests ran, passed, and failed:

```
43 ran, 43 passed, 0 skipped, 0 expected failures, 0 failures, 0 errors, 0 passed unexpected
an OrderedCollection()
```

### `gcheck` / `mcheck` — compile check (text)

When a generated test has syntax or semantic errors, `gcheck`/`mcheck` reports each compile error (syntax errors, undeclared variables, etc.) followed by an `Error:` line per test method that couldn't run because the class failed to compile:

```
Compiled Error: OCCodeError:OCSyntaxErrorNotice LLMGeneratedAIDFSTest>>#testResetValuesClearsPreviousNode 79:Variable or expression expected->...
Compiled Error: OCCodeError:OCUndeclaredVariableNotice LLMGeneratedAIDFSTest>>#testResetValuesClearsPreviousNode 81:Undeclared variable named firstNode in testResetValuesClearsPreviousNode->firstNode
Error: testStartSetsStartNode
Error: testRunFromStartModelToEndModelWithBranching
...
```

This is a strong signal that the LLM-generated `.st` file has malformed Smalltalk syntax (e.g. a missing `:=`, an undeclared temp variable) — worth checking before running coverage/mutation on it, since those will fail too.

---

## Notes

- Each run can leave the image in a "dirty" state (loaded classes, hung processes). If you're doing many runs in a row, it's recommended to work on a **temporary copy** of your image and discard/recreate it between runs, rather than always reusing the same one.
- If you parallelize runs, don't share a single image across simultaneous processes — each process needs its own copy of `.image`/`.changes`/`.sources`.
- Some subcommands (`gcheck`, `gr`, `gc`, `gm`, `bc`, `bm`, `mcheck`, `mr`, `mc`, `mm`) expect an externally generated test as input; if that file is missing or empty, the command may fail — validate that the input `.st` has content before invoking LeTest.
- If `gcheck`/`mcheck` reports compile errors, the corresponding `gr`/`gc`/`gm`/`mr`/`mc`/`mm` runs for that same test file will likely fail or report 0 coverage — fix the generated `.st` first.
