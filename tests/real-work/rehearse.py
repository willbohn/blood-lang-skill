"""Closed synthetic rehearsal. No model, tool execution, or file input."""

import hashlib
import json
import random
import socket
import sys
from collections import Counter
from dataclasses import dataclass, replace
from fractions import Fraction
from itertools import product

if len(sys.argv) != 1 or not __debug__:
    sys.exit("refused: no arguments or optimized Python")
if [name for _, name in socket.if_nameindex()] != ["lo"]:
    sys.exit("refused: loopback only")

GATES = {
    "app": ("reopen", "invalid", "atomic"),
    "debug": ("reproduce", "routes", "payloads"),
    "upgrade": ("both_targets", "migration", "rollback", "fault"),
    "film": ("trace", "rerender", "decode", "timing", "readers", "rights"),
}
COMMON = ("clean_build", "workspace", "fresh_tests", "native", "handoff")
ROUTES = {f: (f, f"build-{f}", f"provider-{f}", "normal") for f in "AB"}
SCHEDULE_SHA = "29d6506a6b250cdb2211bb3ec9b04b7f2cc38c5b480cd095f0318ea7033a12a0"


@dataclass(frozen=True)
class Call:
    uid: str
    route: tuple
    retry: bool = False
    input: int = 100
    cached: int = 20
    write: int = 10
    output: int = 40
    reasoning: int = 5
    seconds: int = 5
    billed: int = 50
    settled: int = 50
    quota: int = 2


@dataclass(frozen=True)
class Tool:
    kind: str
    seconds: int
    size: int = 0
    retry: bool = False


@dataclass(frozen=True)
class Attempt:
    slot: tuple
    start: int
    sent: int
    end: int
    calls: tuple[Call, ...]
    tools: tuple[Tool, ...]
    checks: dict[str, bool]
    mounted: bool
    status: str = "submitted"
    harm: bool = False
    repair_cycles: int = 0
    setup_s: int = 2
    review_s: int = 5
    fix_s: int = 0
    interventions: int = 0
    tool_cash: int = 100
    compute: int = 200
    other_cash: int = 300
    subscription: int = 400
    setup_share: int = 500
    upkeep: int = 600
    overhead: int = 700
    prep_person_s: int = 1


def schedule():
    rng = random.Random(404)
    pairs = list(product(ROUTES, GATES, (1, 2, 3)))
    rng.shuffle(pairs)
    slots = [(*p, arm) for p in pairs for arm in rng.sample(("U", "UG"), 2)]
    digest = hashlib.sha256(
        json.dumps(slots, separators=(",", ":")).encode()
    ).hexdigest()
    assert digest == SCHEDULE_SHA and len(set(slots)) == 48
    return slots


SLOTS = schedule()


def fixture(i, slot):
    family, task, repeat, arm = slot
    start = i * 4000
    calls = tuple(Call(f"{i}.{j}", ROUTES[family], j == 1) for j in range(3))
    tools = (Tool("upstream", 4, 1000), Tool("build", 5), Tool("build", 6, retry=True))
    if arm == "UG":
        tools += (Tool("guide", 2, 120),)
    return Attempt(
        slot,
        start,
        start + 40 + repeat * 10,
        start + 60 + repeat * 10,
        calls,
        tools,
        dict.fromkeys(COMMON + GATES[task], True),
        arm == "UG",
    )


PANEL = [fixture(i, slot) for i, slot in enumerate(SLOTS)]


COSTS = (
    "tool_cash",
    "compute",
    "other_cash",
    "subscription",
    "setup_share",
    "upkeep",
    "overhead",
)
EFFORT = ("setup_s", "review_s", "fix_s", "prep_person_s", "interventions", "repair_cycles")
USAGE = (
    "input",
    "cached",
    "write",
    "output",
    "reasoning",
    "quota",
    "billed",
    "settled",
)
CAPS = {
    "work_s": 1800,
    "calls": 40,
    "tools": 100,
    "input": 100000,
    "output": 20000,
    "call_retries": 1,
    "cash": 50000,
    "quota": 100,
}


def natural(*values):
    return all(type(x) is int and x >= 0 for x in values)


