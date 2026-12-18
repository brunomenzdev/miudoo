"""AV-04 and AV-05 offline exercise. No ingestion or production instrumentation."""
from dataclasses import dataclass
from datetime import date, timedelta
from fractions import Fraction
import unittest


@dataclass(frozen=True)
class Event:
    family: int
    day: date
    kind: str
    due: date | None = None
    simulation: bool = False


def evaluate(events, today):
    histories = {}
    for event in sorted(set(events), key=lambda x: (x.day, x.kind)):
        if event.day <= today and not event.simulation:
            histories.setdefault(event.family, []).append(event)
    groups = {}
    for rows in histories.values():
        offer = next((e for e in rows if e.kind == "eligible_offer"), None)
        if not offer:
            continue
        end = offer.day + timedelta(days=30)
        key = offer.day.strftime("%Y-%m")
        cohort = groups.setdefault(key, dict(eligible=0, buyers=0, assessed=0,
                                             renewed=0, refunded=0, open=False, unsafe=False))
        cohort["eligible"] += 1
        cohort["unsafe"] |= any(e.kind == "incident" for e in rows)
        window = [e for e in rows if offer.day <= e.day <= end]
        purchase = next((e for e in window if e.kind == "purchase"), None)
        latest = [e.kind for e in window if e.kind in ("purchase", "failed", "pending")]
        cohort["open"] |= today < end or bool(latest and latest[-1] == "pending")
        if not purchase:
            continue
        cohort["buyers"] += 1
        later = [e for e in rows if e.day >= purchase.day]
        cohort["refunded"] += int(any(e.kind == "refund" for e in later))
        if purchase.due is None or purchase.due > today:
            cohort["open"] = True
            continue
        resolution = next((e for e in later if e.kind in ("refund", "expired", "renewal_failed")
                           or e.kind == "renewed" and e.day >= purchase.due), None)
        if not resolution:
            cohort["open"] = True
            continue
        cohort["assessed"] += 1
        cohort["renewed"] += int(resolution.kind == "renewed")
    for c in groups.values():
        c["conversion"] = Fraction(c["buyers"], c["eligible"])
        c["renewal"] = Fraction(c["renewed"], c["assessed"]) if c["assessed"] else None
        c["decision"] = ("stop" if c["unsafe"] else "unresolved" if c["open"] else
                         "review_offer" if not c["buyers"] else
                         "review_recurring_value" if not c["renewed"] else "investigate_costs")
    return groups


class SyntheticCohorts(unittest.TestCase):
    def test_dedup_cancel_refund_and_ignore_restore(self):
        start = date(2026, 1, 1)
        due = date(2026, 2, 1)
        rows = [Event(i, start, "eligible_offer") for i in range(4)]
        rows += [Event(4, start, "eligible_offer", simulation=True),
                 Event(0, due, "eligible_offer"), Event(3, start, "restore"),
                 Event(3, start, "purchase", due, True),
                 Event(0, start, "purchase", due), Event(0, start, "purchase", due),
                 Event(0, due, "renewed"), Event(0, due, "restore"),
                 Event(1, start, "purchase", due), Event(1, start, "cancelled"),
                 Event(1, due, "expired"), Event(2, start, "purchase", due), Event(2, due, "refund")]
        result = evaluate(rows, due)
        self.assertEqual(list(result), ["2026-01"])
        cohort = result["2026-01"]
        self.assertEqual(cohort["conversion"], Fraction(3, 4))
        self.assertEqual(cohort["renewal"], Fraction(1, 3))
        self.assertEqual(cohort["refunded"], 1)
        self.assertEqual(cohort["decision"], "investigate_costs")

    def test_incomplete_window_pending_no_sales_and_safety(self):
        start = date(2026, 1, 1)
        end = start + timedelta(days=30)
        self.assertEqual(evaluate([], end), {})
        rows = [Event(1, start, "eligible_offer")]
        def decision(day):
            return evaluate(rows, day)["2026-01"]["decision"]
        self.assertEqual(decision(start), "unresolved")
        self.assertEqual(decision(end), "review_offer")
        rows.append(Event(1, start, "pending"))
        self.assertEqual(decision(end), "unresolved")
        rows.append(Event(1, end, "purchase", end + timedelta(days=28)))
        self.assertEqual(decision(end), "unresolved")
        rows.append(Event(1, end + timedelta(days=28), "renewal_failed"))
        self.assertEqual(decision(end + timedelta(days=29)), "review_recurring_value")
        rows.append(Event(1, end, "incident"))
        self.assertEqual(decision(end), "stop")


if __name__ == "__main__":
    unittest.main(verbosity=2)
