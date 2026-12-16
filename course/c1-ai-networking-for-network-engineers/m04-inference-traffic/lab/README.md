# Lab 4: Inference traffic on the wire

**Time:** about 1.5 hours, plus 15 minutes for the optional part 5. **Needs:** your AI calculator kit or the [by-hand worksheet](../../m00-start-here/lab/by-hand-worksheet.md) (parts 1, 2, 4 and 5), the worksheet below (part 2), and your lab codespace with the fabric up (parts 3 and 4).

There's no code to write. You size the KV cache and a decode step on paper with your kit, then go to the fabric to feel the difference between small and large messages, and time a scaled-down KV-cache transfer through one NIC and through two. The answer key is at the end.

## What

Serving a model sends two very different kinds of traffic. Every decode step sends hundreds of tiny messages, one after another, each in the path of the next word a user is waiting for. And when prefill and decode run on different servers, every request sends one big KV cache across the fabric. You'll put numbers on both, then see each one on your own links.

## Why

A serving team will ask you two questions: "how much latency does the network add to every token?" and "can the fabric move our KV caches fast enough?". The first is about round trips and hops, not bandwidth. The second is about bandwidth, bursts and how many NICs a transfer uses. If you can tell which question you're answering, you'll size the right thing.

## How

### Part 1: The KV cache on paper

The KV cache stores a key and a value for every token, at every layer:

KV bytes per token = 2 × layers × KV heads × head size × bytes per number

Llama 3 comes in three sizes, all with 8 KV heads of size 128:

| Model | Layers | Weights in bf16 | KV bytes per token | KV for 8,192 tokens |
| --- | --- | --- | --- | --- |
| Llama 3 8B | 32 | 16 GB | | |
| Llama 3 70B | 80 | 141 GB | | |
| Llama 3 405B | 126 | 810 GB | | |

1. Work out the 8B model's KV bytes per token **by hand**, in bf16 (2 bytes per number).

Then ask your kit:

```text
KV cache per token and for 8,192 tokens, in bf16, for Llama 3 8B (32 layers), 70B (80 layers) and 405B (126 layers), all with 8 KV heads of size 128.
```

2. Fill in the table. Does the kit's 8B number match yours?

A server of eight H100s has 8 × 80 GB of HBM. Count 90% of it as usable: 576 GB.

3. How many 8,192-token conversations fit on one server with Llama 3 70B, after its weights?
4. Store the cache in fp8 (1 byte per number) instead. How many now?
5. Back to bf16, but with 32,768-token conversations. How many?
6. Can Llama 3 405B in bf16 run on this server at all? With fp8 weights and an fp8 cache, how many 8,192-token conversations fit?

### Part 2: The decode budget

Copy this worksheet. The setup is Llama 3 70B on eight H100s, 8-way tensor parallel, conversations with 4,096 tokens of context. With 80 layers and two all-reduces per layer, each decode step runs 160 all-reduces, one after another.

| Number | Value |
| --- | --- |
| HBM bandwidth per H100 | 3.35 TB/s |
| bf16 compute per H100 (dense) | 989 TFLOPS |
| NVLink per GPU | 450 GB/s, alpha 5 µs |
| One 400G NIC per GPU | 50 GB/s, alpha 15 µs |
| Weights per GPU | 141 GB ÷ 8 = 17.6 GB |
| All-reduce size | users × 8,192 × 2 bytes |
| All-reduce time | alpha + 2(N − 1)/N × size ÷ bandwidth, with N = 8 |

Alpha in this module is the start-up latency of a whole small collective, paid once per collective (section 4.4). It isn't module 3's per-step alpha, so don't multiply it by 2(N − 1). If you ask the kit, say "alpha paid once per all-reduce".

Assume nothing overlaps: a step is its HBM read plus its 160 all-reduces.

> Step budget bar: | HBM read ______ ms | all-reduces ______ ms | headroom ______ ms | = 1,000 ÷ tokens per second target

7. Prefill: an 8,192-token prompt costs 2 × 70.6 × 10⁹ × 8,192 FLOPs. How long does it take on the eight GPUs at 40% MFU?
8. Decode at batch 1. Each GPU reads its weights plus its eighth of one conversation's KV cache. Work out the HBM time, the size and time of one all-reduce on NVLink, the 160 all-reduces, the step time and the tokens per second. What share of the communication time is alpha?
9. Decode at batch 32. Do the same. How much longer is the step than at batch 1, and how many more tokens does it make?
10. Batch 32 again, but with tensor parallel across 400G NICs instead of NVLink. Step time, tokens per second per user, and what share of the step is communication?

