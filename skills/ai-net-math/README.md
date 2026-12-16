# ai-net-math

An agent skill that answers AI/GPU networking math questions asked in plain English and shows every step.
The agent reads the question and explains; small, tested Python calculators do the arithmetic.

- `SKILL.md`: instructions the agent follows (procedure, routing table, answer format).
- `scripts/nmcalc.py`: command-line front end. `python3 scripts/nmcalc.py list` shows all 30 calculators.
- `scripts/netmath/`: the calculators (units, compute, collectives, topology, transport, optics).
- `tests/`: `python3 -m unittest discover -s tests -v` (standard library only, Python 3.9+).
- `references/`: formula sheet and common hardware defaults.
- `examples/`: four full worked answers, including How to Scale Your Model Quiz 4 Questions 1 and 2.

Quick try:

```bash
python3 scripts/nmcalc.py switch-collective --op allgather --nodes 32 --gpus-per-node 8 --size 1GB
python3 scripts/nmcalc.py ring-allreduce --ranks 1024 --size 1MB --rate 400Gbps --alpha 5us
python3 scripts/nmcalc.py clos --hosts 4096 --radix 128 --gpus-per-node 8 --json
```

Install as a Claude Code skill by copying this folder to `~/.claude/skills/ai-net-math/`
(or `.claude/skills/ai-net-math/` inside a project).
