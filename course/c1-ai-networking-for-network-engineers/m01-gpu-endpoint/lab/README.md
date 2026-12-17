# Lab 1: The GPU endpoint, by the numbers

**Time:** about 2 hours. **Needs:** your lab codespace with the fabric up (part 2), and your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md) (parts 1, 4 and 5). Parts 3 and 4 read saved files, because the lab has no GPUs.

There's no code to write. You ask your kit for the arithmetic and check one number in each part **by hand**. The answer key is at the end.

## What

You'll turn a server's datasheet into one staircase in one unit, find the step that limits the network, look at your lab fabric the way a GPU would see it, read a GPU server's topology and PCIe links for the faults that cost bandwidth, and size three models in bytes.

## Why

When a GPU job runs slow, the network team is asked first. The answer often starts at the endpoint: a NIC on the wrong socket, a PCIe link that trained at half width, a model too big for the memory it was given. This lab is the checklist you'd run before you blame the fabric.

## How

### Warm-up: unit traps

By hand, with a calculator if you like. These are the checks you'll run on the kit's answers all course.

- **W1.** A tool reports 74.5 GiB. How many GB is that?
- **W2.** How long does a 1 GB message take on a 400 Gb/s link at full rate?
- **W3.** How long does a 4,096-byte packet take to serialize at 400 Gb/s? At 800 Gb/s?
- **W4.** How long does light take through 30 m of fiber? Does it change at 800 Gb/s?

### Part 1: Fill the staircase

Open `data/staircase.csv`. Each row is one step of the staircase for an H100 or a B200 server, quoted the way the vendor quotes it.

Fill this table. Use the kit for the conversions: paste a row and ask "convert this to GB/s, one direction". Check one row **by hand**.

| Step | H100, GB/s one way | B200, GB/s one way |
| --- | --- | --- |
| HBM (GPU memory) | | |
| NVLink | | |
| PCIe Gen5 x16 | | |
| NIC | | |

Answer:

1. Which step is the narrowest for each server? How many times faster is HBM than the NIC on the H100?
2. Which row did you have to halve, and why?
3. Swap the NIC for an 800G one. What's it in GB/s one way, and which step is now the narrowest?

### Part 2: Your fabric as the endpoint sees it

Start the fabric if it isn't running:

<!-- on: codespace shell -->
```
make up
make check
```

`make check` asks every switch what you'd ask on a real one: ports up at the right MTU, BGP sessions established, two paths to the other leaf's hosts, and a ping from every host. Every line should say PASS.