Now ask your kit:

```text
Llama 3 70B on 8 H100s, 8-way tensor parallel over 400G NICs, alpha 15 µs, 4,096-token conversations, no overlap. What is the largest batch that still gives every user 100 tokens per second?
```

11. What batch did the kit give? Check its step time for that batch with your worksheet.

A mixture-of-experts model shaped like DeepSeek-V3 has hidden size 7,168, sends each token to 8 experts and has 58 MoE layers, with its experts spread over 64 GPUs. Ask your kit:

```text
A DeepSeek-V3-shaped model, hidden size 7,168, top-8 routing, 58 MoE layers, expert parallel over 64 GPUs, bf16. With 16 tokens per GPU, how big is each GPU's dispatch and each message, how many all-to-alls per token step, and how long do they take in all on NVLink (alpha 5 µs, 450 GB/s) and over 400G NICs (alpha 15 µs, 50 GB/s)? Then the same with 256 tokens per GPU.
```

12. Fill in: dispatch size, message size, all-to-alls per step, and the per-step total on NVLink and over NICs, at 16 and at 256 tokens per GPU.
13. At 16 tokens, what share of one all-to-all's time is alpha, on NVLink and over NICs? At 256?

### Part 3: Small messages, big messages

Now go to the fabric. Start it if it isn't running, and set every link to 200 Mbit/s:

<!-- on: codespace shell -->
```bash
make up
make check
make links SPEED=200M
```

Ping gpu3 from gpu1 twenty times, first with ordinary 84-byte packets, then with jumbo 9,000-byte ones (an 8,972-byte payload plus 28 bytes of headers):

<!-- on: codespace shell -->
```bash
docker exec clab-fabric-gpu1 ping -c 20 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 20 -q -s 8972 10.10.3.11
```

14. Write down both average round-trip times (the second number after `rtt`). How much longer is the jumbo ping?
15. A 9,000-byte packet is 9,014 bytes on the wire with its Ethernet header. How long does it take to send at 200 Mbit/s? How many links does a ping from gpu1 to gpu3 and back cross? Does that explain your answer to 14?

Send one KV-cache-sized transfer, 67 MB, from gpu1 to gpu3:

<!-- on: codespace shell -->
```bash
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=67M
```

16. Write down its SECONDS and Mbit/s.

Now put 20 ms of one-way delay on the link from leaf2 to gpu3. Its speed stays at 200 Mbit/s. Ping again, and send a 1 MB and a 67 MB transfer:

<!-- on: codespace shell -->
```bash
make links DELAY=20ms LINK=leaf2-gpu3
docker exec clab-fabric-gpu1 ping -c 20 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 20 -q -s 8972 10.10.3.11
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=1M
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=67M
```

17. How much did the small ping's round trip grow? `make links` puts the delay on both ends of the link. Why is the growth twice the delay you set?
18. On the wire, 1 MB takes 0.04 s at 200 Mbit/s. How long did the 1 MB transfer take with the delay? About how many round trips is the difference?
19. How much slower was the 67 MB transfer than in question 16, in percent? Which transfer did the delay hurt more, and why?
20. A decode step sends 160 small messages one after another. If each one waited for a round trip like your small ping's, how long would one token take just in round trips? What does that tell you about what a serving fabric needs?

Put the links back:

<!-- on: codespace shell -->
```bash
make links SPEED=200M
```

### Part 4: Time a KV-cache transfer

Your fabric's links run at 200 Mbit/s, so scale the cache down to match. Llama 3 8B's cache for a 512-token prompt is 131,072 × 512 bytes.

21. How many MB is that? How long should it take on one 200 Mbit/s link at full line rate, and at 90%? Ask the kit if you like, but check one number by hand.

You sent this transfer in question 16, from gpu1 alone, through gpu1's one link to leaf1.

22. Compare question 16's time with your prediction. The flow log times the sender, which is done when its last byte has left the application, a little before the last byte lands. Is your measured time close enough to trust the prediction?

In a real server, each GPU has its own NIC, and a serving system splits the cache across all of them. Split this one across two hosts: gpu1 sends half to gpu3 while gpu2 sends the other half to gpu4.

<!-- on: codespace shell -->
```bash
make counters-clear
make traffic PATTERN=split SIZE=67M
make counters
```

23. How long did the split transfer take (the slower of its two flows)? Why?
24. In `make counters`, look at leaf1's two uplinks, Ethernet0 to spine1 and Ethernet4 to spine2. How many packets did each send? Did the two halves take the same spine or different ones?
25. Each leaf uplink is also 200 Mbit/s. What would the split transfer's time have been if ECMP had hashed both halves onto the same spine?

