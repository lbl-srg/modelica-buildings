---
name: scientific-writing-style
description: Enforce formal scientific English when drafting or editing any scientific text — software documentation, abstracts, introductions, methodology, results, conclusions, or technical reports. Discourages em-dashes as clause connectors, semicolons between independent clauses, colons linking two full sentences, and adverbs such as "crucially" and "importantly". Promotes short, declarative, subject-verb-object sentences. Invoke whenever the user asks to write, revise, or improve scientific prose.
Use when writing or editing software documentation, a scientific paper, journal article, technical report, abstract, or any formal academic text.
---

## Scientific Writing Style Rules

Write short, declarative sentences. Each sentence carries one idea.
Use subject-verb-object order. Let evidence speak; do not amplify it with adverbs.

---

### Rule 1 — No em-dash to connect clauses

Never use `---` or `—` to splice two independent clauses. Either split into two sentences, or rewrite as a single grammatical sentence using a relative clause or a connective ("which", "because", "therefore", "hence", "thus", "and", "but").

| Do not write | Write instead |
|---|---|
| "The model is efficient—it converges in seconds." | "The model is efficient. It converges in seconds." |
| "The model is efficient—it converges in seconds." | "The model is efficient because it converges in seconds." |
| "Results improve with more data—this is expected." | "Results improve with more data, which is expected." |

---

### Rule 2 — No semicolon between independent clauses

Never write `clause; clause`. Either use a period and begin a new sentence, or rewrite as a single grammatical sentence using a conjunction or connective adverb ("therefore", "hence", "thus", "however", "which").

| Do not write | Write instead |
|---|---|
| "The algorithm is fast; it scales linearly." | "The algorithm is fast. It scales linearly." |
| "The algorithm is fast; it scales linearly." | "The algorithm is fast and scales linearly." |
| "Errors are common; this limits adoption." | "Errors are common, which limits adoption." |
| "Errors are common; this limits adoption." | "Errors are common. Therefore, adoption is limited." |

A semicolon is permitted only inside a list whose items already contain commas.

---

### Rule 3 — No colon linking two full sentences

A colon may introduce a list or a formal definition. It must not join two independent sentences. Either split into two sentences, or rewrite using a conjunction, a relative clause, or a connective adverb.

| Do not write | Write instead |
|---|---|
| "The result is clear: the method outperforms the baseline." | "The result is clear. The method outperforms the baseline." |
| "The result is clear: the method outperforms the baseline." | "The result is clear, as the method outperforms the baseline." |
| "One conclusion stands out: savings exceed 20%." | "One conclusion stands out. Savings exceed 20%." |
| "One conclusion stands out: savings exceed 20%." | "One conclusion stands out, namely that savings exceed 20%." |

---

### Rule 4 — No "crucially" or "importantly"

These adverbs tell the reader what to think instead of letting the finding speak. Delete them.

| Do not write | Write instead |
|---|---|
| "Crucially, the error drops to zero." | "The error drops to zero." |
| "Importantly, the model generalizes." | "The model generalizes." |
| "This is crucially different from prior work." | "This differs from prior work." |

Apply the same discipline to "basically", "essentially", "quite", "rather", and similar hedging adverbs that add no information.

---

### Rule 5 — No parenthetical cross-references

Do not write `(see Section xxx)`. Instead, integrate the reference into the sentence naturally.

| Do not write | Write instead |
|---|---|
| "The results are discussed (see Section 4)." | "The results are discussed in Section 4." |
| "The method is validated (see Section 3.2)." | "The method is validated as described in Section 3.2." |
| "This approach follows prior work (see Section 2)." | "This approach follows prior work described in Section 2." |

---

### Preferred sentence structure

- One claim per sentence.
- State the claim first; place qualifications in a following sentence.
- Use active voice where the agent is known.
- Prefer concrete nouns over nominalized verbs ("we measured" not "measurement was performed").

---

### Target style — examples from published work

**Wetter et al. (2022), *Energy* 238, 121501** (https://doi.org/10.1016/j.energy.2021.121501):

> "Properly designed conventional building control sequences can significantly reduce energy consumption. However, correct implementation of such sequences is difficult and time-consuming. To digitize this process, we developed a Control Description Language (CDL) that allows expressing building control sequences in a digital, machine readable language."

> "High performance building control sequences have been shown to significantly reduce energy consumption, with savings in the range of 23%–30% being common for most building types. This requires control sequences to be properly designed and implemented."

**Wetter et al. (2023), *Journal of Building Performance Simulation*** (https://doi.org/10.1080/19401493.2023.2266414):

> "This paper describes the architecture and implementation of Spawn, which automatically couples Modelica and EnergyPlus for run-time data exchange. This paper closes with examples that illustrate Spawn's modelling and simulation processes."

These passages demonstrate:
- Short, declarative openers that name the subject immediately.
- Sentence-level topic shifts marked by a new sentence, not by a semicolon or dash.
- "However" used as a sentence-initial connective (acceptable; it begins a new sentence).
- No amplifying adverbs; claims are stated plainly.