Find which leaf port each host is on. The lab switches don't run LLDP, so use the ARP table: a host's address shows up on the port it's plugged into.

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 show arp
docker exec clab-fabric-leaf2 show arp
```

Trace the path from gpu1 to gpu3, then check gpu1's MTU and send the largest packet that fits:

<!-- on: codespace shell -->
```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
docker exec clab-fabric-gpu1 ip link show eth1
docker exec clab-fabric-gpu1 ping -c 3 -M do -s 8972 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 3 -M do -s 8973 10.10.3.11
```

Answer:

4. Fill in: gpu1 is on leaf1 port ____, gpu2 on leaf1 port ____, gpu3 on leaf2 port ____, gpu4 on leaf2 port ____.
5. How many hops does gpu1 to gpu3 take? Which device is the second hop? (`10.0.1.x` is spine1, `10.0.2.x` is spine2.)
6. What's gpu1's MTU? Why does an 8972-byte ping fit and an 8973-byte one fail? Do the sum **by hand**.
7. Which of the four networks in section 1.2 is this fabric standing in for?

### Part 3: Read a GPU server's topology

`data/topo-hgx-healthy.txt` and `data/topo-hgx-misplaced.txt` are simulated `nvidia-smi topo -m` matrices, in the real tool's format for an eight-GPU server. Read each GPU's row across the NIC columns. The legend at the bottom says what each code means. PXB or PIX is close, NODE crosses the CPU's PCIe complex, SYS crosses between CPU sockets.

Fill in, for each file:

| GPU | Closest NIC | Path code |
| --- | --- | --- |
| GPU0 | | |
| ... | | |
| GPU7 | | |

Answer:

8. In the healthy file, does every GPU have a NIC behind its own PCIe switch? Which pairs share a switch?
9. In the misplaced file, which two GPUs have no NIC closer than NODE? If they use their own NICs, what path code do they get?
10. What would you ask the data center team to change?

### Part 4: Read a PCIe link

`data/lspci-sample.txt` is simulated `lspci` output for two of the server's NICs. `LnkCap` is what the link can do; `LnkSta` is what it trained at.

Ask the kit: "What's the bandwidth of a PCIe Gen5 link at x16, and at x8, in GB/s one way? Can each carry a 400 Gb/s NIC at line rate?"

Answer:

11. Which NIC's link is degraded, and how can you tell?
12. What can that NIC send at most, in GB/s and as a share of 400 Gb/s? Check the x8 number **by hand**.
13. Name two things that make a link train at half width.

### Part 5: Model size in bytes

Ask the kit to fill this table for 8B, 70B and 405B models: weights in bf16, training state at 16 bytes per parameter, and how many 80 GB GPUs each needs. Check the 70B row **by hand**.

| Model | Weights, bf16 | Training state | 80 GB GPUs to serve (weights only) | 80 GB GPUs to train (state only) |
| --- | --- | --- | --- | --- |
| 8B | | | | |
| 70B | | | | |
| 405B | | | | |

Answer:

14. Which of the three can be served on one 80 GB GPU? Which can be trained on one?
15. Data-parallel training averages the gradients every step. How big are the 70B model's gradients in bf16, and how long do they take to cross one 400 Gb/s link once?
16. Why is that a lower bound, not the real time a step spends on the network? (Module 3 has the full answer; one sentence here.)

## Check yourself

- Can you put a datasheet number in GB/s one way without looking up the rule?
- Can you say which part of a packet's delay a faster link doesn't change?
- Given a host's address, can you find its leaf port without a diagram?
- Can you spot a misplaced NIC or a narrow PCIe link from saved output?
- Can you size a model in bytes in your head to within a factor of two?

## Answer key

**Warm-up.**

- **W1.** 74.5 × 1.074 ≈ **80 GB**. Nothing is missing; a GiB is 2³⁰ bytes.
- **W2.** 400 ÷ 8 = 50 GB/s, so 1 GB ÷ 50 GB/s = **20 ms**.
- **W3.** 4,096 × 8 ÷ 400 × 10⁹ ≈ **82 ns**; at 800 Gb/s about **41 ns**.
- **W4.** 30 × 5 ns = **150 ns**, the same at any link speed.

**Part 1.** H100: HBM 3,350; NVLink 450; PCIe 63; NIC 50. B200: HBM 8,000; NVLink 900; PCIe 63; NIC 50.

1. The NIC, at 50 GB/s, on both. HBM is about 67 times the NIC on the H100 (3,350 ÷ 50), and 160 times on the B200.
2. NVLink. NVIDIA quotes it with both directions added, so one way is half.
3. 100 GB/s. PCIe Gen5 x16 is now narrowest, at 63. That's why 800G NICs come with PCIe Gen6.

**Part 2.**

4. gpu1 Ethernet8, gpu2 Ethernet12, gpu3 Ethernet8, gpu4 Ethernet12.
5. Four hops: leaf1 (10.10.1.1), a spine, leaf2, then gpu3 at 10.10.3.11. The second hop is spine1 or spine2, chosen by ECMP. Your answer is right whichever one you got.
6. 9,000. 8,972 bytes of data plus an 8-byte ICMP header plus a 20-byte IP header is 9,000. One more byte doesn't fit, and `-M do` forbids fragmenting, so the ping reports the message is too long.
7. The back-end, or scale-out network: one NIC per GPU into a leaf-spine fabric.

**Part 3.**

8. Yes. GPU0 and GPU1 share NIC0 and NIC1 (PXB); GPU2 and GPU3 with NIC2 and NIC3; GPU4 and GPU5 with NIC4 and NIC5; GPU6 and GPU7 with NIC6 and NIC7. Pair each GPU with one, GPUn with NICn.
9. GPU4 and GPU5. Their nearest are NIC6 and NIC7 at NODE, but GPU6 and GPU7 already use those at PXB, so sharing halves both. Their own NIC4 and NIC5 are SYS: the NICs sit in slots on socket 0 while the GPUs are on socket 1.
10. Move NIC4 and NIC5 into the slots behind GPU4 and GPU5's PCIe switch, on socket 1. Until then, those two GPUs send across the socket link.

**Part 4.**

11. The second one, at c1:00.0. LnkCap says x16, LnkSta says x8 and `(downgraded)`.
12. About 31.5 GB/s: 32 GT/s × 8 lanes × 128/130 ÷ 8. That's about 63% of the 50 GB/s a 400 Gb/s NIC needs. x16 is about 63 GB/s, enough.
13. Any two of: a card not fully seated, a dirty or damaged slot or riser, a slot wired for x8, a BIOS setting that splits the slot, a faulty card.

**Part 5.**

| Model | Weights, bf16 | Training state | GPUs to serve | GPUs to train |
| --- | --- | --- | --- | --- |
| 8B | 16 GB | 128 GB | 1 | 2 |
| 70B | 140 GB | 1.12 TB | 2 | 14 |
| 405B | 810 GB | 6.48 TB | 11 | 81 |

14. Only the 8B can be served on one GPU. None can be trained on one; even 8B needs 128 GB of state, before activations.
15. 140 GB. At 50 GB/s, 2.8 seconds.
16. An all-reduce moves about twice the gradient bytes per GPU, links are shared, and some of it overlaps with compute. Module 3 works it out.
