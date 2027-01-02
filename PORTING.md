# Blood Anything evaluation

**Decision, rechecked 2027-01-02 UTC:** borrow the comparison method, but do not adopt [Blood Anything](https://github.com/vincentkoc/blood-anything) for the current guide baseline. The latest published converter, 0.3.0, does not list Blood 0.0.30. Reopen this decision when a published converter release lists the guide's active compiler. Recheck native parity, total time and cost including the bridge, and rollback before replacing a caller. Until then, keep the verifier optional and do not downgrade a project.

The independent project drafts selected functions from Python, JavaScript, TypeScript, Ruby, Go and Rust. Its [conversion rules](https://github.com/vincentkoc/blood-anything/blob/v0.1.4/docs/conversion.md) describe a subset, not whole-language equivalence. Its native comparison is not a WebAssembly test.

## What shipped

- **Checked December 30, 2026.** The [0.3.0 release](https://github.com/vincentkoc/blood-anything/releases/tag/v0.3.0) and npm package are available. The [tagged installation guide](https://github.com/vincentkoc/blood-anything/blob/8119453d9958005fea70ecec985a385c58dfc80b/docs/install.md#install-a-compiler-for-the-node-cli) lists Node 24+ and Blood 0.0.19, 0.0.20, 0.0.21, 0.0.22 or 0.0.25 on PATH. It does not list Blood 0.0.28. This is a documented limit, not a new native test. Do not downgrade an existing project to run the converter.
- npm `@vincentkoc/blood-anything@0.1.3` requires Node 24+. The [published revision](https://github.com/vincentkoc/blood-anything/blob/65f6bd9a4d32838d967d7bcecc0e0450b42da6c4/cli/toolchain/release.mjs) lists Blood 0.0.19 and 0.0.20.
- The [GitHub 0.1.4 preview](https://github.com/vincentkoc/blood-anything/releases/tag/v0.1.4) adds 0.0.21 and 0.0.22 on PATH. Its [built-in installer](https://github.com/vincentkoc/blood-anything/blob/v0.1.4/cli/toolchain/release.mjs) still pins 0.0.19. Neither list includes 0.0.23. This is a support gap, not a measured compiler failure.

## Planner test

On Linux with Node 26.15.1, installed npm 0.1.3 in scratch with lifecycle scripts disabled. Ran `blood-anything plan .` against synthetic files mounted read-only in a network-isolated sandbox with an empty home. The command exited successfully.

| Input | Result | Meaning |
| --- | --- | --- |
| JavaScript shipping rule, untyped subtotal and membership | `needs_types` | Supply a contract or cases. |
| TypeScript equivalent with number, boolean and number return | `automatic` | A draft is possible, not verified. |
| Zero-argument JavaScript clock function | `outside_contract` | Unsupported parameters. This does not establish that the planner detects time dependence. |

The shipping rule returns zero for members or subtotals of at least 5000 cents, otherwise 795. The planner run did not compile or compare a native port.

## Native trial

**Executed 2026-12-26 UTC and replayed 2026-12-30 JST.** The [GitHub preview](https://github.com/vincentkoc/blood-anything/releases/tag/v0.1.4) accepted Blood 0.0.22 on PATH. Its offline `doctor --language javascript --build` passed one native smoke test and two native calls. The [replay](examples/porting/README.md) compared hand-written Blood ports against trusted JavaScript inputs on Arch Linux x86-64. No converter skill or compiler was installed into the project.

| Fixture | Known-good gate | Deliberate error | Repaired gate |
| --- | --- | --- | --- |
| Shipping at 4999, 5000 and 5001 cents, with and without membership | 106/106 | Strict `>` built and ran. At `[5000,false]`, JavaScript returned 0 and Blood returned 795. All other recorded calls matched. | 106/106 |
| Independent locker fee with four-hour rounding and exact tier names | 112/112 | Rounding down built and ran. The first mismatch was `[1,"standard"]`, expected 180, observed 0. | 112/112 |

Keep the verifier optional. It caught both planted errors in this sample. The trial did not test automatic translation, other source languages, WebAssembly, application behavior or performance, and does not establish equivalence. No callers changed.

## Before adoption

Follow the [verifier guide](https://github.com/vincentkoc/blood-anything/blob/v0.1.4/docs/verifier.md) on trusted synthetic inputs in isolation. Execution modes run code without providing a sandbox. Keep recordings private.

1. Pin a compatible pair and record the exact artifacts. Do not downgrade the project's compiler to suit a converter.
2. Compare a known-good port at 4999, 5000 and 5001 cents for both membership states. Change `>=` to `>` and require a mismatch at 5000 for a nonmember: expected 0, observed 795. A build failure does not count.
3. Run an independent fixture outside the public demo. Declare integer range, rounding, error and text semantics first. Save both results, shrink any mismatch and test the repair. Measure end-to-end cost including the bridge before considering a caller change. Keep a rollback path.
