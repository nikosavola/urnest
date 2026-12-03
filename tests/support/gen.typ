// A small seeded generator for the property tests. Closures cannot change outer variables, so
// every generator takes its state and returns (state, value).

// Pass `--input seed=N --input cases=N` to typst compile for a longer or different run.
#let seed = int(sys.inputs.at("seed", default: "20261203"))
#let cases = int(sys.inputs.at("cases", default: "150"))

// Park-Miller. The product of a state and the multiplier stays far below the i64 limit.
#let modulus = 2147483647
#let step(s) = calc.rem(48271 * s, modulus)

// Cases get unrelated states, so a failing case reproduces from its seed and index alone.
#let start(seed, case) = {
  let s = calc.rem(calc.abs(seed) * 7919 + case * 104729, modulus - 1) + 1
  for _ in range(5) { s = step(s) }
  s
}

// Scaling the high bits avoids the short cycles of the low bits.
#let int-in(s, lo, hi) = {
  let s = step(s)
  (s, lo + calc.div-euclid(s * (hi - lo + 1), modulus))
}
#let pick(s, items) = {
  let (s, i) = int-in(s, 0, items.len() - 1)
  (s, items.at(i))
}
#let chance(s, percent) = {
  let (s, n) = int-in(s, 1, 100)
  (s, n <= percent)
}
#let string-from(s, alphabet, lo, hi) = {
  let (s, n) = int-in(s, lo, hi)
  let out = ""
  for _ in range(n) {
    let (s2, c) = pick(s, alphabet)
    s = s2
    out += c
  }
  (s, out)
}

// `prop` returns none when the property holds, and any value that explains the failure otherwise.
// The size grows from 1 to 8, so the first failing case is usually a small one.
#let forall(name, gen, prop, cases: cases) = {
  for case in range(cases) {
    let size = 1 + calc.div-euclid(case * 8, cases)
    let (_, input) = gen(start(seed, case), size)
    let failure = prop(input)
    assert(
      failure == none,
      message: "property '"
        + name
        + "' failed at seed "
        + str(seed)
        + ", case "
        + str(case)
        + ", size "
        + str(size)
        + "\ninput: "
        + repr(input)
        + "\n"
        + repr(failure),
    )
  }
}

#let expect(got, want) = if got == want { none } else { (got: got, want: want) }

// `join` gives none for an empty array.
#let concat(items, sep: "") = items.fold("", (a, b) => if a == "" { b } else { a + sep + b })