Now scale back up with the kit:

```text
Time a 2.68 GB KV cache transfer at 90% of line rate over one 400G NIC and over eight. Then the same for a 131,072-token prompt of Llama 3 70B.
```

26. Fill in the four times. How does the eight-NIC time for the 8,192-token cache compare with a 20 ms token budget?
27. A cluster has 4 prefill servers handling 10 requests a second, each sending one 2.68 GB cache to a decode server. What's the average load on one prefill server's eight 400G NICs, as a share of their total? What does that average hide?

### Part 5 (optional): Routing and the bytes it moves

A cluster of decode servers keeps each conversation's cache on the server that served it. Follow-up turns arrive at 10 a second, each needing a 2.68 GB cache. Ask your kit:

```text
Eight decode servers, 10 follow-up turns a second, each needing a 2.68 GB KV cache held by one server. With a random router, how many bytes a second cross the network if every miss is fetched? With 32 servers? With a cache-aware router that moves 5% of turns to balance load?
```

28. Fill in the three numbers, in GB/s and Gbit/s.
29. Why does adding servers make random routing worse, not better?
30. What would an fp8 cache do to all three numbers?

## Check yourself

- Can you say, in one sentence each, why decode is memory-bound and why its communication is latency-bound?
- Given a model's layers and KV heads, can you size its KV cache for any context and batch?
- Can you explain why the jumbo ping took longer at 200 Mbit/s, and why the delay hurt the 1 MB transfer more than the 67 MB one?
- Can you say why a KV-cache transfer should use every GPU's NIC at once, and what ECMP has to do with it?

## Answer key

The fabric numbers below are from our test run on a GitHub Actions runner. Yours will differ a little; the shape of the results shouldn't.

**Part 1**

1. 2 × 32 × 8 × 128 × 2 = 131,072 bytes, 128 KiB.
2. 8B: 131,072 bytes per token, about 1.07 GB for 8,192 tokens. 70B: 327,680 bytes, about 2.68 GB. 405B: 516,096 bytes, about 4.23 GB.
3. (576 − 141) ÷ 2.68 ≈ 162, so about 160.
4. The cache halves to about 1.34 GB, so about 324: twice as many.
5. 32,768 tokens is about 10.7 GB each, so about 40.
6. No: 810 GB of weights is more than the 576 GB usable. In fp8 the weights are about 405 GB, leaving 171 GB, and an fp8 cache is about 2.11 GB per conversation, so about 81.

**Part 2**

7. 2 × 70.6 × 10⁹ × 8,192 ≈ 1.16 × 10¹⁵ FLOPs. The eight GPUs at 40% do 8 × 989 × 10¹² × 0.4 ≈ 3.16 × 10¹⁵ a second, so about 365 ms.
8. One conversation's cache is 4,096 × 327,680 ≈ 1.34 GB, so 0.17 GB per GPU. HBM: 17.8 GB ÷ 3.35 TB/s ≈ 5.3 ms. One all-reduce carries 1 × 8,192 × 2 = 16 KB and takes 5 µs + 1.75 × 16 KB ÷ 450 GB/s ≈ 5.06 µs. 160 of them ≈ 0.81 ms. Step ≈ 6.1 ms, about 164 tokens a second. Alpha is about 99% of the communication.
9. The cache is 32 × 1.34 ≈ 43 GB, 5.4 GB per GPU. HBM: 23 GB ÷ 3.35 TB/s ≈ 6.9 ms. One all-reduce is 524 KB: 5 + 2 ≈ 7 µs, and 160 of them ≈ 1.1 ms. Step ≈ 8.0 ms: 125 tokens a second per user, about 4,000 for the server. The step is about a third longer than at batch 1, and it makes 32 times the tokens.
10. Each all-reduce is 15 µs + 1.75 × 524 KB ÷ 50 GB/s ≈ 15 + 18 = 33 µs; 160 of them ≈ 5.3 ms. Step ≈ 6.9 + 5.3 = 12.2 ms: about 82 tokens a second per user, with communication about 44% of the step.
11. About 16. At batch 16: HBM (17.6 + 2.7) GB ÷ 3.35 TB/s ≈ 6.05 ms, all-reduces 160 × (15 + 9.2) µs ≈ 3.9 ms, step ≈ 9.9 ms, just under the 10 ms that 100 tokens a second allows. At batch 17 it's just over. If your kit's answer differs, check whether it overlapped HBM and communication.
12. 16 tokens: dispatch 16 × 8 × 7,168 × 2 ≈ 1.8 MB, about 29 KB to each of 64 GPUs, 116 all-to-alls a step. On NVLink each is 5 + 4 ≈ 9 µs, about 1.1 ms a step. Over NICs each is 15 + 37 ≈ 52 µs, about 6 ms a step. 256 tokens: dispatch about 29 MB. On NVLink each is 5 + 65 ≈ 70 µs, about 8 ms a step. Over NICs each is 15 + 587 ≈ 600 µs, about 70 ms a step.
13. At 16 tokens, alpha is about 55% on NVLink and about 29% over NICs. At 256 tokens, about 7% and about 2.5%. Bigger batches move the cost from alpha to bandwidth.

