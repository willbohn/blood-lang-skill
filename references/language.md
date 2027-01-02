# Diagnose Blood language errors

[Replay the ten pairs](https://github.com/willbohn/blood-lang-skill/tree/main/examples/language) with the [Blood 0.0.30 toolchain](toolchain.md). Start with the working `main.blood`. Each row below changes one rule, then restores the original. These are local exercises, not a run of the entire upstream site.

## Read the first refusal

**Documented at [the release](https://github.com/anomalyco/blood/tree/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a).** Check [syntax and patterns](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/language.md#L3-L25) before changing types. In `increment(n: u8)`, the colon separates the parameter from its type. In `same<T: Eq>`, the [trait bound](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/language.md#L40-L41) lets the body use `==` for any admitted `T`. Passing only comparable values in tests does not prove that an unconstrained body is valid. For `Option<u8>`, `.Some(v)` binds the payload. A separate `.None` arm makes `flag` exhaustive.

## Distinguish a move from a live loan

A plain `s: str` parameter borrows for reading. `move s: str` takes ownership. After `take(move name)`, reading `name` again gives `use_after_move` unless you reinitialize it. Save the length before the transfer if that is all you need.

A `view str` borrows storage. Trace every possible origin through the return expression and any later aliases. A move can invalidate a reader even when the program never reads the owner's name again. For `live_view`, look for the last read through **any** holder. Keep all possible owners alive until then. A number computed from the view does not borrow the string.

**Source-inspected.** The release's [longer](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/site/examples.blood#L51-L58) can lend either argument. The [ownership guide](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/ownership.md#L3-L28) documents the last-use rule. In our `measure`, moving even one candidate before `chosen.len()` fails. After that read, both moves succeed in the same block. The tests make each side win once.

**Executed separately on 0.0.23.** In `measure`, insert `let alias = chosen` after line 48 and read `alias.len()` instead of `chosen.len()`. Moving `left` immediately before that read gave `live_view` at 50:23 (`blood check`, exit 1). Restoring the read before the move passed check and all three fresh tests.

In 0.0.24, reading an element can lend a view. If a replacement record keeps owning fields from the old element, clone it before writing back to the same slot. See the [Bloodshot refusal and repair](bloodshot.md). For a writable vector slice use `view_of_mut()` rather than writing through a returned read-only view.

**Documented in [0.0.30](https://github.com/anomalyco/blood/releases/download/v0.0.30/UPGRADE.md).** Do not rebind a lent local while an inline slot borrow derived from it is still live, including across sibling call arguments. Finish the read before rebinding, bind the replacement to a fresh local, or clone the borrowed value if it must outlive the rebind. A `view buf<T>` from that lent local cannot escape by return or storage. These cases are not additional pairs in the replay below.

## Mutate the selected vector

**Executed.** `fill(mut if left { a } else { b })` passed `blood check` on 0.0.22 but left both vectors unchanged. A `match` argument did the same. On 0.0.23 and 0.0.24 both gave `invalid_inout_argument`. Put the call in each branch, as in `if left { fill(mut a) } else { fill(mut b) }`. The [native checks](https://github.com/willbohn/blood-lang-skill/blob/main/tests/upgrade.md#conditional-mutation) verified both choices on all three releases. Binding a copy to a local does not update the original.

## Check input before calling the refined function

**Source-inspected.** The [month example](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/site/Refinements.blood#L3-L24) accepts only 1 through 12. The compiler can reject `quarter(13)` without running it. For an unknown byte, use `Month.check(n)` and call `quarter(m)` only in `.Some(m)`. Invalid input then yields `.None` instead of relying on a [potential trap](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/language.md#L21).

**Executed.** `blood build -o ./months` exited 0 and printed `ok: built hello.main -> ./months`. Each run of that binary received one raw byte via [standard input](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/std/sys/host.blood#L169-L174), not decimal text. For example, `printf '\014' | ./months` sends 12. Expected and observed stdout, each with one newline and exit 0: 0 → `None`, 1 → `Some(1) Q1`, 12 → `Some(12) Q4`, 13 → `None`.

## Separate services from failures

**Documented.** In `read_clock`, `needs { std.sys.Clock }` permits a clock call. `fails { Closed }` declares an error the caller must handle or propagate. Neither clause supplies the other. The test [provides a fixed clock](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/effects.md#L5-L18), propagates unexpected failure with `?` on the open path and uses [`try`](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/effects.md#L44-L46) to inspect the closed path as a result. It checks both zero and `.Err(Closed { code: 7 })`.

## Replay results

**Executed 2027-01-02 UTC** on [Arch Linux x86-64](toolchain.md#replay-on-arch-linux). `blood --version` printed `blood 0.0.30 (#b47e811c, store vintage #0a10e4f8)`. `blood pkg lock --offline` reported `pkg: 0 verified dependencies`. Both exited 0. Each broken `blood check` exited 1 with empty stdout and the expected single refusal on stderr. Locations are `main.blood` line:column. The last two rows use `blood check hello.read_clock` to isolate the definition.

| Change | Expected and observed diagnostic | Location |
|---|---|---|
| Omit parameter colon | `syntax_error` | 4:21 |
| Drop `: Eq` | `trait_impl` | 6:39 |
| Remove `.None` arm | `non_exhaustive_match` | 9:5 |
| Pass 13 instead of 12 | `contract_violation_static` | 19:36 |
| Call `quarter(n)` before checking the input byte | `type_mismatch` (range not proven) | 25:21 |
| Read `name` after transfer | `use_after_move` | 39:16 |
| Move `left` before last read | `live_view` naming `left` | 49:23 |
| Move `right` before last read | `live_view` naming `right` | 49:23 |
| Remove `fails` only | `unhandled_failure` | 58:16 |
| Remove `needs` only | `service_wiring` | 59:5 |

**Controls.** Substituting `quarter(false)` produced `type_mismatch` at the same 19:36. The matcher rejected both the wrong diagnostic there and the right diagnostic at 19:37. On 0.0.23 the replay with that substitution in the literal pair stopped with exit 1 as expected.

**Repairs.** Initially and after every repair, `blood check` printed `ok: check`, `blood lint` printed `ok: 0 lint findings`, and `BLOOD_NO_VERDICT_CACHE=1 blood test` printed `ok listed=0 picked=3 executed=3 passed=3 failed=0 skipped=0 refused=0`. All exited 0.
