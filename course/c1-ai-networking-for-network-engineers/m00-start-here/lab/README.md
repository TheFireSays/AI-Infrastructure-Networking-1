# Lab 0: Your lab, your fabric, your kit

Course 1, module 0. **Needs:** a web browser and a free GitHub account. An AI assistant (any coding agent or chat app) is optional: the [manual worksheet](manual-worksheet.md) covers the same calculations. About 1 hour.

| Part | Goes with | What you do |
| --- | --- | --- |
| 1 | 0.3 Open your lab | Open the codespace, start the fabric, check it |
| 2 | 0.4 The units that trip up network engineers | Eight conversions by hand |
| 3 | 0.5 Your AI calculator kit | Load the kit, check two of your answers with it |

## What

You'll open the lab that every module uses, start a four-switch SONiC fabric, and set up the AI calculator that does the course's arithmetic.

## Why

Every later lab starts from a fabric that passes `make check`, and every later calculation uses the kit or the manual worksheet. Fifteen minutes here saves troubleshooting in every module after.

## How

### Part 1: Open your lab

Every lab in all three courses runs in GitHub Codespaces: a Linux machine in the cloud that opens in your browser, with everything already installed. Nothing goes on your own computer.

1. Sign in to GitHub (a free account is enough).
2. Open the lab's direct link: https://codespaces.new/TheFireSays/AI-Infrastructure-Networking-1?quickstart=1
3. GitHub shows its *Create codespace* page with the course's settings already chosen. Press **Create new codespace**. If you already have one for this lab, the same page offers **Resume this codespace**; use it, so your work carries on.
4. Wait for the editor and terminal to open. The first start takes a few minutes while it downloads the switch image; later starts take seconds.

If the link doesn't open, go to the [labs repository](https://github.com/TheFireSays/AI-Infrastructure-Networking-1), click **Code**, then the **Codespaces** tab, then **Create codespace on main**. It's the same machine.

In the terminal at the bottom of the editor, check the machine:

<!-- on: codespace shell -->
```
bash course/c1-ai-networking-for-network-engineers/m00-start-here/lab/check_setup.sh
```

Every line ends in OK, MISSING or INFO, and the last line should say `Result: ready for Course 1.` The script installs nothing and changes nothing. If a line says MISSING, rebuild the codespace (**Ctrl+Shift+P**, then *Codespaces: Rebuild Container*).

Now start the fabric and check it:

<!-- on: codespace shell -->
```
make up
make check
make pingmesh
```

`make up` starts two spines, two leaves and four hosts (gpu1 to gpu4). `make check` should say PASS on every line. `make pingmesh` prints a grid with every host pinging every other, three pings per pair: every cell should say `ok`.

```
       spine1          spine2
         |   \        /   |
         |     \    /     |
         |     /    \     |
       leaf1            leaf2
       /   \            /   \
    gpu1   gpu2      gpu3   gpu4
```

1. How many lines did `make check` print, and how many say PASS?
2. Every cell in the pingmesh grid says `ok`. Which pairs' pings cross only one switch, and which cross three? Use the diagram.

Two commands get you out of any mess: `make reset` puts the fabric back as it shipped, and `make down` stops it.

**Stop the codespace** when you finish a session (**Code**, **Codespaces**, the three dots, **Stop codespace**) so idle time doesn't use your free allowance: 120 core-hours a month, 60 hours of lab time on this 2-core machine. Your files survive a stop, but the fabric doesn't. Run `make save` before you stop and `make restore` when you come back, and your switches, link settings (`make links`) and hash setting are as you left them.

A stopped codespace still uses **storage**: the free plan includes 15 GB-month, and a codespace's disk counts for every hour it exists, running or stopped. Check your usage in GitHub's billing settings. When you take a long break from the course, delete the codespace (the Codespaces list, the three dots, **Delete**) and create a new one when you come back; `make up` builds the fabric again in a few minutes. A delete removes your saved switch configs too, so copy any you want to keep first.

### Part 2: Units worksheet

By hand, with a calculator if you like. Show your working.

3. A NIC runs at 400 Gb/s. How many GB/s is that?
4. A datasheet quotes 900 GB/s of NVLink per GPU, both directions added. How many GB/s each way? How many times a 400G NIC, each way?
5. A tool reports 74.5 GiB. How many GB is 74.5 GiB?
6. How long does a 1 GB message take on a 400 Gb/s link at full rate?
7. How long does a 4,096-byte packet take to serialize at 400 Gb/s? At 800 Gb/s?
8. How long does light take through 30 m of fiber? Does it change at 800 Gb/s?
9. A 70-billion-parameter model's weights are in bf16 (2 bytes each). How many GB is that? How long to send once over a 400G link?
10. A switch has 64 ports of 800G. What's its total capacity, one direction, in Tb/s?

### Part 3: Load your kit and check two answers

Give the [calculator kit](ai-net-math/SKILL.md) to your assistant, as in 0.5. **No assistant?** Use the [manual worksheet](manual-worksheet.md) instead: do its practice questions 1 and 2, check them against its answers, and skip questions 11 to 13 here.

- **Coding agent** (Claude Code, Codex CLI, Gemini CLI, Cursor): attach the file or give its link, and paste:

  ```
  Save this file as ai-net-math/SKILL.md in your user-level skills folder so it works in every project. Tell me the path you used, and tell me whether I need to start a new session for it to load.
  ```

- **Chat app:** upload the file into the chat and say "Use this file for the calculations in this chat", or add it on the app's skills page if it has one.

Then:

11. Ask "What's the wire time for 1 GB at 400 Gb/s?" Did it show givens, steps and a check? Does it match your answer to question 6?
12. Ask it question 9 and question 4. Do its answers match yours? If one doesn't, find the step where you or it went wrong.
13. Ask, in your own words, a question the kit doesn't list (for example "how many 400G links do I need to carry 1.2 TB/s?"). What did it say it was closest to?

## What you should have at the end

- A codespace where `make check` passes and `make pingmesh` shows `ok` in every cell.
- The kit loaded in your assistant, giving 20 ms for 1 GB at 400 Gb/s, or the manual worksheet open and its first two practice questions right.
- Every kind of conversion in the worksheet, without looking anything up.

## Answer key

1. One line per check (ports, MTU, sessions and routes on each switch); every one says PASS. The exact count depends on the version of the labs.
2. gpu1 and gpu2, and gpu3 and gpu4, share a leaf, so their pings cross one switch. Every other pair crosses three: a leaf, a spine and the other leaf. Module 11 uses this grid with many more pings to find a lossy link.
3. 400 ÷ 8 = **50 GB/s**.
4. 900 ÷ 2 = **450 GB/s** each way; 450 ÷ 50 = **9 times**.
5. 74.5 × 1.074 ≈ **80 GB**. Nothing is missing; GiB is 2³⁰ bytes.
6. 1 GB ÷ 50 GB/s = **20 ms**.
7. 4,096 × 8 ÷ 400 × 10⁹ ≈ **82 ns**; at 800 Gb/s about **41 ns**.
8. 30 × 5 ns = **150 ns**, the same at any link speed.
9. 70 × 10⁹ × 2 = **140 GB**; 140 ÷ 50 = **2.8 s**.
10. 64 × 800 Gb/s = **51.2 Tb/s** each way.
11. Yes, if the kit loaded: 20 ms, with 400 Gb/s = 50 GB/s as a step.
12. They should match. The usual slip is in question 4: an answer of 2.25 or 18 means bits and bytes, or one and two directions, got mixed.
13. Closest is wire time or link sizing: 1.2 TB/s ÷ 50 GB/s = 24 links of 400G.