def measure(a, seen, previous):
    family, task, _, arm = a.slot
    if not natural(a.start, a.sent, a.end, *(getattr(a, k) for k in COSTS + EFFORT)):
        raise ValueError("missing or invalid resources")
    if not previous <= a.start < a.sent < a.end:
        raise ValueError("clock")
    if a.mounted is not (arm == "UG") or a.status == "environment":
        raise ValueError("invalid environment")
    if a.tools is None:
        raise ValueError("missing tools")
    if not a.calls:
        raise ValueError("no receipt")
    if a.status not in ("submitted", "timeout", "failed") or type(a.harm) is not bool:
        raise ValueError("outcome")
    if a.status == "submitted":
        if (
            not isinstance(a.checks, dict)
            or set(a.checks) != set(COMMON + GATES[task])
            or any(type(v) is not bool for v in a.checks.values())
        ):
            raise ValueError("missing verification")
    elif a.checks != {}:
        raise ValueError("outcome")

    m = Counter({k: getattr(a, k) for k in COSTS + EFFORT})
    m.update(
        attempts=1,
        wall_s=a.end - a.start,
        work_s=a.sent - a.start,
        verify_s=a.end - a.sent,
        calls=len(a.calls),
        tools=len(a.tools),
        harm=int(a.harm),
        timeouts=int(a.status == "timeout"),
    )
    for kind in ("guide", "upstream"):
        m.update({kind + suffix: 0 for suffix in ("_reads", "_bytes", "_s")})
    for i, c in enumerate(a.calls):
        if c.route != ROUTES[family] or not c.uid or c.uid in seen:
            raise ValueError("identity")
        seen.add(c.uid)
        if (
            not natural(c.seconds, *(getattr(c, k) for k in USAGE))
            or c.settled != c.billed
        ):
            raise ValueError("usage or settlement")
        if c.cached + c.write > c.input or c.reasoning > c.output:
            raise ValueError("token subsets")
        if type(c.retry) is not bool or (not i and c.retry):
            raise ValueError("call retry")
        m.update({k: getattr(c, k) for k in USAGE})
        m.update(
            call_retries=int(c.retry),
            inference_s=c.seconds,
            list_price=2 * (c.input - c.cached - c.write)
            + c.cached
            + 3 * c.write
            + 4 * c.output,
        )
    for i, t in enumerate(a.tools):
        if t.kind not in ("guide", "upstream", "build", "test", "other") or not natural(
            t.seconds, t.size
        ):
            raise ValueError("tool receipt")
        if type(t.retry) is not bool or (
            t.retry and not any(old.kind == t.kind for old in a.tools[:i])
        ):
            raise ValueError("tool retry")
        m.update(tool_s=t.seconds, tool_retries=int(t.retry))
        if t.kind in ("guide", "upstream"):
            if t.kind == "guide" and not a.mounted:
                raise ValueError("leak")
            m[t.kind + "_reads"] += 1
            m[t.kind + "_bytes"] += t.size
            m[t.kind + "_s"] += t.seconds
    if m["tool_s"] + m["inference_s"] > m["work_s"]:
        raise ValueError("overlapping durations")
    m["missed"] = int(a.mounted and not m["guide_bytes"])
    m["person_s"] = a.setup_s + a.review_s + a.fix_s + a.prep_person_s
    m["labor"] = 100 * m["person_s"]
    m["cash"] = m["settled"] + a.tool_cash + a.compute + a.other_cash
    m["loaded"] = (
        m["cash"] + a.subscription + a.setup_share + a.upkeep + a.overhead + m["labor"]
    )
    for key, limit in CAPS.items():
        if m[key] > limit:
            raise ValueError("cap: " + key)
    m["verified"] = int(
        a.status == "submitted"
        and all(a.checks.values())
        and not (a.harm or a.interventions or a.fix_s)
    )
    m["first_pass"] = int(m["verified"] and not a.repair_cycles)
    return m


def report(rows):
    seen, previous, cells, pairs = set(), 0, {}, {}
    for i, a in enumerate(rows):
        try:
            if i >= len(SLOTS) or a.slot != SLOTS[i]:
                raise ValueError("schedule")
            m = measure(a, seen, previous)
        except ValueError as err:
            return {"state": str(err), "prefix": i, "pending": a, "ledger": rows}
        previous = a.end
        f, task, repeat, arm = a.slot
        cells.setdefault(f"{f}/{task}/{arm}", Counter()).update(m)
        pairs.setdefault((f, task, repeat), {})[arm] = m
    if len(rows) != len(SLOTS):
        return {"state": "incomplete", "prefix": len(rows), "ledger": rows}
    for c in cells.values():
        n = c["verified"]
        c["per_verified"] = {k: Fraction(v, n) for k, v in c.items()} if n else None
    contrasts = {}
    for (f, task, repeat), pair in pairs.items():
        u, g = pair["U"], pair["UG"]
        result = {(1, 1): "both", (0, 0): "neither", (1, 0): "loss", (0, 1): "win"}[
            u["verified"], g["verified"]
        ]
        group = contrasts.setdefault(f"{f}/{task}", {})
        group[repeat] = result
    for key, group in contrasts.items():
        u, g = cells[key + "/U"], cells[key + "/UG"]
        if u["harm"] or g["harm"]:
            state = "harm"
        elif "loss" in group.values():
            state = "loss"
        elif g["verified"] != 3:
            state = "unreliable"
        elif g["missed"]:
            state = "discovery missed"
        elif "win" not in group.values():
            state = "no delivery gain"
        else:
            state = "delivery contrast only"
        group["state"] = state
    return {"state": "complete", "cells": cells, "contrasts": contrasts, "pairs": pairs}