**Part 3**

14. In our run, about 0.75 ms for the small ping and 3.63 ms for the jumbo one: about 2.9 ms longer. Unshaped, the two were 0.61 and 0.69 ms.
15. 9,014 × 8 ÷ 200 × 10⁶ ≈ 0.36 ms per link. The ping crosses four links each way (gpu1 to leaf1, leaf1 to a spine, the spine to leaf2, leaf2 to gpu3), eight in all: 8 × 0.36 ≈ 2.9 ms. Yes: the extra time is the jumbo packet being clocked onto each link in turn. The small packet takes about 4 µs per link, so its time is all the rest.
16. In our run, 2.57 s at 210 Mbit/s.
17. In our run it went from about 0.75 ms to 40.9 ms, about 40 ms more. The delay is set on both ends, so the ping is delayed 20 ms on its way to gpu3 and 20 ms on the way back. The jumbo ping went to 43.7 ms: the same 40 ms, plus its 2.9 ms on the wire.
18. In our run, 0.17 s. That's 0.13 s more than its wire time, about three round trips of 41 ms. TCP starts by sending a little, waits a round trip for the reply, then sends more, so a small transfer spends most of its time waiting for round trips.
19. In our run, 2.89 s against 2.57 s, about 12% slower. The 1 MB transfer took about four times its wire time. The big transfer spends most of its time sending at full speed, so a few round trips at the start are a small share of it. The small transfer is almost all round trips.
20. 160 × 41 ms ≈ 6.6 s a token. That's absurd on purpose: real fabric round trips are a few microseconds, which is why each one matters. Inference needs few hops, short queues and fast start-up for small messages; extra bandwidth doesn't help it.

**Part 4**

21. 67,108,864 bytes, about 67 MB. At 200 Mbit/s it's 67.1 × 8 ÷ 200 ≈ 2.68 s, and at 90% about 2.98 s.
22. 2.57 s, a little under even the full-rate prediction, because of the sender-side timing. It's within 5% of 2.68 s, close enough to plan with: the kit's line-rate number is a good guide, and the 90% figure is a safe one.
23. In our run, 1.32 s for the slower flow, about half. Each host's link carried half the bytes at the same time, so the transfer had twice the bandwidth. That's why a serving system sends each GPU's share of the cache through that GPU's own NIC.
24. In our run, leaf1's Ethernet0 sent about 3,850 packets and Ethernet4 about 3,770: one half on each spine. Each half is about 33.5 MB, or about 3,800 jumbo packets.
25. About the same as one NIC, about 2.6 s: both halves would share one 200 Mbit/s uplink, and the second NIC would buy nothing. This is expected, not measured; module 9 is about exactly this, ECMP collisions between big flows.
26. 8,192 tokens: about 60 ms on one NIC, 7.5 ms on eight. 131,072 tokens (about 43 GB): about 954 ms on one, 119 ms on eight. On eight NICs the 8K cache fits well inside a 20 ms token, and if it's sent layer by layer during the 365 ms prefill, it hides completely.
27. 10 × 2.68 = 26.8 GB/s for the cluster, 6.7 GB/s per prefill server. Eight 400G NICs carry 400 GB/s, so about 1.7%, call it 2%. The average hides the bursts: each cache leaves as 2.68 GB at full line rate for about 7.5 ms, between one pair of servers, while a user waits for it. Those are elephant flows.

**Part 5**

28. Eight servers: 10 × 7/8 × 2.68 ≈ 23.5 GB/s, about 188 Gbit/s. 32 servers: 10 × 31/32 × 2.68 ≈ 26 GB/s, about 208 Gbit/s. Cache-aware moving 5%: 10 × 0.05 × 2.68 ≈ 1.3 GB/s, about 11 Gbit/s.
29. With more servers, a random pick is less likely to be the one that holds the cache: 1 in 8, then 1 in 32. Almost every turn becomes a fetch.
30. It halves all three.