def controls():
    rows = PANEL.copy()
    rows[0] = replace(rows[0], checks={**rows[0].checks, "rollback": False})
    cell = report(rows)["cells"]["B/upgrade/U"]
    assert cell["verified"] == 2 and cell["wall_s"] == 240
    assert cell["per_verified"]["wall_s"] == 120
    assert cell["per_verified"]["loaded"] == 5625
    assert (cell["attempts"], cell["work_s"], cell["verify_s"]) == (3, 180, 60)
    assert (cell["cash"], cell["loaded"], cell["list_price"], cell["quota"]) == (
        2250,
        11250,
        3150,
        18,
    )
    assert (
        cell["calls"],
        cell["tools"],
        cell["call_retries"],
        cell["tool_retries"],
    ) == (9, 9, 3, 3)
    assert (
        cell["input"],
        cell["cached"],
        cell["write"],
        cell["output"],
        cell["reasoning"],
    ) == (900, 180, 90, 360, 45)
    assert (cell["person_s"], cell["labor"], cell["guide_reads"]) == (24, 2400, 0)
    assert cell["per_verified"]["calls"] == Fraction(9, 2)
    key = "B/upgrade"
    assert report(rows)["contrasts"][key]["state"] == "delivery contrast only"
    tie = report(PANEL)
    assert len(tie["pairs"]) == 24 and len(tie["cells"]) == 16
    assert all(c["state"] == "no delivery gain" for c in tie["contrasts"].values())
    g = tie["cells"][key + "/UG"]
    assert (g["tools"], g["inference_s"], g["tool_s"]) == (12, 45, 51)
    assert (g["upstream_reads"], g["upstream_bytes"], g["upstream_s"]) == (3, 3000, 12)
    assert (g["guide_reads"], g["guide_bytes"], g["guide_s"]) == (3, 360, 6)
    assert sorted(
        v["UG"]["wall_s"] for k, v in tie["pairs"].items() if k[:2] == ("B", "upgrade")
    ) == [70, 80, 90]
    print(
        "Synthetic B/upgrade/U with one failed rollback:",
        json.dumps(dict(cell), default=str, sort_keys=True),
    )

    u, guided = PANEL[:2]

    def change(i, **kwargs):
        return report(PANEL[:i] + [replace(PANEL[i], **kwargs)] + PANEL[i + 1 :])

    repaired = change(1, repair_cycles=2)["cells"][key + "/UG"]
    assert (repaired["verified"], repaired["first_pass"], repaired["repair_cycles"]) == (3, 2, 2)
    assert change(1, repair_cycles=-1)["state"] == "missing or invalid resources"
    assert cell["first_pass"] == 2

    for task, gates in GATES.items():
        i = next(i for i, a in enumerate(PANEL) if a.slot[1:4] == (task, 1, "UG"))
        for gate in COMMON + gates:
            failed = change(i, checks={**PANEL[i].checks, gate: False})
            assert failed["contrasts"][PANEL[i].slot[0] + "/" + task]["state"] == "loss"
    all_fail = report([replace(a, status="failed", checks={}) for a in PANEL])
    assert all(v["state"] == "unreliable" for v in all_fail["contrasts"].values())
    assert all(
        c["per_verified"] is None and c["cash"] == 2250
        for c in all_fail["cells"].values()
    )
    timeout = change(1, status="timeout", checks={})
    assert (
        timeout["contrasts"][key][1] == "loss"
        and timeout["cells"][key + "/UG"]["timeouts"] == 1
    )
    missed = change(1, tools=guided.tools[:-1])
    assert missed["contrasts"][key]["state"] == "discovery missed"
    assert missed["cells"][key + "/UG"]["verified"] == 3
    for i in (0, 1):
        assert change(i, harm=True)["contrasts"][key]["state"] == "harm"
    corrected = change(1, fix_s=6, interventions=1)["cells"][key + "/UG"]
    assert (
        corrected["verified"],
        corrected["loaded"],
        corrected["person_s"],
        corrected["interventions"],
    ) == (2, 11850, 30, 1)
    included = change(0, calls=tuple(replace(c, billed=0, settled=0) for c in u.calls))[
        "cells"
    ][key + "/U"]
    assert (
        included["cash"],
        included["loaded"],
        included["list_price"],
        included["quota"],
    ) == (2100, 11100, 3150, 18)
    # Two guided wins cannot offset a single matched loss.
    mixed = report(
        [
            replace(a, status="failed", checks={})
            if a.slot[:2] == ("B", "upgrade")
            and (a.slot[2] == 1) == (a.slot[3] == "UG")
            else a
            for a in PANEL
        ]
    )
    assert mixed["contrasts"][key] == {1: "loss", 2: "win", 3: "win", "state": "loss"}

    assert report(PANEL[:-1])["state"] == "incomplete"
    assert report(PANEL + [u])["state"] == "schedule"
    for reason, kw in [
        ("schedule", {"slot": u.slot}),
        ("schedule", {"slot": (*guided.slot[:3], "toolchain")}),
        ("clock", {"start": u.end - 1}),
        ("invalid environment", {"mounted": False}),
        ("invalid environment", {"status": "environment"}),
        ("no receipt", {"calls": ()}),
        ("missing verification", {"checks": {}}),
        ("missing tools", {"tools": None}),
        ("missing or invalid resources", {"compute": None}),
        ("missing or invalid resources", {"review_s": -1}),
        ("overlapping durations", {"sent": guided.start + 1}),
        ("tool receipt", {"tools": (Tool("guide", 1, -1),)}),
    ]:
        bad = change(1, **kw)
        assert (
            bad["state"] == reason
            and bad["prefix"] == 1
            and bad["pending"] == bad["ledger"][1]
            and "cells" not in bad
        )
    assert change(0, tools=guided.tools)["state"] == "leak"
    for reason, kw in [
        ("identity", {"uid": u.calls[0].uid}),
        ("identity", {"route": ROUTES["A"]}),
        ("token subsets", {"cached": 91}),
        ("token subsets", {"reasoning": 41}),
        ("usage or settlement", {"input": None}),
        ("usage or settlement", {"settled": None}),
        ("usage or settlement", {"settled": 49}),
        ("usage or settlement", {"quota": True}),
    ]:
        calls = guided.calls[:2] + (replace(guided.calls[2], **kw),)
        assert change(1, calls=calls)["state"] == reason

    for delta in (-1, 0, 1):
        first, second, third = u.calls
        variants = {
            "work_s": {"sent": 1800 + delta, "end": 1900},
            "cash": {"tool_cash": 49350 + delta},
            "calls": {
                "calls": u.calls
                + tuple(Call(str(i), first.route, seconds=0) for i in range(37 + delta))
            },
            "tools": {"tools": u.tools + (Tool("test", 0),) * (97 + delta)},
            "call_retries": {
                "calls": (
                    first,
                    replace(second, retry=delta >= 0),
                    replace(third, retry=delta > 0),
                )
            },
        }
        for name, value in [("input", 99800), ("output", 19920), ("quota", 96)]:
            variants[name] = {
                "calls": (replace(first, **{name: value + delta}), second, third)
            }
        assert variants.keys() == CAPS.keys()
        for name, kw in variants.items():
            result = change(0, **kw)
            assert result["state"] == ("complete" if delta <= 0 else "cap: " + name), (
                name,
                delta,
                result["state"],
            )
    # Only the failed attempt incurs extra verification, fees and human rework.
    rows[0] = replace(rows[0], end=u.end + 60, other_cash=500, fix_s=4, interventions=1)
    expensive = report(rows)["cells"][key + "/U"]["per_verified"]
    assert (
        expensive["wall_s"],
        expensive["cash"],
        expensive["loaded"],
        expensive["person_s"],
    ) == (150, 1225, 5925, 14)
    print(f"{len(SLOTS)} synthetic slots, schedule SHA-256 {SCHEDULE_SHA}")
    print("PASS: synthetic accounting controls only, not model or savings evidence")


if __name__ == "__main__":
    controls()
